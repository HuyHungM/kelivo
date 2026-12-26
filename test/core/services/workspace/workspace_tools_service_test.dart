import 'package:image/image.dart' as img;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:Kelivo/utils/sandbox_path_resolver.dart';
import '../../../support/claude_test_api.dart' show FakePathProviderPlatform;
import 'package:Kelivo/core/models/tool_permission_mode.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:Kelivo/core/models/workspace.dart';
import 'package:Kelivo/core/models/environment_variable.dart';
import 'package:Kelivo/core/models/workspace_binding.dart';
import 'package:Kelivo/core/services/api/tool_call_cancellation.dart';
import 'package:Kelivo/core/services/workspace/file_link_resolver.dart';
import 'package:Kelivo/core/services/workspace/tool_run_registry.dart';
import 'package:Kelivo/core/services/workspace/workspace_app_storage.dart';
import 'package:Kelivo/core/services/workspace/workspace_paths.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'package:Kelivo/core/services/workspace/workspace_tools_service.dart';
import 'package:Kelivo/features/home/services/tool_approval_service.dart';
import 'package:Kelivo/utils/mcp_structured_image.dart';

import '../../../support/fake_workspace_runtime.dart';

class _RecordingApproval extends ToolApprovalService {
  int calls = 0;
  String? lastName;
  bool allow = true;
  String denyReason = 'nope';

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
    lastName = toolName;
    if (allow) return ToolApprovalResult.approved();
    return ToolApprovalResult.denied(denyReason);
  }
}

class _SandboxedRuntime extends FakeWorkspaceRuntime {
  @override
  Future<RuntimeStatus> status() async {
    return const RuntimeStatus(ready: true, engine: 'fake');
  }
}

String _requestHostCwd(CommandRequest request) {
  for (final mount in request.mounts) {
    if (request.cwd == mount.guest) return mount.host;
    if (p.posix.isWithin(mount.guest, request.cwd)) {
      return p.canonicalize(
        p.join(mount.host, p.posix.relative(request.cwd, from: mount.guest)),
      );
    }
  }
  throw StateError('Unmapped guest cwd');
}

class _InterruptedWriter extends FakeWorkspaceRuntime {
  _InterruptedWriter(this.throwError);
  final bool throwError;
  @override
  Stream<CommandEvent> run(CommandRequest request) async* {
    yield const CommandStarted();
    File(
      p.join(_requestHostCwd(request), 'partial.txt'),
    ).writeAsStringSync('saved');
    if (throwError) throw StateError('stream interrupted');
  }
}

class _CancelFailure extends _SandboxedRuntime {
  final started = Completer<void>();
  final stop = Completer<String>();
  final exit = Completer<CommandExited>();

  @override
  Stream<CommandEvent> run(CommandRequest request) async* {
    requests.add(request);
    yield const CommandStarted();
    started.complete();
    yield CommandOutput(OutputStreamKind.stdout, utf8.encode('final output'));
    yield await exit.future;
  }

  @override
  Future<void> cancel(String runId) async {
    if (!stop.isCompleted) stop.complete(runId);
    throw StateError('synthetic_stop_error');
  }
}

class _PausedShellRuntime extends FakeWorkspaceRuntime {
  final firstStarted = Completer<void>();
  final secondStarted = Completer<void>();
  final releaseFirst = Completer<void>();

  @override
  Stream<CommandEvent> run(CommandRequest request) async* {
    requests.add(request);
    yield const CommandStarted();
    if (request.command == 'first') {
      firstStarted.complete();
      await releaseFirst.future;
    } else {
      secondStarted.complete();
    }
    await File(
      p.join(_requestHostCwd(request), '${request.command}.txt'),
    ).writeAsString('done');
    yield const CommandExited(
      exitCode: 0,
      timedOut: false,
      cancelled: false,
      interrupted: false,
      duration: Duration.zero,
    );
  }
}

void main() {
  final canRunReal = Platform.isMacOS || Platform.isLinux;

  late Directory tmp;
  late PathProviderPlatform originalPaths;
  late Directory workspaceDir;
  late Directory sessionDir;
  late Directory skillsDir;
  late Map<String, Map<String, dynamic>> extrasById;
  late List<String> touched;
  late ToolRunRegistry registry;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('kelivo_ws_tools_');
    originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = FakePathProviderPlatform(tmp.path);
    SandboxPathResolver.debugSetDirs(docsDir: tmp.path);
    workspaceDir = Directory(p.join(tmp.path, 'ws'))..createSync();
    sessionDir = Directory(p.join(tmp.path, 'session'))..createSync();
    Directory(p.join(sessionDir.path, 'attachments')).createSync();
    Directory(p.join(sessionDir.path, 'outputs')).createSync();
    skillsDir = Directory(p.join(tmp.path, 'skills'))..createSync();
    extrasById = <String, Map<String, dynamic>>{};
    touched = <String>[];
    registry = ToolRunRegistry();
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPaths;
    SandboxPathResolver.debugSetDirs();
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  Workspace workspace({bool shellNeedsApproval = false}) {
    return Workspace(
      id: 'ws1',
      name: 'Test',
      kind: WorkspaceKind.managed,
      shellNeedsApproval: shellNeedsApproval,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  }

  WorkspaceToolContext ctx({
    bool fullAccess = true,
    bool toolsUsed = false,
    bool shellNeedsApproval = false,
    RuntimeStatus? status,
    bool runtimeRegistered = true,
    Set<String> disabledTools = const {},
    List<Mount> externalMounts = const [],
    Future<List<Mount>> Function()? loadExternalMounts,
    Directory? workspaceOverride,
    Directory? sessionOverride,
    String conversationId = 'conv-1',
  }) {
    final root = workspaceOverride ?? workspaceDir;
    final session = sessionOverride ?? sessionDir;
    final paths = WorkspacePaths.sandboxed(
      externalMounts: externalMounts,
      loadExternalMounts: loadExternalMounts,
      workspaceHostRoot: root.path,
      sessionHostDir: session.path,
      skillsHostDir: skillsDir.path,
    );
    return WorkspaceToolContext(
      workspace: workspace(
        shellNeedsApproval: shellNeedsApproval,
      ).copyWith(disabledTools: disabledTools),
      permissionMode: fullAccess
          ? ToolPermissionMode.fullAccess
          : ToolPermissionMode.requestApproval,
      binding: WorkspaceBinding(workspaceId: 'ws1', toolsUsed: toolsUsed),
      paths: paths,
      sessionDir: session,
      outputsDir: Directory(p.join(session.path, 'outputs')),
      conversationId: conversationId,
      runtimeStatus: status ?? const RuntimeStatus(ready: true, engine: 'fake'),
      runtimeRegistered: runtimeRegistered,
    );
  }

  WorkspaceToolsService service({
    WorkspaceRuntime? runtime,
    bool registerRuntime = true,
    Future<void> Function()? refreshSkills,
    Future<EnvironmentExecutionConfig> Function()? loadEnvironment,
    ToolPermissionState? Function(String)? readPermissionState,
  }) {
    final provider = WorkspaceRuntimeProvider();
    if (registerRuntime && runtime != null) {
      provider.register(runtime);
    }
    return WorkspaceToolsService(
      registry: registry,
      runtimeProvider: provider,
      refreshSkills: refreshSkills,
      loadEnvironment: loadEnvironment,
      readPermissionState: readPermissionState,
      updateConversationExtras: (id, update) async {
        extrasById[id] = update(extrasById[id] ?? <String, dynamic>{});
      },
      touchLastUsed: (id) async => touched.add(id),
    );
  }

  ClientToolResult client(Object? raw) => ClientToolResult.fromHandler(raw);

  for (final removed in ['replacement', 'teardown']) {
    test('a retired guest run delivers its real exit after $removed', () async {
      final runtime = _CancelFailure();
      final tools = service(runtime: runtime);
      final pending = tools.handle(ctx(), 'shell', {
        'command': 'hold',
      }, toolCallId: 'held');
      await runtime.started.future.timeout(const Duration(seconds: 3));
      final old = registry.running.single;
      if (removed == 'replacement') {
        registry.start(
          'held',
          'shell',
          conversationId: 'conv-1',
          runtimeRunId: 'replacement-run',
        );
        addTearDown(registry.dispose);
      } else {
        registry.dispose();
      }
      runtime.exit.complete(
        const CommandExited(
          exitCode: 0,
          timedOut: false,
          cancelled: false,
          interrupted: false,
          duration: Duration.zero,
        ),
      );
      final result = client(await pending.timeout(const Duration(seconds: 3)));
      expect(
        jsonDecode(result.content)['exit_code'],
        0,
        reason: result.content,
      );
      expect(jsonDecode(result.content)['stdout'], 'final output');
      expect(old.hasOutputBuffers, isFalse);
      expect(old.awaitingHandoff, isFalse);
      if (removed == 'replacement') {
        expect(registry.running.single.runtimeRunId, 'replacement-run');
      }
    });
  }

  for (final didCancel in [true, false]) {
    test(
      'a failed guest stop awaits real exit (cancelled=$didCancel)',
      () async {
        final runtime = _CancelFailure();
        final tools = service(runtime: runtime);
        final cancel = Completer<void>();
        final token = ToolCallCancellation(
          isCancelled: () => cancel.isCompleted,
          cancelled: cancel.future,
        );
        final pending = token.run(
          () => tools.handle(ctx(), 'shell', {
            'command': 'hold',
          }, toolCallId: 'held'),
        );
        await runtime.started.future.timeout(const Duration(seconds: 3));
        cancel.complete();
        final id = await runtime.stop.future.timeout(
          const Duration(seconds: 3),
        );
        expect(id, runtime.requests.single.runId);
        await Future<void>.delayed(Duration.zero);
        expect(registry.running.single.runtimeRunId, id);
        runtime.exit.complete(
          CommandExited(
            exitCode: didCancel ? 137 : 0,
            timedOut: false,
            cancelled: didCancel,
            interrupted: false,
            duration: Duration.zero,
          ),
        );
        final result = client(
          await pending.timeout(const Duration(seconds: 3)),
        );
        expect(result.content, isNot(contains('synthetic_stop_error')));
        expect(jsonDecode(result.content)['cancelled'], didCancel);
        expect(registry.running, isEmpty);
        expect(token.listenerCount, 0);
      },
    );
  }

  Map<String, dynamic> jsonOf(Object? raw) {
    final decoded = jsonDecode(client(raw).content);
    return Map<String, dynamic>.from(decoded as Map);
  }

  WorkspaceToolMetadata metaOf(Object? raw) {
    return WorkspaceToolMetadata.fromJson(client(raw).metadata!);
  }

  File guestFile(WorkspaceToolContext context, String path) =>
      File(context.paths.resolve(path, cwd: context.cwd).hostPath);

  test(
    'environment injection uses raw values but shell and file results are private',
    () async {
      const secret = 'test-token-秘密-123';
      var config = EnvironmentExecutionConfig(variables: {'TOKEN': secret});
      final runtime = FakeWorkspaceRuntime(useRealProcess: true);
      final tools = service(
        runtime: runtime,
        loadEnvironment: () async => config,
      );
      final context = ctx();
      final raw = await tools.handle(context, 'shell', {
        'command':
            r'printf "%s" "$TOKEN"; printf "%s" "$TOKEN" >&2; printf "%s" "$TOKEN" > secret.txt; exit 1',
      }, toolCallId: 'env-shell');
      expect(runtime.requests.single.env['TOKEN'], secret);
      expect(runtime.requests.single.env['NO_COLOR'], '1');
      expect(client(raw).content, isNot(contains(secret)));
      expect(jsonOf(raw)['exit_code'], 1);
      expect(metaOf(raw).stdoutPreview, secret);
      expect(metaOf(raw).stderrPreview, secret);
      final read = await tools.handle(context, 'read_file', {
        'path': 'secret.txt',
      }, toolCallId: 'env-read');
      expect(client(read).content, contains('[REDACTED]'));
      expect(client(read).content, isNot(contains(secret)));
      expect(metaOf(read).stdoutPreview, contains(secret));
      config = EnvironmentExecutionConfig(
        variables: {'TOKEN': secret},
        privacyMode: false,
      );
      final unmasked = await tools.handle(context, 'shell', {
        'command': r'printf "%s" "$TOKEN"',
      }, toolCallId: 'env-off');
      expect(client(unmasked).content, contains(secret));
      config = EnvironmentExecutionConfig();
      await tools.handle(context, 'shell', {
        'command': 'true',
      }, toolCallId: 'env-removed');
      expect(runtime.requests.last.env.containsKey('TOKEN'), isFalse);
    },
    skip: !canRunReal,
  );

  test(
    'execution and redaction share a snapshot when settings change mid-command',
    () async {
      var config = EnvironmentExecutionConfig(
        variables: {'TOKEN': 'old-secret'},
      );
      final tools = service(
        runtime: FakeWorkspaceRuntime(useRealProcess: true),
        loadEnvironment: () async => config,
        refreshSkills: () async {
          config = EnvironmentExecutionConfig(
            variables: {'TOKEN': 'new-secret'},
          );
        },
      );
      final output = await tools.handle(ctx(), 'shell', {
        'command': r'printf "%s" "$TOKEN"',
      }, toolCallId: 'snapshot');
      expect(client(output).content, isNot(contains('old-secret')));
      expect(metaOf(output).stdoutPreview, 'old-secret');
    },
    skip: !canRunReal,
  );

  test(
    'offloaded command output is redacted when the model reads it later',
    () async {
      const secret = 'long-output-secret-token';
      final stdout = List.filled(1600, '$secret\n').join();
      final runtime = FakeWorkspaceRuntime();
      runtime.enqueueNext([
        CommandOutput(
          OutputStreamKind.stdout,
          Uint8List.fromList(utf8.encode(stdout)),
        ),
        const CommandExited(
          exitCode: 0,
          timedOut: false,
          cancelled: false,
          interrupted: false,
          duration: Duration.zero,
        ),
      ]);
      final tools = service(
        runtime: runtime,
        loadEnvironment: () async =>
            EnvironmentExecutionConfig(variables: {'TOKEN': secret}),
      );
      final context = ctx();
      final result = await tools.handle(context, 'shell', {
        'command': 'produce-output',
      }, toolCallId: 'private-offload');
      final outputPath = jsonOf(result)['output_file'] as String;
      expect(client(result).content, isNot(contains(secret)));
      expect(outputPath, startsWith('/chat/outputs/'));
      expect(
        await guestFile(context, outputPath).readAsString(),
        contains(secret),
      );
      final read = await tools.handle(context, 'read_file', {
        'path': outputPath,
        'limit': 10,
      }, toolCallId: 'read-private-offload');
      expect(client(read).content, contains('[REDACTED]'));
      expect(client(read).content, isNot(contains(secret)));
      expect(metaOf(read).stdoutPreview, contains(secret));
    },
  );

  test('tool schema keeps the Android guest shell contract', () {
    final context = ctx();
    final definition = service()
        .buildToolDefinitions(context)
        .firstWhere((tool) => (tool['function'] as Map)['name'] == 'shell');
    final schema = (definition['function'] as Map)['description'] as String;
    final prompt = WorkspaceToolsService.buildPromptFragment(
      context,
      environmentVariableNames: ['API_KEY'],
    );
    expect(schema, contains('configured shell -lc'));
    expect(schema, contains('Environment > PRoot settings'));
    expect(schema, contains('Use non-interactive flags'));
    expect(schema, contains('/chat/outputs/<id>.txt'));
    final parameters =
        (definition['function'] as Map)['parameters'] as Map<String, dynamic>;
    final timeout = (parameters['properties'] as Map)['timeout_seconds'] as Map;
    expect(timeout['minimum'], 1);
    expect(timeout['maximum'], 3600);
    expect(timeout['description'], contains('range 1-3600'));
    expect(prompt, contains(r'Use $NAME references'));
    expect(schema, isNot(contains('native shell')));
  });

  test('unavailable guest environment points to workspace settings', () {
    final context = ctx(
      status: const RuntimeStatus(ready: false, engine: 'proot'),
    );
    final prompt = WorkspaceToolsService.buildPromptFragment(context);
    expect(prompt, contains('Sandbox environment not installed'));
    expect(prompt, isNot(contains('Default shell')));
  });

  test('workspace session facts are independent of file tool selection', () {
    String fragment(Set<String> disabled) =>
        WorkspaceToolsService.buildPromptFragment(
          ctx(disabledTools: disabled),
          environmentVariableNames: ['MODEL_ENV'],
        );
    const prefer = 'Prefer read_file, edit_file, and write_file over cat/sed.';
    final all = fragment({});
    expect(all, contains('MODEL_ENV'));
    expect(all, isNot(contains(prefer)));
    for (final text in [
      'Enabled tools:',
      'shell is one-shot',
      'Always read_file before editing.',
      'Use non-interactive flags',
      'long output is saved',
    ]) {
      expect(all, isNot(contains(text)));
    }
    final withoutShell = fragment({'shell'});
    expect(withoutShell, isNot(contains('MODEL_ENV')));
    expect(withoutShell, isNot(contains(prefer)));
    for (final name in ['read_file', 'edit_file', 'write_file']) {
      expect(fragment({name}), all, reason: name);
    }
    final edit = service()
        .buildToolDefinitions(ctx())
        .singleWhere((tool) => tool['function']['name'] == 'edit_file');
    expect(
      edit['function']['description'],
      contains('Read the file before editing.'),
    );
  });

  test('workspace prompt lists names without including values', () {
    final prompt = WorkspaceToolsService.buildPromptFragment(
      ctx(),
      environmentVariableNames: ['API_KEY', 'BASE_URL'],
    );
    expect(prompt, contains('API_KEY, BASE_URL'));
    expect(prompt, contains(r'Use $NAME references'));
  });

  test('post-command refresh runs for every execution outcome', () async {
    final runtime = FakeWorkspaceRuntime();
    var refreshes = 0;
    final tools = service(
      runtime: runtime,
      refreshSkills: () async {
        refreshes++;
      },
    );
    for (final status in [
      'ok',
      'failed',
      'cancelled',
      'timed_out',
      'no_exit',
    ]) {
      runtime.enqueueNext([
        const CommandStarted(pid: 0),
        if (status != 'no_exit')
          CommandExited(
            exitCode: status == 'ok' ? 0 : 1,
            timedOut: status == 'timed_out',
            cancelled: status == 'cancelled',
            interrupted: false,
            duration: Duration.zero,
          ),
      ]);
      await tools.handle(ctx(), 'shell', {
        'command': 'install',
      }, toolCallId: status);
    }
    expect(refreshes, 5);
    await tools.handle(ctx(), 'read_file', {
      'path': 'missing',
    }, toolCallId: 'read');
    await tools.handle(ctx(), 'write_file', {
      'path': 'workspace.txt',
      'content': 'project file',
    }, toolCallId: 'write-workspace');
    await tools.handle(ctx(), 'shell', {}, toolCallId: 'invalid');
    await tools.handle(ctx(disabledTools: {'shell'}), 'shell', {
      'command': 'install',
    }, toolCallId: 'disabled');
    await tools.handle(
      ctx(fullAccess: false, shellNeedsApproval: true),
      'shell',
      {'command': 'install'},
      toolCallId: 'denied',
      approvalService: _RecordingApproval()..allow = false,
    );
    expect(refreshes, 5);
  });

  test('refresh failures do not change a successful command result', () async {
    final tools = service(
      runtime: FakeWorkspaceRuntime(),
      refreshSkills: () async {
        throw const FileSystemException('unavailable');
      },
    );
    final result = await tools.handle(ctx(), 'shell', {
      'command': 'echo done',
    }, toolCallId: 'refresh-fails');
    expect(metaOf(result).status, 'ok');
    expect(jsonOf(result)['exit_code'], 0);
  });

  test(
    'disabled tools are omitted and rejected before any side effects',
    () async {
      final tools = service(
        runtime: FakeWorkspaceRuntime(useRealProcess: true),
      );
      final context = ctx(disabledTools: WorkspaceToolsService.toolNames);
      expect(tools.buildToolDefinitions(context), isEmpty);
      final approval = _RecordingApproval();
      final target = File(p.join(workspaceDir.path, 'untouched.txt'));
      await target.writeAsString('original');
      for (final name in WorkspaceToolsService.toolNames) {
        final result = await tools.handle(
          context,
          name,
          {
            'path': '/workspace/untouched.txt',
            'command': 'exit 0',
            'content': 'changed',
            'old_string': 'original',
            'new_string': 'changed',
            'pattern': '*',
          },
          toolCallId: 'disabled-$name',
          approvalService: approval,
        );
        expect(jsonOf(result)['error'], 'tool_disabled', reason: name);
      }
      expect(await target.readAsString(), 'original');
      expect(approval.calls, 0);
      expect(extrasById, isEmpty);
      expect(touched, isEmpty);
      expect(
        WorkspaceToolsService.buildPromptFragment(context),
        isNot(contains('shell is one-shot')),
      );
    },
  );

  test(
    'execution rechecks current switches after definitions were built',
    () async {
      var enabled = true;
      final tools = WorkspaceToolsService(isToolEnabled: (_, _) => enabled);
      final context = ctx();
      expect(tools.buildToolDefinitions(context), hasLength(8));
      enabled = false;
      expect(
        jsonOf(
          await tools.handle(
            context,
            'list_dir',
            {},
            toolCallId: 'disabled-later',
          ),
        )['error'],
        'tool_disabled',
      );
      enabled = true;
      expect(
        metaOf(
          await tools.handle(
            context,
            'list_dir',
            {},
            toolCallId: 'enabled-again',
          ),
        ).status,
        'ok',
      );
    },
  );

  group('shell', () {
    test(
      'normalizes progress before output limits and shares the result',
      () async {
        final runtime = FakeWorkspaceRuntime();
        runtime.enqueueNext([
          CommandOutput(
            OutputStreamKind.stdout,
            utf8.encode('header\r\n${'\rdownloading 1234567890' * 10000}'),
          ),
          CommandOutput(OutputStreamKind.stderr, utf8.encode('10%\r')),
          CommandOutput(
            OutputStreamKind.stdout,
            utf8.encode('\r\x1b[32m完成 😀'),
          ),
          CommandOutput(OutputStreamKind.stderr, utf8.encode('100%\r')),
          CommandOutput(OutputStreamKind.stdout, utf8.encode('\x1b[0m\r')),
          CommandOutput(OutputStreamKind.stderr, utf8.encode('\n')),
          const CommandExited(
            exitCode: 0,
            timedOut: false,
            cancelled: false,
            interrupted: false,
            duration: Duration.zero,
          ),
        ]);
        final tools = service(runtime: runtime);
        final result = await tools.handle(ctx(), 'shell', {
          'command': 'download',
        }, toolCallId: 'progress');
        final payload = jsonOf(result);
        final meta = metaOf(result);
        final run = registry.of('progress', conversationId: 'conv-1')!;
        expect(payload['stdout'], 'header\n完成 😀');
        expect(payload['stderr'], '100%\n');
        expect(payload['truncated'], isNot(true));
        expect(payload['output_file'], isNull);
        expect(meta.stdoutPreview, payload['stdout']);
        expect(meta.stderrPreview, payload['stderr']);
        expect(run.stdoutSoFar, payload['stdout']);
        expect(run.stderrSoFar, payload['stderr']);
        expect(run.tailLines, ['header', '完成 😀', '100%']);
        expect(run.totalBytes, greaterThan(128 * 1024));
        expect(run.stdoutTruncated, isFalse);
      },
    );

    test(
      'offloaded shell text is normalized while file contents stay intact',
      () async {
        final log = '${'log line\n' * 5000}10%\r100%';
        final runtime = FakeWorkspaceRuntime();
        runtime.enqueueNext([
          CommandOutput(OutputStreamKind.stdout, utf8.encode(log)),
          CommandOutput(
            OutputStreamKind.stderr,
            utf8.encode('\x1b[31merror\x1b[0m\r\n'),
          ),
          const CommandExited(
            exitCode: 1,
            timedOut: false,
            cancelled: false,
            interrupted: false,
            duration: Duration.zero,
          ),
        ]);
        final tools = service(runtime: runtime);
        final context = ctx();
        final result = await tools.handle(context, 'shell', {
          'command': 'download',
        }, toolCallId: 'progress-log');
        final outputPath = jsonOf(result)['output_file'] as String;
        expect(outputPath, startsWith('/chat/outputs/'));
        final stored = await guestFile(context, outputPath).readAsString();
        expect(stored, contains('${'log line\n' * 5000}100%'));
        expect(stored, contains('error\n'));
        expect(stored, isNot(contains('\r')));
        expect(stored, isNot(contains('\x1b')));
        expect(metaOf(result).stdoutPreview, endsWith('100%'));
        expect(metaOf(result).stderrPreview, 'error\n');

        const rawFile = '10%\r50%\r100%';
        await File(p.join(workspaceDir.path, 'raw.txt')).writeAsString(rawFile);
        final read = await tools.handle(context, 'read_file', {
          'path': 'raw.txt',
        }, toolCallId: 'read-raw');
        expect(
          await File(p.join(workspaceDir.path, 'raw.txt')).readAsString(),
          rawFile,
        );
        for (final frame in ['10%', '50%', '100%']) {
          expect(client(read).content, contains(frame));
        }
      },
    );

    test(
      'happy path prints stdout and exit 0',
      skip: canRunReal ? false : 'needs /bin/sh',
      () async {
        final tools = service(
          runtime: FakeWorkspaceRuntime(useRealProcess: true),
        );
        final result = await tools.handle(ctx(), 'shell', {
          'command': r"printf 'a\nb'",
        }, toolCallId: 'run-printf');
        final payload = jsonOf(result);
        expect(payload['stdout'], contains('a'));
        expect(payload['stdout'], contains('b'));
        expect(payload['exit_code'], 0);
        expect(payload['timed_out'], isFalse);
        expect(metaOf(result).status, 'ok');
      },
    );

    test(
      'non-zero exit code is reported',
      skip: canRunReal ? false : 'needs /bin/sh',
      () async {
        final tools = service(
          runtime: FakeWorkspaceRuntime(useRealProcess: true),
        );
        final payload = jsonOf(
          await tools.handle(ctx(), 'shell', {
            'command': 'exit 7',
          }, toolCallId: 'run-exit'),
        );
        expect(payload['exit_code'], 7);
      },
    );

    test(
      'timeout_seconds: 1 kills sleep 5',
      skip: canRunReal ? false : 'needs /bin/sh',
      () async {
        final tools = service(
          runtime: FakeWorkspaceRuntime(useRealProcess: true),
        );
        final result = await tools.handle(ctx(), 'shell', {
          'command': 'sleep 5',
          'timeout_seconds': 1,
        }, toolCallId: 'run-sleep');
        expect(jsonOf(result)['timed_out'], isTrue);
        expect(metaOf(result).status, 'timeout');
      },
    );

    test(
      'large outputs have distinct files even when parallel conversations reuse a tool call ID',
      skip: canRunReal ? false : 'needs /bin/sh',
      () async {
        final tools = service(
          runtime: FakeWorkspaceRuntime(useRealProcess: true),
        );
        final results = await Future.wait([
          for (final start in [1, 2])
            tools.handle(ctx(conversationId: 'child-$start'), 'shell', {
              'command': 'seq $start 20000',
            }, toolCallId: 'run-seq'),
        ]);
        final result = results.first;
        final payload = jsonOf(result);
        expect(payload['truncated'], isTrue);
        expect(payload['output_file'], isNotNull);
        final outputPath = payload['output_file'] as String;
        expect(outputPath, startsWith('/chat/outputs/'));
        final offload = guestFile(ctx(), outputPath);
        final second = guestFile(
          ctx(conversationId: 'child-2'),
          jsonOf(results.last)['output_file'] as String,
        );
        expect(offload.path, isNot(second.path));
        expect(offload.readAsLinesSync()[1], '1');
        expect(second.readAsLinesSync()[1], '2');
        expect(
          metaOf(result).files
              .where((file) => file.role == WorkspaceFileRole.log)
              .single
              .link,
          isNotNull,
        );
      },
    );

    test(
      'shell results do not report the files a command wrote',
      skip: canRunReal ? false : 'needs /bin/sh',
      () async {
        final tools = service(
          runtime: FakeWorkspaceRuntime(useRealProcess: true),
        );
        final result = await tools.handle(ctx(), 'shell', {
          'command': 'echo hi > new.txt',
        }, toolCallId: 'run-write');
        expect(File(p.join(workspaceDir.path, 'new.txt')).existsSync(), isTrue);
        expect(jsonOf(result).containsKey('changed_files'), isFalse);
        expect(metaOf(result).files, isEmpty);
      },
    );

    test('shells sharing a workspace run at the same time', () async {
      final secondSession = await Directory(
        p.join(tmp.path, 'session-2'),
      ).create();
      final runtime = _PausedShellRuntime();
      final first = service(
        runtime: runtime,
      ).handle(ctx(), 'shell', {'command': 'first'}, toolCallId: 'first');
      await runtime.firstStarted.future.timeout(const Duration(seconds: 3));
      final second = service(runtime: runtime).handle(
        ctx(sessionOverride: secondSession, conversationId: 'conv-2'),
        'shell',
        {'command': 'second'},
        toolCallId: 'second',
      );
      try {
        final result = await second.timeout(const Duration(seconds: 3));
        expect(runtime.releaseFirst.isCompleted, isFalse);
        expect(metaOf(result).status, 'ok');
        // The other conversation's shell is still writing into the same
        // workspace; nothing of it may be attributed to this call.
        expect(metaOf(result).files, isEmpty);
        expect(jsonOf(result).containsKey('changed_files'), isFalse);
      } finally {
        runtime.releaseFirst.complete();
        await Future.wait([first, second]);
      }
      expect(metaOf(await first).files, isEmpty);
    });

    for (final tool in ['write_file', 'edit_file']) {
      test('$tool does not wait for a running shell', () async {
        final other = File(p.join(workspaceDir.path, 'other.txt'));
        if (tool == 'edit_file') await other.writeAsString('original');
        final runtime = _PausedShellRuntime();
        final tools = service(runtime: runtime);
        final first = tools.handle(ctx(), 'shell', {
          'command': 'first',
        }, toolCallId: 'first');
        await runtime.firstStarted.future.timeout(const Duration(seconds: 3));
        try {
          final write = await tools
              .handle(ctx(conversationId: 'conv-2'), tool, {
                'path': '/workspace/other.txt',
                if (tool == 'write_file') 'content': 'updated',
                if (tool == 'edit_file') ...{
                  'old_string': 'original',
                  'new_string': 'updated',
                },
              }, toolCallId: 'write')
              .timeout(const Duration(seconds: 3));
          expect(runtime.releaseFirst.isCompleted, isFalse);
          expect(await other.readAsString(), 'updated');
          expect(metaOf(write).files.map((file) => p.basename(file.path)), [
            'other.txt',
          ]);
        } finally {
          runtime.releaseFirst.complete();
          await first;
        }
        expect(metaOf(await first).files, isEmpty);
      });
    }

    test('a shell starts while a web app storage write is in flight', () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final storage = WorkspaceAppStorage(
        root: await workspaceDir.resolveSymbolicLinks(),
        directory: 'notes.app.html.data',
        authorize: (_, write) async {
          if (write && !entered.isCompleted) {
            entered.complete();
            await release.future;
          }
        },
      );
      final write = storage.write('state.txt', 'web app data', null);
      await entered.future.timeout(const Duration(seconds: 3));
      final runtime = _PausedShellRuntime()..releaseFirst.complete();
      try {
        final shell = await service(runtime: runtime)
            .handle(ctx(), 'shell', {'command': 'first'}, toolCallId: 'shell')
            .timeout(const Duration(seconds: 3));
        expect(metaOf(shell).status, 'ok');
      } finally {
        release.complete();
        await write;
      }
      expect((await storage.read('state.txt'))['content'], 'web app data');
    });

    test('environment_not_ready when runtime is null', () async {
      final tools = service(registerRuntime: false);
      final result = await tools.handle(
        ctx(runtimeRegistered: false, status: null),
        'shell',
        {'command': 'echo hi'},
        toolCallId: 'run-none',
      );
      final payload = jsonOf(result);
      expect(payload['error'], 'environment_not_ready');
      expect(payload['instruction'], contains('Settings → Workspace'));
      expect(metaOf(result).status, 'error');
      expect(metaOf(result).code, 'environment_not_ready');
    });
  });

  group('file tools', () {
    test(
      'external mounts appear in prompt and readonly beats allow-all',
      () async {
        final dir = Directory(p.join(tmp.path, 'external'))..createSync();
        final file = File(p.join(dir.path, 'note.txt'))
          ..writeAsStringSync('original');
        const guest = '/mounts/Notes';
        final context = ctx(
          externalMounts: [Mount(host: dir.path, guest: guest, readOnly: true)],
        );
        final prompt = WorkspaceToolsService.buildPromptFragment(context);
        expect(prompt, contains('/mounts/<name>/'));
        expect(
          prompt,
          contains('File tools reject writes to read-only mounts'),
        );
        expect(prompt, isNot(contains('<external_mounts>')));
        expect(prompt, contains('Read-only: $guest.'));
        expect(prompt, contains('respect this in Shell too'));
        final approval = _RecordingApproval();
        final result = await service().handle(
          context,
          'write_file',
          {'path': '$guest/note.txt', 'content': 'bad'},
          toolCallId: 'mount-write',
          approvalService: approval,
        );
        expect(metaOf(result).code, 'mount_readonly');
        expect(approval.calls, 0);
        expect(file.readAsStringSync(), 'original');
      },
    );

    test(
      'mount permission is rechecked before the actual file write',
      () async {
        final dir = Directory(p.join(tmp.path, 'external'))..createSync();
        final file = File(p.join(dir.path, 'note.txt'))
          ..writeAsStringSync('original');
        const guest = '/mounts/Notes';
        var resolves = 0;
        List<Mount> current() => [
          Mount(host: dir.path, guest: guest, readOnly: resolves > 1),
        ];
        final context = ctx(
          externalMounts: current(),
          loadExternalMounts: () async {
            resolves++;
            return current();
          },
        );
        final approval = _RecordingApproval();
        final result = await service().handle(
          context,
          'write_file',
          {'path': '$guest/note.txt', 'content': 'bad'},
          toolCallId: 'mount-write',
          approvalService: approval,
        );
        expect(approval.calls, 0);
        expect(metaOf(result).status, 'denied');
        expect(file.readAsStringSync(), 'original');
      },
    );

    test('read_file numbers text and reports next offset', () async {
      File(p.join(workspaceDir.path, 'n.txt')).writeAsStringSync('a\nb\nc\n');
      final tools = service();
      final result = await tools.handle(ctx(), 'read_file', {
        'path': '/workspace/n.txt',
        'offset': 2,
        'limit': 1,
      }, toolCallId: 'read-1');
      final text = client(result).content;
      expect(text, contains('     2|b'));
      expect(text, contains('(more lines: use offset=3)'));
    });

    test('read_file binary returns hex preview', () async {
      File(
        p.join(workspaceDir.path, 'blob.bin'),
      ).writeAsBytesSync(Uint8List.fromList([0x00, 0x01, 0xFF]));
      final payload = jsonOf(
        await service().handle(ctx(), 'read_file', {
          'path': '/workspace/blob.bin',
        }, toolCallId: 'read-bin'),
      );
      expect(payload['binary'], isTrue);
      expect(payload['hex_preview'], contains('00'));
    });

    test('read_file image returns a structured image result', () async {
      File(
        p.join(workspaceDir.path, 'pic.png'),
      ).writeAsBytesSync(img.encodePng(img.Image(width: 2, height: 2)));
      final result = client(
        await service().handle(ctx(), 'read_file', {
          'path': '/workspace/pic.png',
        }, toolCallId: 'read-img'),
      );
      expect(result.content, contains('![]('));
      expect(result.metadata, contains(kMcpResultMetadataKey));
    });

    test('write_file and edit_file content shapes', () async {
      final tools = service();
      final context = ctx();
      final target = p.join(workspaceDir.path, 'note.txt');
      final written = jsonOf(
        await tools.handle(context, 'write_file', {
          'path': '/workspace/note.txt',
          'content': 'hello world',
        }, toolCallId: 'write-1'),
      );
      expect(written['ok'], isTrue);
      expect(written['bytes'], greaterThan(0));
      expect(written['created'], isTrue);
      expect(written['path'], endsWith('note.txt'));
      expect(written.containsKey('diff'), isFalse);

      final edited = await tools.handle(context, 'edit_file', {
        'path': '/workspace/note.txt',
        'old_string': 'hello',
        'new_string': 'howdy',
      }, toolCallId: 'edit-1');
      final body = jsonOf(edited);
      expect(body['ok'], isTrue);
      expect(body['replacements'], 1);
      expect(body['strategy'], isNotEmpty);
      expect(body.containsKey('diff'), isFalse);
      expect(body['added'], isNotNull);
      expect(body['removed'], isNotNull);
      expect(metaOf(edited).diff, isNotNull);
      expect(File(target).readAsStringSync(), contains('howdy'));
    });

    test('edit failure message is passed through', () async {
      File(p.join(workspaceDir.path, 'x.txt')).writeAsStringSync('abc');
      final result = await service().handle(ctx(), 'edit_file', {
        'path': '/workspace/x.txt',
        'old_string': 'zzz',
        'new_string': 'yyy',
      }, toolCallId: 'edit-fail');
      final body = jsonOf(result);
      expect(body['error'], 'edit_failed');
      expect(body['message'], contains('old_string'));
    });

    test('list_dir / glob / grep listings', () async {
      Directory(p.join(workspaceDir.path, 'sub')).createSync();
      File(
        p.join(workspaceDir.path, 'sub', 'a.txt'),
      ).writeAsStringSync('needle');
      File(p.join(workspaceDir.path, 'b.md')).writeAsStringSync('hi');
      final tools = service();
      final context = ctx();

      final listing = client(
        await tools.handle(context, 'list_dir', {
          'path': '/workspace',
        }, toolCallId: 'list-1'),
      ).content;
      expect(listing, contains('sub/'));
      expect(listing, contains('b.md'));

      final glob = client(
        await tools.handle(context, 'glob', {
          'pattern': '**/*.txt',
          'path': '/workspace',
        }, toolCallId: 'glob-1'),
      ).content;
      expect(glob, contains('a.txt'));

      final grep = client(
        await tools.handle(context, 'grep', {
          'pattern': 'needle',
          'path': '/workspace',
        }, toolCallId: 'grep-1'),
      ).content;
      expect(grep, contains('needle'));
    });

    test('skills writes cannot follow a link outside the sandbox', () async {
      final outside = File(p.join(tmp.path, 'outside.txt'))
        ..writeAsStringSync('old');
      Link(p.join(skillsDir.path, 'link.txt')).createSync(outside.path);
      final result = await service().handle(
        ctx(fullAccess: true),
        'write_file',
        {'path': '/skills/link.txt', 'content': 'new'},
        toolCallId: 'skill-write',
      );
      expect(jsonOf(result)['error'], 'path_outside');
      expect(metaOf(result).status, 'denied');
      expect(outside.readAsStringSync(), 'old');
    });

    test('skill writes protect bundle receipts and staging paths', () async {
      final receipt = File(p.join(skillsDir.path, '.bundled-skill-creator'))
        ..writeAsStringSync('1\n');
      Link(p.join(skillsDir.path, 'receipt.txt')).createSync(receipt.path);
      final tools = service();
      for (final path in [
        '/skills/.bundled-skill-creator',
        '/skills/receipt.txt',
        '/skills/.bundled-visualize/SKILL.md',
      ]) {
        final result = await tools.handle(ctx(), 'write_file', {
          'path': path,
          'content': 'overwritten',
        }, toolCallId: 'metadata-write');
        expect(metaOf(result).status, 'denied');
        expect(jsonOf(result)['message'], contains('skill library metadata'));
      }
      expect(receipt.readAsStringSync(), '1\n');
      expect(
        Directory(p.join(skillsDir.path, '.bundled-visualize')).existsSync(),
        isFalse,
      );
    });

    test('only skill entrypoint writes rescan the library', () async {
      var refreshes = 0;
      final tools = service(
        refreshSkills: () async {
          refreshes++;
        },
      );
      final context = ctx();
      const resource = '/skills/demo/references/example.md';
      final writeResource = await tools.handle(context, 'write_file', {
        'path': resource,
        'content': 'example',
      }, toolCallId: 'resource');
      expect(metaOf(writeResource).status, 'ok');
      expect(refreshes, 0);

      final writeEntrypoint = await tools.handle(context, 'write_file', {
        'path': '/skills/demo/SKILL.md',
        'content': 'original',
      }, toolCallId: 'entrypoint');
      expect(metaOf(writeEntrypoint).status, 'ok');
      expect(refreshes, 1);

      final editResource = await tools.handle(context, 'edit_file', {
        'path': resource,
        'old_string': 'example',
        'new_string': 'changed',
      }, toolCallId: 'edit-resource');
      expect(metaOf(editResource).status, 'ok');
      expect(refreshes, 1);

      Link(
        p.join(workspaceDir.path, 'skill-alias.md'),
      ).createSync(p.join(skillsDir.path, 'demo', 'SKILL.md'));
      final editEntrypoint = await tools.handle(context, 'edit_file', {
        'path': '/workspace/skill-alias.md',
        'old_string': 'original',
        'new_string': 'changed',
      }, toolCallId: 'edit-entrypoint');
      expect(metaOf(editEntrypoint).status, 'ok');
      expect(refreshes, 2);
    });
  });

  group('approval', () {
    test(
      'shell reads grants and revocations during the same generation',
      () async {
        var binding = const ToolPermissionState(workspaceId: 'ws1');
        final approval = _RecordingApproval();
        final tools = service(
          runtime: FakeWorkspaceRuntime(),
          readPermissionState: (id) {
            expect(id, 'conv-1');
            return binding;
          },
        );
        final context = ctx(fullAccess: false, shellNeedsApproval: true);
        Future<void> run(String id) async {
          final result = await tools.handle(
            context,
            'shell',
            {'command': 'printf ok'},
            toolCallId: id,
            approvalService: approval,
          );
          expect(jsonOf(result)['exit_code'], 0);
        }

        await run('before-grant');
        expect(approval.calls, 1);
        binding = const ToolPermissionState(
          workspaceId: 'ws1',
          mode: ToolPermissionMode.fullAccess,
        );
        await run('after-grant');
        await run('next-command');
        expect(approval.calls, 1);
        binding = const ToolPermissionState(workspaceId: 'ws1');
        await run('after-revoke');
        expect(approval.calls, 2);
      },
    );

    test(
      'shell never reuses a stale grant after revocation or rebinding',
      () async {
        for (final binding in <ToolPermissionState?>[
          null,
          const ToolPermissionState(),
          const ToolPermissionState(workspaceId: 'ws1'),
          const ToolPermissionState(
            workspaceId: 'other',
            mode: ToolPermissionMode.fullAccess,
          ),
        ]) {
          final approval = _RecordingApproval();
          final tools = service(
            runtime: FakeWorkspaceRuntime(),
            readPermissionState: (_) => binding,
          );
          await tools.handle(
            ctx(fullAccess: true, shellNeedsApproval: true),
            'shell',
            {'command': 'printf ok'},
            toolCallId: 'stale-grant',
            approvalService: approval,
          );
          expect(approval.calls, binding?.workspaceId == 'ws1' ? 1 : 0);
        }
      },
    );

    test('pending shell carries its workspace for session approval', () async {
      final approval = ToolApprovalService();
      addTearDown(approval.dispose);
      final pending = Completer<void>();
      approval.addListener(() {
        if (approval.hasPending && !pending.isCompleted) pending.complete();
      });
      var state = const ToolPermissionState(workspaceId: 'ws1');
      final result =
          service(
            runtime: FakeWorkspaceRuntime(),
            readPermissionState: (_) => state,
          ).handle(
            ctx(fullAccess: false, shellNeedsApproval: true),
            'shell',
            {'command': 'printf ok'},
            toolCallId: 'pending-shell',
            approvalService: approval,
          );
      await pending.future;
      expect(approval.pendingRequests.single.workspaceId, 'ws1');
      state = const ToolPermissionState(
        workspaceId: 'ws1',
        mode: ToolPermissionMode.fullAccess,
      );
      approval.approveConversationTools(
        conversationId: 'conv-1',
        workspaceId: 'ws1',
      );
      expect(jsonOf(await result)['exit_code'], 0);
    });

    test('shell asks when shellNeedsApproval', () async {
      final approval = _RecordingApproval();
      final runtime = _SandboxedRuntime();
      final tools = service(runtime: runtime);
      await tools.handle(
        ctx(fullAccess: false, shellNeedsApproval: true),
        'shell',
        {'command': 'printf ok'},
        toolCallId: 'appr-1',
        approvalService: approval,
      );
      expect(approval.calls, 1);
      expect(approval.lastName, 'shell');
    });

    test('shell skips approval when fullAccess', () async {
      final approval = _RecordingApproval();
      final runtime = _SandboxedRuntime();
      final tools = service(runtime: runtime);
      await tools.handle(
        ctx(fullAccess: true, shellNeedsApproval: true),
        'shell',
        {'command': 'printf ok'},
        toolCallId: 'appr-2',
        approvalService: approval,
      );
      expect(approval.calls, 0);
    });

    test('guest shell follows shellNeedsApproval in request mode', () async {
      final approval = _RecordingApproval();
      final tools = service(
        runtime: FakeWorkspaceRuntime(useRealProcess: canRunReal),
      );
      await tools.handle(
        ctx(fullAccess: false),
        'shell',
        {'command': 'printf ok'},
        toolCallId: 'appr-3',
        approvalService: approval,
      );
      expect(approval.calls, 0);
    });

    test(
      'guest outside write is rejected even when approval is available',
      () async {
        final approval = _RecordingApproval()..allow = false;
        final outside = File(p.join(tmp.path, 'outside.txt'))
          ..writeAsStringSync('original');
        Link(p.join(workspaceDir.path, 'escape.txt')).createSync(outside.path);
        final result = await service().handle(
          ctx(fullAccess: false),
          'write_file',
          {'path': '/workspace/escape.txt', 'content': 'nope'},
          toolCallId: 'appr-out',
          approvalService: approval,
        );
        expect(approval.calls, 0);
        expect(jsonOf(result)['error'], 'path_outside');
        expect(outside.readAsStringSync(), 'original');
      },
    );
  });

  test(
    'file tools return the same reference and only mutations are produced',
    () async {
      final tools = service();
      final context = ctx();
      final fileName = Platform.isWindows ? 'report 报告.txt' : 'report:报告.txt';
      final path = '/workspace/$fileName';
      final write = metaOf(
        await tools.handle(context, 'write_file', {
          'path': path,
          'content': 'needle\nneedle',
        }, toolCallId: 'w'),
      );
      final read = metaOf(
        await tools.handle(context, 'read_file', {
          'path': path,
        }, toolCallId: 'r'),
      );
      final glob = metaOf(
        await tools.handle(context, 'glob', {
          'pattern': '*.txt',
        }, toolCallId: 'g'),
      );
      final grep = metaOf(
        await tools.handle(context, 'grep', {
          'pattern': 'needle',
        }, toolCallId: 's'),
      );
      final edit = metaOf(
        await tools.handle(context, 'edit_file', {
          'path': path,
          'old_string': 'needle',
          'new_string': 'updated',
          'replace_all': true,
        }, toolCallId: 'e'),
      );
      expect(
        write.files.single.link,
        Platform.isWindows
            ? 'kelivo://workspace/report%20%E6%8A%A5%E5%91%8A.txt'
            : 'kelivo://workspace/report%3A%E6%8A%A5%E5%91%8A.txt',
      );
      expect(
        KelivoLink.tryParse(write.files.single.link!)?.relativePath,
        fileName,
      );
      for (final result in [read, glob, grep, edit]) {
        expect(result.files.single.link, write.files.single.link);
        expect(result.files.single.path, path);
      }
      expect(grep.count, 2);
      expect(
        [
          read,
          glob,
          grep,
        ].expand((meta) => meta.files).any((f) => f.isProduced),
        isFalse,
      );
      expect(write.files.single.role, WorkspaceFileRole.created);
      expect(edit.files.single.role, WorkspaceFileRole.modified);
      final noop = metaOf(
        await tools.handle(context, 'edit_file', {
          'path': path,
          'old_string': 'updated',
          'new_string': 'updated',
          'replace_all': true,
        }, toolCallId: 'noop'),
      );
      expect(noop.files.single.isProduced, isFalse);
      final missing = metaOf(
        await tools.handle(context, 'read_file', {
          'path': '/workspace/missing',
        }, toolCallId: 'missing'),
      );
      expect(missing.files, isEmpty);
    },
  );

  test(
    'directory, session and external results carry usable identities',
    () async {
      final external = Directory(p.join(tmp.path, 'external'))..createSync();
      final context = ctx(
        externalMounts: [
          Mount(
            host: external.path,
            guest: '/mounts/Data',
            externalId: 'mount-1',
          ),
        ],
      );
      final tools = service();
      for (final path in ['/mounts/Data/a.txt', '/chat/note.txt']) {
        final result = metaOf(
          await tools.handle(context, 'write_file', {
            'path': path,
            'content': 'ok',
          }, toolCallId: path),
        );
        expect(result.files.single.isProduced, isTrue);
        expect(
          result.files.single.link,
          path.startsWith('/mounts')
              ? 'kelivo://mounts/mount-1/a.txt'
              : 'kelivo://session/note.txt',
        );
      }
      final listing = metaOf(
        await tools.handle(context, 'list_dir', {
          'path': '/mounts/Data',
        }, toolCallId: 'list'),
      );
      expect(listing.files.first.isDirectory, isTrue);
      expect(listing.files.first.link, 'kelivo://mounts/mount-1');
      expect(listing.files.last.link, 'kelivo://mounts/mount-1/a.txt');
      final glob = metaOf(
        await tools.handle(context, 'glob', {
          'path': '/mounts/Data',
          'pattern': '*.txt',
        }, toolCallId: 'glob'),
      );
      expect(glob.files.single.link, listing.files.last.link);
    },
  );

  test('newline-only edits remain produced files', () async {
    final tools = service();
    final context = ctx();
    for (final pair in [('hello', 'hello\n'), ('hello\r\n', 'hello\n')]) {
      final file = File(p.join(workspaceDir.path, 'newlines.txt'));
      await file.writeAsString(pair.$1);
      final result = metaOf(
        await tools.handle(context, 'edit_file', {
          'path': '/workspace/newlines.txt',
          'old_string': pair.$1,
          'new_string': pair.$2,
        }, toolCallId: 'newline'),
      );
      expect(result.status, 'ok');
      expect(result.added, 0);
      expect(result.removed, 0);
      expect(await file.readAsString(), pair.$2);
      expect(result.files.single.isProduced, isTrue);
    }
  });

  for (final filename in ['SKILL.md', 'skill.md', 'Skill.MD', 'notes.md']) {
    test('skill reads recognize $filename', () async {
      final skillFile = File(p.join(skillsDir.path, 'skill-id', filename));
      await skillFile.parent.create();
      await skillFile.writeAsString('Skill instructions');
      final readIds = <String>[];
      final tools = WorkspaceToolsService(
        onSkillRead: (id) async {
          readIds.add(id);
        },
      );
      for (var i = 0; i < 2; i++) {
        final result = metaOf(
          await tools.handle(ctx(), 'read_file', {
            'path': '/skills/skill-id/$filename',
          }, toolCallId: 'read-skill-$i'),
        );
        expect(result.status, 'ok');
      }
      expect(
        readIds,
        filename == 'notes.md' ? isEmpty : ['skill-id', 'skill-id'],
      );
    });
  }
  test('failed and non-skill reads are not counted', () async {
    final workspaceFile = File(p.join(workspaceDir.path, 'SKILL.md'));
    await workspaceFile.writeAsString('Workspace documentation');
    final readIds = <String>[];
    final tools = WorkspaceToolsService(
      onSkillRead: (id) async => readIds.add(id),
    );
    final context = ctx();
    final outside = metaOf(
      await tools.handle(context, 'read_file', {
        'path': '/workspace/SKILL.md',
      }, toolCallId: 'outside-skill'),
    );
    expect(outside.status, 'ok');
    final missing = metaOf(
      await tools.handle(context, 'read_file', {
        'path': '/skills/missing/skill.md',
      }, toolCallId: 'missing-skill'),
    );
    expect(missing.status, 'error');
    expect(readIds, isEmpty);
  });

  test('runtime failures do not attribute files to the command', () async {
    for (final throwError in [true, false]) {
      final result = metaOf(
        await service(runtime: _InterruptedWriter(throwError)).handle(
          ctx(),
          'shell',
          {'command': 'write'},
          toolCallId: 'partial-$throwError',
        ),
      );
      expect(result.status, 'error');
      expect(result.files, isEmpty);
      File(p.join(workspaceDir.path, 'partial.txt')).deleteSync();
    }
  });

  group('metadata', () {
    test('fromJson(toJson) round trip', () {
      final original = WorkspaceToolMetadata(
        tool: 'shell',
        status: 'ok',
        code: 'x',
        path: '/workspace/a.txt',
        command: 'echo hi',
        exitCode: 0,
        durationMs: 12,
        timedOut: false,
        cancelled: false,
        interrupted: false,
        stdoutPreview: 'out',
        stderrPreview: 'err',
        files: const [
          WorkspaceToolFile(
            path: '/workspace/a.txt',
            link: 'kelivo://workspace/a.txt',
            role: WorkspaceFileRole.modified,
          ),
          WorkspaceToolFile(
            path: '/chat/outputs/t.txt',
            link: 'kelivo://chat/outputs/t.txt',
            role: WorkspaceFileRole.log,
          ),
        ],
        filesTruncated: true,
        diff: '@@',
        added: 1,
        removed: 2,
        diffTruncated: false,
        strategy: 'exact',
        created: true,
        bytes: 4,
        count: 3,
        truncated: false,
      );
      final round = WorkspaceToolMetadata.fromJson(original.toJson());
      expect(round.toJson(), original.toJson());
    });

    test('preview fields are capped at 4 KB and keep the tail', () {
      final long = 'H' * 100 + 'T' * 5000;
      final meta = WorkspaceToolMetadata(
        tool: 'shell',
        status: 'ok',
        stdoutPreview: long,
        stderrPreview: long,
      );
      final json = meta.toJson();
      final workspace = json['workspace'] as Map<String, dynamic>;
      final stdout = workspace['stdoutPreview'] as String;
      final stderr = workspace['stderrPreview'] as String;
      expect(stdout.length, lessThanOrEqualTo(4096));
      expect(stderr.length, lessThanOrEqualTo(4096));
      expect(stdout.endsWith('T' * 20), isTrue);
      final round = WorkspaceToolMetadata.fromJson(json);
      expect(round.stdoutPreview!.length, lessThanOrEqualTo(4096));
    });
  });

  group('mark tools used on first success', () {
    test('writes toolsUsed: true through the extras updater', () async {
      File(p.join(workspaceDir.path, 'a.txt')).writeAsStringSync('hi');
      extrasById['conv-1'] = WorkspaceBinding(
        workspaceId: 'ws1',
        toolsUsed: false,
      ).applyTo(<String, dynamic>{});
      await service().handle(
        ctx(toolsUsed: false, fullAccess: true),
        'read_file',
        {'path': '/workspace/a.txt'},
        toolCallId: 'lock-1',
        conversationId: 'conv-1',
      );
      final binding = WorkspaceBinding.fromExtras(extrasById['conv-1']!);
      expect(binding.toolsUsed, isTrue);
      expect(touched, ['ws1']);
    });

    test('does not mark tools used on rejection', () async {
      final result = await service().handle(
        ctx(fullAccess: false, toolsUsed: false),
        'write_file',
        {'path': p.join(tmp.path, 'outside.txt'), 'content': 'no'},
        toolCallId: 'lock-deny',
        conversationId: 'conv-1',
      );
      expect(metaOf(result).status, 'error');
      expect(jsonOf(result)['error'], 'path_error');
      expect(extrasById, isEmpty);
      expect(touched, isEmpty);
    });
  });
}
