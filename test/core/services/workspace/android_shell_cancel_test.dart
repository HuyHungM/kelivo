import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/models/tool_permission_mode.dart';
import 'package:Kelivo/core/models/workspace.dart';
import 'package:Kelivo/core/models/workspace_binding.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/api/tool_call_cancellation.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/workspace/tool_run_registry.dart';
import 'package:Kelivo/core/services/workspace/workspace_paths.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'package:Kelivo/core/services/workspace/workspace_tools_service.dart';
import 'package:Kelivo/utils/mcp_structured_image.dart';

import '../../../support/business_test_harness.dart';
import '../sandbox/sandbox_channel_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'failed stops during delayed Android startup wait for the real exit',
    () async {
      final harness = SandboxChannelHarness()..install();
      final env = EnvironmentProvider(
        preferences: createBusinessTestPreferences(),
      );
      await env.loaded;
      await env.setState(
        const EnvironmentState(phase: EnvironmentPhase.ready, arch: 'arm64'),
      );
      final temp = await Directory.systemTemp.createTemp(
        'kelivo-android-shell-cancel-',
      );
      final runtime = AndroidProotRuntime(
        channel: harness.channel,
        env: env,
        rootfsDir: Directory('${temp.path}/rootfs')..createSync(),
        tmpDir: Directory('${temp.path}/tmp')..createSync(),
      );
      final runtimeProvider = WorkspaceRuntimeProvider()..register(runtime);
      final service = WorkspaceToolsService(runtimeProvider: runtimeProvider);
      addTearDown(() async {
        runtimeProvider.dispose();
        service.registry.dispose();
        env.dispose();
        harness.dispose();
        if (await temp.exists()) await temp.delete(recursive: true);
      });

      final execEntered = Completer<void>();
      final execAcknowledged = Completer<void>();
      var stopCalls = 0;
      harness.handler = (call) {
        switch (call.method) {
          case 'probe':
            return harness.probeResult;
          case 'exec':
            execEntered.complete();
            return execAcknowledged.future;
          case 'cancel':
            stopCalls += 1;
            throw PlatformException(
              code: 'synthetic_stop_error',
              message: 'raw native stop detail',
            );
          default:
            return null;
        }
      };

      final paths = WorkspacePaths.sandboxed(
        workspaceHostRoot: '${temp.path}/workspace',
        sessionHostDir: '${temp.path}/session',
        skillsHostDir: '${temp.path}/skills',
      );
      Directory(paths.workspaceHostRoot).createSync();
      Directory(paths.sessionHostDir).createSync();
      Directory(paths.skillsHostDir).createSync();
      final now = DateTime.utc(2026);
      final context = WorkspaceToolContext(
        workspace: Workspace(
          id: 'review',
          name: 'Review',
          kind: WorkspaceKind.managed,
          createdAt: now,
          updatedAt: now,
        ),
        binding: const WorkspaceBinding(workspaceId: 'review'),
        permissionMode: ToolPermissionMode.fullAccess,
        paths: paths,
        sessionDir: Directory(paths.sessionHostDir),
        outputsDir: Directory('${paths.sessionHostDir}/outputs'),
        conversationId: 'review-conversation',
        runtimeStatus: const RuntimeStatus(ready: true, engine: 'proot'),
        runtimeRegistered: true,
      );
      final cancelled = Completer<void>();
      Object? result;
      var returned = false;
      final pending =
          ToolCallCancellation(
            isCancelled: () => cancelled.isCompleted,
            cancelled: cancelled.future,
          ).run(
            () => service.handle(context, 'shell', const {
              'command': 'printf eventually-finished',
            }, toolCallId: 'review-tool'),
          );
      unawaited(
        pending.then((value) {
          result = value;
          returned = true;
        }),
      );

      try {
        await execEntered.future.timeout(const Duration(seconds: 3));
        cancelled.complete();
        await _until(() => stopCalls == 1);
        execAcknowledged.complete();
        await _until(() => stopCalls == 2);
        await pumpEventQueue();

        final original = service.registry.of(
          'review-tool',
          conversationId: 'review-conversation',
        )!;
        expect(returned, isFalse, reason: 'the model call must remain pending');
        expect(original.status, ToolRunStatus.running);
        expect(result, isNull);
        expect(harness.sink, isNotNull);

        final replacement = service.registry.start(
          'review-tool',
          'shell',
          command: 'replacement',
          conversationId: 'review-conversation',
        );
        harness.emit({
          'type': 'stdout',
          'runId': original.runtimeRunId,
          'data': utf8.encode('eventually-finished'),
        });
        harness.emit({
          'type': 'exit',
          'runId': original.runtimeRunId,
          'exitCode': 137,
          'cancelled': true,
          'durationMs': 25,
        });
        await pending.timeout(const Duration(seconds: 3));
        await pumpEventQueue();

        expect(original.status, ToolRunStatus.cancelled);
        expect(original.exitCode, 137);
        expect(original.stdoutSoFar, 'eventually-finished');
        expect(replacement.status, ToolRunStatus.running);
        expect(replacement.exitCode, isNull);
        expect(
          identical(
            service.registry.of(
              'review-tool',
              conversationId: 'review-conversation',
            ),
            replacement,
          ),
          isTrue,
        );
        expect(harness.sink, isNull);
        final client = ClientToolResult.fromHandler(result);
        expect(client.content, isNot(contains('synthetic_stop_error')));
        expect(client.content, isNot(contains('raw native stop detail')));
        expect(jsonDecode(client.content)['cancelled'], isTrue);
        expect(jsonDecode(client.content)['exit_code'], 137);
      } finally {
        if (!returned) {
          final running = service.registry.of(
            'review-tool',
            conversationId: 'review-conversation',
          );
          if (running != null) {
            harness.emit({
              'type': 'exit',
              'runId': running.runtimeRunId,
              'exitCode': -1,
              'cancelled': true,
            });
          }
          await pending.timeout(const Duration(seconds: 3));
        }
      }
    },
  );
}

Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await pumpEventQueue();
  }
  expect(condition(), isTrue);
}
