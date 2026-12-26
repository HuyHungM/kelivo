import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:Kelivo/core/services/workspace/workspace_paths.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';

void main() {
  late Directory tmp;
  late Directory workspace;
  late Directory session;
  late Directory skills;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('kelivo_ws_paths_');
    workspace = Directory(p.join(tmp.path, 'ws'))..createSync();
    session = Directory(p.join(tmp.path, 'session'))..createSync();
    skills = Directory(p.join(tmp.path, 'skills'))..createSync();
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  group('guest paths', () {
    late WorkspacePaths paths;

    setUp(() {
      paths = WorkspacePaths.sandboxed(
        workspaceHostRoot: workspace.path,
        sessionHostDir: session.path,
        skillsHostDir: skills.path,
      );
    });

    test('maps guest prefixes and relative paths', () {
      expect(paths.modelRoot, '/workspace');
      expect(paths.modelSessionDir, '/chat');
      expect(paths.modelSkillsDir, '/skills');
      expect(paths.mounts, [
        Mount(host: p.canonicalize(workspace.path), guest: '/workspace'),
        Mount(host: p.canonicalize(session.path), guest: '/chat'),
        Mount(host: p.canonicalize(skills.path), guest: '/skills'),
        Mount(host: paths.tmpHostRoot, guest: '/tmp'),
      ]);

      final file = paths.resolve('src/main.dart', cwd: '/workspace');
      expect(file.zone, WorkspaceZone.workspace);
      expect(file.modelPath, '/workspace/src/main.dart');
      expect(
        file.hostPath,
        p.canonicalize(p.join(workspace.path, 'src', 'main.dart')),
      );

      final chat = paths.resolve('/chat/outputs/x.txt', cwd: '/workspace');
      expect(chat.zone, WorkspaceZone.chat);
      expect(
        chat.hostPath,
        p.canonicalize(p.join(session.path, 'outputs', 'x.txt')),
      );

      final skill = paths.resolve('/skills/foo', cwd: '/workspace');
      expect(skill.zone, WorkspaceZone.skills);
      expect(skill.modelPath, '/skills/foo');
      expect(WorkspacePaths.isWritableZone(skill.zone), isTrue);

      final tmpPath = paths.resolve('/tmp/scratch', cwd: '/workspace');
      expect(tmpPath.zone, WorkspaceZone.tmp);
      expect(WorkspacePaths.isWritableZone(tmpPath.zone), isTrue);

      expect(
        paths.toModelPath(p.join(workspace.path, 'src', 'main.dart')),
        '/workspace/src/main.dart',
      );
    });

    test('rejects NUL and zone-escaping ..', () {
      expect(
        () => paths.resolve('/workspace/foo\u0000', cwd: '/workspace'),
        throwsA(isA<PathResolutionException>()),
      );
      expect(
        () => paths.resolve('/workspace/../etc/passwd', cwd: '/workspace'),
        throwsA(isA<PathResolutionException>()),
      );
      expect(
        () => paths.resolve('../../etc/passwd', cwd: '/workspace'),
        throwsA(isA<PathResolutionException>()),
      );
    });

    test('normalizeCwd defaults to modelRoot and stays in-zone', () {
      expect(paths.normalizeCwd(null), '/workspace');
      expect(paths.normalizeCwd(''), '/workspace');
      expect(paths.normalizeCwd('/chat/attachments'), '/chat/attachments');
      expect(paths.normalizeCwd('/workspace/../etc'), '/workspace');
    });

    test('rejects .. that crosses from workspace into tmp', () {
      expect(
        () => paths.resolve('/workspace/../tmp/x', cwd: '/workspace'),
        throwsA(isA<PathResolutionException>()),
      );
    });

    test('allows .. that stays inside the workspace zone', () {
      final resolved = paths.resolve('/workspace/a/../b', cwd: '/workspace');
      expect(resolved.zone, WorkspaceZone.workspace);
      expect(resolved.modelPath, '/workspace/b');
      expect(resolved.hostPath, p.canonicalize(p.join(workspace.path, 'b')));
    });

    test('absolute tmp prefix without .. resolves to tmp', () {
      final resolved = paths.resolve('/tmp/x', cwd: '/workspace');
      expect(resolved.zone, WorkspaceZone.tmp);
      expect(resolved.modelPath, '/tmp/x');
      expect(resolved.hostPath, p.canonicalize(p.join(paths.tmpHostRoot, 'x')));
    });
  });

  test(
    'resolveReal reclassifies a symlink that escapes the workspace',
    () async {
      // Keep the target outside every zone, including the host's temp zone.
      final scratch = Directory(p.join(tmp.path, 'scratch'))..createSync();
      final outsideFile = File(p.join(tmp.path, 'outside.txt'));
      await outsideFile.writeAsString('secret');

      final link = Link(p.join(workspace.path, 'escape'));
      await link.create(outsideFile.path);

      final paths = IOOverrides.runZoned(
        () => WorkspacePaths.sandboxed(
          workspaceHostRoot: workspace.path,
          sessionHostDir: session.path,
          skillsHostDir: skills.path,
        ),
        getSystemTempDirectory: () => scratch,
      );
      final lexical = paths.resolve('/workspace/escape', cwd: '/workspace');
      expect(lexical.zone, WorkspaceZone.workspace);
      final real = await paths.resolveReal(
        '/workspace/escape',
        cwd: '/workspace',
      );
      expect(real.zone, WorkspaceZone.outside);
      expect(
        p.canonicalize(real.hostPath),
        p.canonicalize(await outsideFile.resolveSymbolicLinks()),
      );
    },
  );
}
