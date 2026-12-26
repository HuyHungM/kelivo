import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/mcp/workspace_stdio_command.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import '../../../support/business_test_harness.dart';
import '../../../support/fake_workspace_runtime.dart';
import '../sandbox/sandbox_channel_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final retryFails in [false, true]) {
    test(
      'probe retries a failed automatic stop after delayed registration (retry fails: $retryFails)',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'kelivo_stdio_probe_',
        );
        addTearDown(() => root.delete(recursive: true));
        final env = EnvironmentProvider(
          preferences: createBusinessTestPreferences(),
        );
        addTearDown(env.dispose);
        await env.loaded;
        await env.setState(
          const EnvironmentState(phase: EnvironmentPhase.ready, arch: 'arm64'),
        );
        final harness = SandboxChannelHarness()..install();
        addTearDown(harness.dispose);
        final entered = Completer<void>();
        final registered = Completer<void>();
        final stops = <Object?>[];
        harness.handler = (call) {
          if (call.method == 'probe') return harness.probeResult;
          if (call.method == 'exec') {
            entered.complete();
            return registered.future;
          }
          if (call.method == 'cancel') {
            stops.add((call.arguments as Map)['runId']);
            if (stops.length == 1) throw PlatformException(code: 'stop_failed');
            if (retryFails) throw PlatformException(code: 'retry_failed');
            return true;
          }
          return null;
        };

        var cancelled = false;
        Object? failure;
        StackTrace? stack;
        final probe =
            requireWorkspaceStdioCommand(
              runtime: AndroidProotRuntime(
                channel: harness.channel,
                env: env,
                rootfsDir: root,
                tmpDir: root,
              ),
              command: 'node',
              cwd: '/root',
              environment: const {},
              timeout: const Duration(seconds: 30),
              isCancelled: () => cancelled,
            ).catchError((Object error, StackTrace trace) {
              failure = error;
              stack = trace;
            });
        await entered.future.timeout(const Duration(seconds: 3));
        final id = harness.argsOf('exec')!['runId'];
        try {
          expect(stops, isEmpty);
          expect(harness.sink, isNotNull);
          cancelled = true;
          registered.complete();
          await pumpEventQueue();
          expect(stops, [id, id]);
          expect(harness.sink, isNull);
          expect(
            failure,
            isA<WorkspaceChannelException>().having(
              (e) => e.code,
              'code',
              'stop_failed',
            ),
          );
          expect(
            stack.toString(),
            allOf(
              contains('workspace_channel.dart'),
              contains('channel_command_run.dart'),
            ),
          );
        } finally {
          if (!registered.isCompleted) registered.complete();
          // Release a stuck probe only if a regression left it listening.
          if (harness.sink != null) {
            harness.emit({'type': 'exit', 'runId': id, 'exitCode': -1});
          }
          await probe.timeout(const Duration(seconds: 3));
        }
      },
    );
  }

  for (final command in ['npx', 'uvx']) {
    test(
      'missing $command reports installation guidance before opening stdin',
      () async {
        final runtime = FakeWorkspaceRuntime()
          ..enqueueNext([
            const CommandExited(
              exitCode: 1,
              timedOut: false,
              cancelled: false,
              interrupted: false,
              duration: Duration.zero,
            ),
          ]);
        await expectLater(
          requireWorkspaceStdioCommand(
            runtime: runtime,
            command: command,
            cwd: '/root',
            environment: const {},
            timeout: const Duration(seconds: 1),
            isCancelled: () => false,
          ),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              allOf(contains(command), contains('Install')),
            ),
          ),
        );
        expect(runtime.requests.single.keepStdinOpen, isFalse);
      },
    );
  }
  test('probe uses the same guest cwd and overridden environment', () async {
    final runtime = FakeWorkspaceRuntime();
    await requireWorkspaceStdioCommand(
      runtime: runtime,
      command: '/my tools/node',
      cwd: '/root',
      environment: const {'PATH': '/custom/bin'},
      timeout: const Duration(seconds: 1),
      isCancelled: () => false,
    );
    expect(runtime.requests.single.env, {'PATH': '/custom/bin'});
    expect(
      runtime.requests.single.command,
      "command -v '/my tools/node' >/dev/null 2>&1",
    );
  });
}
