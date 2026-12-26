import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/sandbox/environment_installer.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';

import '../../../support/business_test_harness.dart';
import 'sandbox_channel_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SandboxChannelHarness workspace;
  late EnvironmentProvider env;
  late Directory rootfsDir;
  late Directory tmpDir;
  late AndroidProotRuntime runtime;

  setUp(() async {
    workspace = SandboxChannelHarness();
    workspace.install();
    env = EnvironmentProvider(preferences: createBusinessTestPreferences());
    await env.loaded;
    await env.setState(
      const EnvironmentState(phase: EnvironmentPhase.ready, arch: 'arm64'),
    );
    rootfsDir = await Directory.systemTemp.createTemp('kelivo_proot_rootfs_');
    tmpDir = await Directory.systemTemp.createTemp('kelivo_proot_tmp_');
    runtime = AndroidProotRuntime(
      channel: workspace.channel,
      env: env,
      rootfsDir: rootfsDir,
      tmpDir: tmpDir,
    );
  });

  tearDown(() async {
    env.dispose();
    workspace.dispose();
    if (await rootfsDir.exists()) await rootfsDir.delete(recursive: true);
    if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
  });

  group('status', () {
    setUp(() async => env.setState(const EnvironmentState()));

    test('not ready when environment phase is not ready', () async {
      final status = await runtime.status();
      expect(status.ready, isFalse);
      expect(status.reason, 'environment_not_installed');
      expect(status.engine, 'proot');
    });

    test('not ready when rootfs is missing', () async {
      await env.setState(const EnvironmentState(phase: EnvironmentPhase.ready));
      final missing = Directory('${rootfsDir.path}-absent');
      runtime = AndroidProotRuntime(
        channel: workspace.channel,
        env: env,
        rootfsDir: missing,
        tmpDir: tmpDir,
      );
      final status = await runtime.status();
      expect(status.ready, isFalse);
      expect(status.reason, 'environment_not_installed');
    });

    test('not ready when probe is unsupported', () async {
      await env.setState(const EnvironmentState(phase: EnvironmentPhase.ready));
      workspace.probeResult = <String, Object?>{
        'supported': false,
        'abi': 'arm64-v8a',
        'reason': 'loader missing: /lib/loader.so',
      };
      final status = await runtime.status();
      expect(status.ready, isFalse);
      expect(status.reason, 'proot_missing: loader missing: /lib/loader.so');
      expect(status.engine, 'proot');
    });

    test('adopts on-disk version file when prefs say not installed', () async {
      File(
        '${rootfsDir.path}/.kelivo-version',
      ).writeAsStringSync('ubuntu 24.04.3 arm64\n');
      workspace.probeResult = <String, Object?>{
        'supported': true,
        'abi': 'arm64-v8a',
      };
      final status = await runtime.status();
      expect(status.ready, isTrue);
      expect(env.state.phase, EnvironmentPhase.ready);
      expect(env.state.version, '24.04.3');
      expect(env.state.arch, 'arm64');
    });

    test('ready when phase, rootfs, and probe all pass', () async {
      await env.setState(const EnvironmentState(phase: EnvironmentPhase.ready));
      workspace.probeResult = <String, Object?>{
        'supported': true,
        'abi': 'arm64-v8a',
      };
      final status = await runtime.status();
      expect(status.ready, isTrue);
      expect(status.reason, isNull);
      expect(status.engine, 'proot');
    });
  });

  for (final (abi, installedArch) in [
    ('armeabi-v7a', 'arm64'),
    ('arm64-v8a', 'armhf'),
  ]) {
    for (final phase in [
      EnvironmentPhase.ready,
      EnvironmentPhase.notInstalled,
      EnvironmentPhase.error,
    ]) {
      test('rejects $installedArch rootfs on $abi from $phase', () async {
        workspace.probeResult['abi'] = abi;
        await env.setState(EnvironmentState(phase: phase));
        final marker = await File(
          '${rootfsDir.path}/$kKelivoVersionFile',
        ).writeAsString('ubuntu 24.04.3 $installedArch noble\n');
        final userFile = await File(
          '${rootfsDir.path}/keep.txt',
        ).writeAsString('user data');

        for (var i = 0; i < 2; i++) {
          final status = await runtime.status();
          expect(status.ready, isFalse);
          expect(status.reason, EnvironmentError.architectureMismatch);
          expect(env.state.phase, EnvironmentPhase.error);
        }
        await expectLater(
          runtime.run(
            const CommandRequest(runId: 'blocked', command: 'true', cwd: '/'),
          ),
          emitsError(isA<StateError>()),
        );
        await expectLater(
          runtime.openPty(
            mounts: const [],
            cwd: '/',
            env: const {},
            cols: 80,
            rows: 24,
          ),
          throwsStateError,
        );
        expect(workspace.methods, isNot(contains('exec')));
        expect(workspace.methods, isNot(contains('ptyOpen')));
        expect(await userFile.readAsString(), 'user data');
        expect(
          await marker.readAsString(),
          'ubuntu 24.04.3 $installedArch noble\n',
        );
      });
    }
  }

  test('adopts matching ARMv7 install after an architecture error', () async {
    workspace.probeResult['abi'] = 'armeabi-v7a';
    await env.setState(
      const EnvironmentState(
        phase: EnvironmentPhase.error,
        arch: 'arm64',
        errorMessage: EnvironmentError.architectureMismatch,
      ),
    );
    await File(
      '${rootfsDir.path}/$kKelivoVersionFile',
    ).writeAsString('ubuntu 24.04.3 armhf noble\n');
    expect((await runtime.status()).ready, isTrue);
    expect(env.state.arch, 'armhf');
    expect(env.state.errorMessage, isNull);
  });

  test('run maps stdout/stderr/exit and ignores other runIds', () async {
    await env.setProotOptions(shell: '/bin/sh', arguments: '-k\n5.10.0');
    workspace.handler = (call) {
      if (call.method == 'probe') return workspace.probeResult;
      if (call.method == 'exec') {
        workspace.emit(<String, Object?>{
          'type': 'stdout',
          'runId': 'other',
          'data': Uint8List.fromList(<int>[9]),
        });
        workspace.emit(<String, Object?>{
          'type': 'stdout',
          'runId': 'run-a',
          'data': Uint8List.fromList(<int>[65]),
        });
        workspace.emit(<String, Object?>{
          'type': 'stderr',
          'runId': 'run-a',
          'data': Uint8List.fromList(<int>[66]),
        });
        workspace.emit(<String, Object?>{
          'type': 'exit',
          'runId': 'run-a',
          'exitCode': 0,
          'timedOut': false,
          'durationMs': 15,
        });
        return <String, Object?>{'started': true};
      }
      return null;
    };

    final events = await runtime
        .run(
          CommandRequest(
            runId: 'run-a',
            command: 'uname',
            cwd: '/',
            timeout: const Duration(seconds: 12),
            env: const {'FOO': 'bar'},
            mounts: const [Mount(host: '/host', guest: '/mnt/host')],
          ),
        )
        .toList();

    expect(events, hasLength(3));
    expect((events[0] as CommandOutput).kind, OutputStreamKind.stdout);
    expect((events[0] as CommandOutput).bytes, Uint8List.fromList(<int>[65]));
    expect((events[1] as CommandOutput).kind, OutputStreamKind.stderr);
    expect((events[2] as CommandExited).exitCode, 0);
    expect((events[2] as CommandExited).timedOut, isFalse);
    expect((events[2] as CommandExited).cancelled, isFalse);
    expect((events[2] as CommandExited).interrupted, isFalse);
    expect(
      (events[2] as CommandExited).duration,
      const Duration(milliseconds: 15),
    );

    final args = workspace.argsOf('exec')!;
    expect(args['runId'], 'run-a');
    expect(args['command'], 'uname');
    expect(args['cwd'], '/');
    expect(args['rootfsDir'], rootfsDir.path);
    expect(args['tmpDir'], tmpDir.path);
    expect(args['timeoutMs'], 12000);
    expect(args['env'], {'FOO': 'bar'});
    expect(args['shell'], '/bin/sh');
    expect(args['prootArguments'], ['-k', '5.10.0']);
    expect(args['binds'], [
      {'host': '/host', 'guest': '/mnt/host'},
    ]);
  });

  test('run maps cancelled, timedOut, and closes once', () async {
    var exitEmits = 0;
    workspace.handler = (call) {
      if (call.method == 'probe') return workspace.probeResult;
      if (call.method == 'exec') {
        workspace.emit(<String, Object?>{
          'type': 'exit',
          'runId': 'run-b',
          'exitCode': -1,
          'timedOut': true,
          'cancelled': true,
          'durationMs': 8,
        });
        exitEmits++;
        workspace.emit(<String, Object?>{
          'type': 'exit',
          'runId': 'run-b',
          'exitCode': 0,
          'timedOut': false,
          'durationMs': 99,
        });
        exitEmits++;
        return <String, Object?>{'started': true};
      }
      return null;
    };

    final events = await runtime
        .run(const CommandRequest(runId: 'run-b', command: 'sleep 1', cwd: '/'))
        .toList();

    expect(events, hasLength(1));
    final exit = events.single as CommandExited;
    expect(exit.timedOut, isTrue);
    expect(exit.cancelled, isTrue);
    expect(exit.interrupted, isFalse);
    expect(exitEmits, 2);
  });

  test(
    'stdio forwards raw input and keeps a persistent command alive',
    () async {
      workspace.handler = (call) {
        if (call.method == 'probe') return workspace.probeResult;
        if (call.method == 'exec') {
          workspace.emit({'type': 'started', 'runId': 'mcp'});
        }
        if (call.method == 'cancel') {
          workspace.emit({'type': 'exit', 'runId': 'mcp', 'exitCode': -1});
          return true;
        }
        return null;
      };
      final started = Completer<void>();
      final subscription = runtime
          .run(
            const CommandRequest(
              runId: 'mcp',
              command: 'exec server',
              cwd: '/root',
              keepStdinOpen: true,
              timeout: Duration.zero,
            ),
          )
          .listen((event) {
            if (event is CommandStarted) started.complete();
          });
      try {
        await started.future.timeout(const Duration(seconds: 3));
        await runtime.writeStdin('mcp', Uint8List.fromList([123, 125, 10]));
        expect(workspace.argsOf('exec')!['keepStdinOpen'], isTrue);
        expect(workspace.argsOf('exec')!['timeoutMs'], 0);
        expect(workspace.argsOf('stdinWrite'), {
          'runId': 'mcp',
          'data': [123, 125, 10],
        });
      } finally {
        await subscription.cancel();
      }
      expect(
        workspace.methods,
        containsAllInOrder(['exec', 'stdinWrite', 'cancel']),
      );
    },
  );

  test(
    'cancelling a subscription during the readiness probe prevents exec',
    () async {
      final probing = Completer<void>();
      final ready = Completer<Map<String, Object?>>();
      workspace.handler = (call) {
        if (call.method == 'probe') {
          probing.complete();
          return ready.future;
        }
        return null;
      };
      final sub = runtime
          .run(
            const CommandRequest(runId: 'pending', command: 'true', cwd: '/'),
          )
          .listen((_) {});
      await probing.future.timeout(const Duration(seconds: 3));
      final cancelled = sub.cancel();
      ready.complete(workspace.probeResult);
      await cancelled.timeout(const Duration(seconds: 3));
      expect(workspace.methods, isNot(contains('exec')));
      expect(workspace.sink, isNull);
    },
  );

  test('cancel forwards to the channel', () async {
    await runtime.cancel('run-z');
    expect(workspace.methods, contains('cancel'));
    expect(workspace.argsOf('cancel')!['runId'], 'run-z');
  });

  test('run errors when exec throws', () async {
    workspace.handler = (call) {
      if (call.method == 'probe') return workspace.probeResult;
      if (call.method == 'exec') {
        throw PlatformException(code: 'workspace', message: 'boom');
      }
      return null;
    };
    await expectLater(
      runtime.run(const CommandRequest(runId: 'x', command: 'true', cwd: '/')),
      emitsInOrder(<Object>[
        emitsError(
          isA<WorkspaceChannelException>().having(
            (e) => e.message,
            'message',
            'boom',
          ),
        ),
        emitsDone,
      ]),
    );
  });

  test('new PTY sessions have unique ids across runtime restarts', () async {
    final restarted = AndroidProotRuntime(
      channel: workspace.channel,
      env: env,
      rootfsDir: rootfsDir,
      tmpDir: tmpDir,
    );
    final ids = <String>{};
    for (final instance in [runtime, runtime, restarted]) {
      final session = await instance.openPty(
        mounts: const [],
        cwd: '/',
        env: const {},
        cols: 80,
        rows: 24,
      );
      final id = (workspace.calls.last.arguments as Map)['sessionId'] as String;
      ids.add(id);
      await session.close();
      workspace.emit({'type': 'ptyExit', 'sessionId': id, 'exitCode': 0});
      expect(await session.exitCode, 0);
    }
    expect(ids, hasLength(3));
  });

  test('failed native PTY open releases the event channel', () async {
    workspace.handler = (call) {
      if (call.method == 'probe') return workspace.probeResult;
      if (call.method == 'ptyOpen') {
        expect(workspace.sink, isNotNull);
        throw PlatformException(code: 'open_failed');
      }
      return null;
    };
    await expectLater(
      runtime.openPty(
        mounts: const [],
        cwd: '/',
        env: const {},
        cols: 80,
        rows: 24,
      ),
      throwsA(
        isA<WorkspaceChannelException>().having(
          (e) => e.code,
          'code',
          'open_failed',
        ),
      ),
    );
    await pumpEventQueue();
    expect(workspace.sink, isNull);
  });

  test('openPty writes, resizes, closes, and maps exit', () async {
    await env.setProotOptions(shell: '/bin/sh', arguments: '-k\n5.10.0');
    expect(runtime.supportsPty, isTrue);

    final session = await runtime.openPty(
      mounts: const [Mount(host: '/data', guest: '/mnt/data')],
      cwd: '/root',
      env: const {'TERM': 'xterm'},
      cols: 80,
      rows: 24,
    );

    final open = workspace.argsOf('ptyOpen')!;
    expect(open['sessionId'], isNotEmpty);
    expect(open['rootfsDir'], rootfsDir.path);
    expect(open['tmpDir'], tmpDir.path);
    expect(open['cwd'], '/root');
    expect(open['env'], {'TERM': 'xterm'});
    expect(open['shell'], '/bin/sh');
    expect(open['prootArguments'], ['-k', '5.10.0']);
    expect(open['cols'], 80);
    expect(open['rows'], 24);
    expect(open['binds'], [
      {'host': '/data', 'guest': '/mnt/data'},
    ]);

    final chunks = <Uint8List>[];
    final sub = session.output.listen(chunks.add);
    workspace.emit(<String, Object?>{
      'type': 'pty',
      'sessionId': 'other',
      'data': Uint8List.fromList(<int>[1]),
    });
    workspace.emit(<String, Object?>{
      'type': 'pty',
      'sessionId': open['sessionId'],
      'data': Uint8List.fromList(<int>[97, 98]),
    });
    await session.write(Uint8List.fromList(<int>[1, 2]));
    await session.resize(100, 30);
    await session.close();
    workspace.emit(<String, Object?>{
      'type': 'ptyExit',
      'sessionId': open['sessionId'],
      'exitCode': 7,
    });
    expect(await session.exitCode, 7);
    await sub.cancel();
    expect(chunks, [
      Uint8List.fromList(<int>[97, 98]),
    ]);

    expect(workspace.argsOf('ptyWrite')!['sessionId'], open['sessionId']);
    expect(
      workspace.argsOf('ptyWrite')!['data'],
      Uint8List.fromList(<int>[1, 2]),
    );
    expect(workspace.argsOf('ptyResize')!['cols'], 100);
    expect(workspace.argsOf('ptyResize')!['rows'], 30);
    expect(workspace.argsOf('ptyClose')!['sessionId'], open['sessionId']);
  });
}
