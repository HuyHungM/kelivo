import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:Kelivo/core/models/tool_permission_mode.dart';
import 'package:Kelivo/core/models/workspace.dart';
import 'package:Kelivo/core/models/workspace_binding.dart';
import 'package:Kelivo/core/services/workspace/workspace_paths.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart'
    show Mount;
import 'package:Kelivo/core/services/workspace/workspace_tools_service.dart';
import 'package:Kelivo/features/home/services/tool_approval_service.dart';
import 'package:Kelivo/utils/mcp_structured_image.dart';
import 'package:Kelivo/utils/sandbox_path_resolver.dart';
import '../../../support/claude_test_api.dart' show FakePathProviderPlatform;

class DenyApproval extends ToolApprovalService {
  int calls = 0;
  @override
  Future<ToolApprovalResult> requestApproval({
    required String toolCallId,
    required String toolName,
    required Map<String, dynamic> arguments,
    String? conversationId,
    String? workspaceId,
    String? assistantId,
    String? requestedPath,
    String? realTarget,
  }) async {
    calls++;
    return ToolApprovalResult.denied();
  }
}

void main() {
  late Directory root, workspace, session, skills, outside, external;
  late PathProviderPlatform originalPaths;
  const marker = 'safe-test-marker';
  setUp(() async {
    root = await Directory.systemTemp.createTemp('kelivo_permission_test_');
    workspace = Directory(p.join(root.path, 'workspace'))..createSync();
    session = Directory(p.join(root.path, 'session'))..createSync();
    skills = Directory(p.join(root.path, 'skills'))..createSync();
    outside = Directory(p.join(root.path, 'outside'))..createSync();
    external = Directory(p.join(root.path, 'external'))..createSync();
    File(p.join(outside.path, 'note.txt')).writeAsStringSync(marker);
    File(p.join(external.path, 'note.txt')).writeAsStringSync(marker);
    File(
      p.join(external.path, 'image.png'),
    ).writeAsBytesSync(img.encodePng(img.Image(width: 2, height: 2)));
    originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = FakePathProviderPlatform(root.path);
    SandboxPathResolver.debugSetDirs(docsDir: root.path);
  });
  tearDown(() async {
    PathProviderPlatform.instance = originalPaths;
    SandboxPathResolver.debugSetDirs();
    await root.delete(recursive: true);
  });
  WorkspaceToolContext ctx({bool full = false, WorkspacePaths? paths}) =>
      WorkspaceToolContext(
        workspace: Workspace(
          id: 'w',
          name: 'w',
          kind: WorkspaceKind.managed,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
        binding: const WorkspaceBinding(workspaceId: 'w'),
        permissionMode: full
            ? ToolPermissionMode.fullAccess
            : ToolPermissionMode.requestApproval,
        paths:
            paths ??
            WorkspacePaths.sandboxed(
              workspaceHostRoot: workspace.path,
              sessionHostDir: session.path,
              skillsHostDir: skills.path,
              externalMounts: [
                Mount(host: external.path, guest: '/mounts/Data'),
              ],
            ),
        sessionDir: session,
        outputsDir: Directory(p.join(session.path, 'outputs')),
        conversationId: 'chat',
      );
  Map<String, dynamic> arguments(String tool, String base) => {
    'path': p.posix.join(base, switch (tool) {
      'read_file' || 'write_file' || 'edit_file' => 'note.txt',
      'view_image' => 'image.png',
      _ => '',
    }),
    if (tool == 'glob') 'pattern': '*.txt',
    if (tool == 'grep') 'pattern': marker,
    if (tool == 'write_file') 'content': 'changed',
    if (tool == 'edit_file') ...{'old_string': marker, 'new_string': 'changed'},
  };
  for (final tool in [
    'read_file',
    'view_image',
    'write_file',
    'edit_file',
    'list_dir',
    'glob',
    'grep',
  ]) {
    for (final full in [false, true]) {
      test('$tool rejects a symlink outside (full=$full)', () async {
        Link(p.join(workspace.path, 'escape')).createSync(outside.path);
        final approval = DenyApproval();
        addTearDown(approval.dispose);
        final result = ClientToolResult.fromHandler(
          await WorkspaceToolsService().handle(
            ctx(full: full),
            tool,
            arguments(tool, '/workspace/escape'),
            toolCallId: 'outside-$full',
            approvalService: approval,
          ),
        );
        expect(jsonDecode(result.content)['error'], 'path_outside');
        expect(approval.calls, 0);
        expect(
          File(p.join(outside.path, 'note.txt')).readAsStringSync(),
          marker,
        );
        expect(result.metadata?.containsKey(kMcpResultMetadataKey), isFalse);
      });
    }
  }

  test(
    'external mount real target is bound and a symlink swap is rejected',
    () async {
      final original = File(p.join(external.path, 'note.txt'));
      final other = File(p.join(external.path, 'other.txt'))
        ..writeAsStringSync('other');
      final link = Link(p.join(external.path, 'link.txt'))
        ..createSync(original.path);
      final paths = _SwapAfterFirstResolve(
        workspace: workspace,
        session: session,
        skills: skills,
        external: external,
        link: link,
        other: other,
      );
      final result = ClientToolResult.fromHandler(
        await WorkspaceToolsService().handle(
          ctx(paths: paths),
          'read_file',
          const {'path': '/mounts/Data/link.txt'},
          toolCallId: 'link',
        ),
      );
      expect(paths.firstModelPath, '/mounts/Data/note.txt');
      expect(jsonDecode(result.content)['error'], 'path_changed');
      expect(result.content, isNot(contains('other')));
    },
  );

  test('recursive directory scans do not follow descendant links', () async {
    Link(p.join(workspace.path, 'escape')).createSync(outside.path);
    final service = WorkspaceToolsService();
    for (final tool in ['list_dir', 'glob', 'grep']) {
      final args = arguments(tool, '/workspace')..['depth'] = 4;
      if (tool == 'glob') args['pattern'] = '**/*.txt';
      final result = ClientToolResult.fromHandler(
        await service.handle(ctx(), tool, args, toolCallId: tool),
      );
      expect(WorkspaceToolMetadata.fromJson(result.metadata!).status, 'ok');
      expect(result.content, isNot(contains('note.txt')));
      expect(result.content, isNot(contains(marker)));
    }
  });

  test(
    'image returned by read_file is a snapshot independent of the source',
    () async {
      final result = ClientToolResult.fromHandler(
        await WorkspaceToolsService().handle(ctx(full: true), 'read_file', {
          'path': '/mounts/Data/image.png',
        }, toolCallId: 'image'),
      );
      expect(WorkspaceToolMetadata.fromJson(result.metadata!).status, 'ok');
      expect(result.content, isNot(contains(external.path)));
      final uri = mcpResultImageUris(
        readMcpResultMetadata(result.metadata),
      ).single;
      File(p.join(external.path, 'image.png')).deleteSync();
      final snapshot = File(SandboxPathResolver.resolveForIo(uri)!);
      expect(snapshot.existsSync(), isTrue);
      expect(img.decodeImage(snapshot.readAsBytesSync()), isNotNull);
    },
  );

  for (final full in [false, true]) {
    test(
      'skills nested in a workspace stay writable and use skill links (full=$full)',
      () async {
        skills = Directory(p.join(workspace.path, 'skills'))..createSync();
        final original = File(p.join(skills.path, 'note.txt'))
          ..writeAsStringSync(marker);
        final result = ClientToolResult.fromHandler(
          await WorkspaceToolsService().handle(ctx(full: full), 'write_file', {
            'path': '/workspace/skills/note.txt',
            'content': 'changed',
          }, toolCallId: 'skills'),
        );
        final payload = jsonDecode(result.content);
        expect(payload['ok'], isTrue);
        expect(payload['link'], 'kelivo://skills/note.txt');
        expect(original.readAsStringSync(), 'changed');
      },
    );
  }

  test(
    'system temp and sibling sessions are not implicitly authorized',
    () async {
      final paths = ctx().paths;
      expect(paths.tmpHostRoot, p.canonicalize(p.join(session.path, 'tmp')));
      final sibling = File(p.join(root.path, 'sibling.txt'))
        ..writeAsStringSync(marker);
      final result = ClientToolResult.fromHandler(
        await WorkspaceToolsService().handle(ctx(), 'read_file', {
          'path': sibling.path,
        }, toolCallId: 'sibling'),
      );
      expect(jsonDecode(result.content)['error'], 'path_error');
      Directory(paths.tmpHostRoot).createSync();
      File(p.join(paths.tmpHostRoot, 'own.txt')).writeAsStringSync(marker);
      final allowed = ClientToolResult.fromHandler(
        await WorkspaceToolsService().handle(ctx(), 'read_file', {
          'path': '/tmp/own.txt',
        }, toolCallId: 'own'),
      );
      expect(allowed.content, contains(marker));
    },
  );
}

class _SwapAfterFirstResolve extends WorkspacePaths {
  _SwapAfterFirstResolve({
    required Directory workspace,
    required Directory session,
    required Directory skills,
    required Directory external,
    required this.link,
    required this.other,
  }) : super.sandboxed(
         workspaceHostRoot: workspace.path,
         sessionHostDir: session.path,
         skillsHostDir: skills.path,
         externalMounts: [Mount(host: external.path, guest: '/mounts/Data')],
       );

  final Link link;
  final File other;
  String? firstModelPath;
  var _resolutions = 0;

  @override
  Future<ResolvedPath> resolveReal(String input, {required String cwd}) async {
    final resolved = await super.resolveReal(input, cwd: cwd);
    if (++_resolutions == 1) {
      firstModelPath = resolved.modelPath;
      link.deleteSync();
      link.createSync(other.path);
    }
    return resolved;
  }
}
