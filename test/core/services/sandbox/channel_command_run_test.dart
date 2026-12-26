import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Kelivo/core/services/sandbox/channel_command_run.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'sandbox_channel_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SandboxChannelHarness harness;
  setUp(() {
    harness = SandboxChannelHarness()..install();
  });
  tearDown(() => harness.dispose());
  const args = ExecArgs(
    runId: 'cancel-me',
    command: 'true',
    cwd: '/',
    rootfsDir: '/env/rootfs',
    tmpDir: '/env/tmp',
  );

  for (final confirmed in [true, false, 1, 0, null]) {
    test('forwards native termination confirmation $confirmed', () async {
      harness.handler = (call) {
        if (call.method == 'exec') {
          harness.emit({
            'type': 'exit',
            'runId': args.runId,
            'exitCode': -1,
            'terminationConfirmed': confirmed,
          });
        }
        return null;
      };
      final events = await runChannelCommand(
        channel: harness.channel,
        request: CommandRequest(
          runId: args.runId,
          command: args.command,
          cwd: args.cwd,
        ),
        args: args,
      ).toList();
      expect(
        events.whereType<CommandExited>().single.terminationConfirmed,
        confirmed == true || confirmed == 1,
      );
    });
  }

  test(
    'cancellation before listen prevents exec and releases the event channel',
    () async {
      var cancelled = false;
      final result = runChannelCommand(
        channel: harness.channel,
        request: CommandRequest(
          runId: args.runId,
          command: args.command,
          cwd: args.cwd,
          isCancelled: () => cancelled,
        ),
        args: args,
      );
      cancelled = true;
      await expectLater(
        result,
        emitsInOrder([emitsError(isA<StateError>()), emitsDone]),
      );
      expect(harness.methods, isNot(contains('exec')));
      expect(harness.sink, isNull);
    },
  );

  test('normal exit before exec acknowledgement never sends a stop', () async {
    final registered = Completer<void>();
    harness.handler = (call) {
      if (call.method == 'exec') {
        harness.emit({'type': 'exit', 'runId': args.runId, 'exitCode': 0});
        return registered.future;
      }
      return null;
    };
    final result = runChannelCommand(
      channel: harness.channel,
      request: CommandRequest(
        runId: args.runId,
        command: args.command,
        cwd: args.cwd,
      ),
      args: args,
    ).toList();
    await pumpEventQueue();
    registered.complete();
    final events = await result.timeout(const Duration(seconds: 3));
    expect((events.single as CommandExited).exitCode, 0);
    expect(harness.methods, ['exec']);
    expect(harness.sink, isNull);
  });

  for (final cancelOnError in [false, true]) {
    for (final stopFails in [false, true]) {
      test(
        'event error before exec acknowledgement preserves the error and stops the registered run (cancelOnError: $cancelOnError, stop fails: $stopFails)',
        () async {
          final entered = Completer<void>();
          final registered = Completer<void>();
          final stoppedAfterAck = <Object?>[];
          harness.handler = (call) {
            if (call.method == 'exec') {
              entered.complete();
              return registered.future;
            }
            if (call.method == 'cancel') {
              if (registered.isCompleted) {
                stoppedAfterAck.add((call.arguments as Map)['runId']);
              }
              if (stopFails) throw PlatformException(code: 'cleanup_failed');
              return registered.isCompleted;
            }
            return null;
          };
          final errors = <Object>[];
          var done = false;
          final sub =
              runChannelCommand(
                channel: harness.channel,
                request: CommandRequest(
                  runId: args.runId,
                  command: args.command,
                  cwd: args.cwd,
                ),
                args: args,
              ).listen(
                (event) => fail('unexpected command event: $event'),
                onError: errors.add,
                onDone: () => done = true,
                cancelOnError: cancelOnError,
              );
          addTearDown(sub.cancel);
          try {
            await entered.future.timeout(const Duration(seconds: 3));
            harness.sink!.error(
              code: 'event_failed',
              message: 'original event',
            );
            await pumpEventQueue();
          } finally {
            registered.complete();
          }
          await pumpEventQueue();
          expect(
            errors.single,
            isA<PlatformException>()
                .having((e) => e.code, 'code', 'event_failed')
                .having((e) => e.message, 'message', 'original event'),
          );
          expect(done, !cancelOnError);
          expect(stoppedAfterAck, [args.runId]);
          expect(harness.sink, isNull);
        },
      );
    }
  }

  test(
    'stop errors after delayed acknowledgement reach the cancelling owner',
    () async {
      final registered = Completer<void>();
      harness.handler = (call) {
        if (call.method == 'exec') return registered.future;
        if (call.method == 'cancel' && registered.isCompleted) {
          throw PlatformException(code: 'late_cancel_failed');
        }
        return false;
      };
      final sub = runChannelCommand(
        channel: harness.channel,
        request: CommandRequest(
          runId: args.runId,
          command: args.command,
          cwd: args.cwd,
        ),
        args: args,
      ).listen((_) {});
      final cancellation = sub.cancel();
      await pumpEventQueue();
      registered.complete();
      await expectLater(
        cancellation.timeout(const Duration(seconds: 3)),
        throwsA(
          isA<WorkspaceChannelException>().having(
            (e) => e.code,
            'code',
            'late_cancel_failed',
          ),
        ),
      );
      expect(harness.methods, ['exec', 'cancel', 'cancel']);
      expect(harness.sink, isNull);
    },
  );

  test('failed native cancel releases the event channel', () async {
    final started = Completer<void>();
    harness.handler = (call) {
      if (call.method == 'exec') {
        harness.emit({'type': 'started', 'runId': args.runId, 'pid': 1});
      }
      if (call.method == 'cancel') {
        throw PlatformException(code: 'cancel_failed');
      }
      return null;
    };
    final sub =
        runChannelCommand(
          channel: harness.channel,
          request: CommandRequest(
            runId: args.runId,
            command: args.command,
            cwd: args.cwd,
          ),
          args: args,
        ).listen((event) {
          if (event is CommandStarted) started.complete();
        });
    await started.future.timeout(const Duration(seconds: 3));
    await pumpEventQueue();
    expect(harness.sink, isNotNull);
    await expectLater(
      sub.cancel(),
      throwsA(
        isA<WorkspaceChannelException>().having(
          (e) => e.code,
          'code',
          'cancel_failed',
        ),
      ),
    );
    expect(harness.methods.where((m) => m == 'cancel'), hasLength(1));
    await pumpEventQueue();
    expect(harness.sink, isNull);
  });

  test('cancel is repeated after delayed native registration', () async {
    final entered = Completer<void>();
    final registered = Completer<void>();
    var cancelled = false;
    harness.handler = (call) {
      if (call.method == 'exec') {
        entered.complete();
        return registered.future;
      }
      if (call.method == 'cancel') {
        harness.emit({
          'type': 'exit',
          'runId': args.runId,
          'exitCode': -1,
          'cancelled': true,
        });
        return true;
      }
      return null;
    };
    final result = runChannelCommand(
      channel: harness.channel,
      request: CommandRequest(
        runId: args.runId,
        command: args.command,
        cwd: '/',
        isCancelled: () => cancelled,
      ),
      args: args,
    ).toList();
    await entered.future;
    cancelled = true;
    registered.complete();
    final events = await result.timeout(const Duration(seconds: 3));
    expect(harness.methods, contains('cancel'));
    expect(events.whereType<CommandExited>().single.cancelled, isTrue);
  });

  test(
    'cancelling during native registration retries after acknowledgement',
    () async {
      final setup = Completer<void>();
      harness.handler = (call) {
        if (call.method == 'exec') return setup.future;
        return true;
      };
      final subscription = runChannelCommand(
        channel: harness.channel,
        request: const CommandRequest(
          runId: 'cancel-me',
          command: 'true',
          cwd: '/',
        ),
        args: args,
      ).listen((_) {});
      final cancellation = subscription.cancel();
      setup.complete();
      await cancellation.timeout(const Duration(seconds: 3));
      expect(harness.methods, ['exec', 'cancel', 'cancel']);
      expect(harness.sink, isNull);
    },
  );
}
