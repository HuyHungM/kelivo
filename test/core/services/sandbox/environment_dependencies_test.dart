import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/sandbox/environment_dependencies.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'dependency_test_runtime.dart';
import 'sandbox_channel_harness.dart';
import '../../../support/business_test_harness.dart';
import '../../../features/workspace/environment/environment_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late EnvironmentProvider env;
  late DependencyTestRuntime runtime;
  late FakeMirrorService mirrors;
  late EnvironmentDependencies service;
  Future<void> setup({bool alpine = false, bool disposeService = true}) async {
    env = EnvironmentProvider(preferences: createBusinessTestPreferences());
    await env.loaded;
    await env.setState(
      EnvironmentState(
        phase: EnvironmentPhase.ready,
        distro: alpine ? 'alpine' : 'ubuntu',
        arch: 'arm64',
      ),
    );
    runtime = DependencyTestRuntime();
    mirrors = FakeMirrorService(env);
    service = EnvironmentDependencies(
      runtime: runtime,
      env: env,
      mirrors: mirrors,
    );
    addTearDown(env.dispose);
    if (disposeService) addTearDown(service.dispose);
  }

  test(
    'stack disposal cancels a running dependency install without verification',
    () async {
      await setup(disposeService: false);
      final gate = runtime.installGate = Completer<void>();
      final installing = service.install(EnvironmentDependency.node);
      await pumpEventQueue();
      final request = runtime.requests.single;
      service.dispose();
      if (!gate.isCompleted) gate.complete();
      await installing;
      expect(runtime.cancelledId, request.runId);
      expect(request.isCancelled!(), isTrue);
      expect(runtime.requests, hasLength(1));
      expect(service.lastInstalled, isNull);
      expect(service.failure, DependencyFailure.cancelled);
      expect(service.busy, isFalse);
    },
  );

  test(
    'stack disposal during setup prevents a late dependency probe',
    () async {
      await setup(disposeService: false);
      final refreshing = service.refresh();
      service.dispose();
      await refreshing;
      expect(runtime.requests, isEmpty);
      expect(service.failure, DependencyFailure.cancelled);
    },
  );

  for (final (:explicit, :delayed, :exit) in [
    (explicit: false, delayed: false, exit: false),
    (explicit: true, delayed: false, exit: false),
    (explicit: true, delayed: false, exit: true),
    (explicit: true, delayed: true, exit: true),
  ]) {
    test(
      explicit
          ? 'failed explicit stop blocks retry until ${exit ? 'later exit' : 'disposal'} (delayed acknowledgement: $delayed)'
          : 'disposal detaches an acknowledged dependency command when native stop fails without exit',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'kelivo_dep_cancel_',
        );
        addTearDown(() => root.delete(recursive: true));
        final channel = SandboxChannelHarness()..install();
        addTearDown(channel.dispose);
        final executing = Completer<void>();
        final registered = Completer<void>();
        if (!delayed) registered.complete();
        final stoppedIds = <Object?>[];
        channel.handler = (call) {
          if (call.method == 'probe') return channel.probeResult;
          if (call.method == 'exec') {
            if (!executing.isCompleted) executing.complete();
            return registered.future;
          }
          if (call.method == 'cancel') {
            stoppedIds.add((call.arguments as Map)['runId']);
            throw PlatformException(code: 'cancel_failed');
          }
          return null;
        };
        final env = EnvironmentProvider(
          preferences: createBusinessTestPreferences(),
        );
        addTearDown(env.dispose);
        await env.loaded;
        await env.setState(
          const EnvironmentState(
            phase: EnvironmentPhase.ready,
            distro: 'ubuntu',
            arch: 'arm64',
          ),
        );
        final owner = EnvironmentDependencies(
          runtime: AndroidProotRuntime(
            channel: channel.channel,
            env: env,
            rootfsDir: root,
            tmpDir: root,
          ),
          env: env,
          mirrors: FakeMirrorService(env),
        );
        var disposed = false;
        addTearDown(() {
          if (!registered.isCompleted) registered.complete();
          if (!disposed) owner.dispose();
        });
        var settled = false;
        final installing = owner
            .install(EnvironmentDependency.node)
            .whenComplete(() => settled = true);
        await executing.future.timeout(const Duration(seconds: 3));
        await pumpEventQueue();
        expect(channel.sink, isNotNull);
        final id = channel.argsOf('exec')!['runId'];
        if (explicit) {
          final stopFailed = throwsA(
            isA<WorkspaceChannelException>().having(
              (e) => e.code,
              'code',
              'cancel_failed',
            ),
          );
          await expectLater(
            owner.cancel().timeout(const Duration(seconds: 2)),
            stopFailed,
          );
          if (delayed) registered.complete();
          await pumpEventQueue();
          final retry = owner.install(EnvironmentDependency.git);
          await pumpEventQueue();
          expect(channel.methods.where((m) => m == 'exec'), hasLength(1));
          await retry.timeout(const Duration(seconds: 2));
          expect(stoppedIds, [id, if (delayed) id]);
          await expectLater(
            owner.cancel().timeout(const Duration(seconds: 2)),
            stopFailed,
          );
          expect(stoppedIds.last, id);
          expect(settled, isFalse);
          expect(owner.busy, isTrue);
          expect(owner.installing, EnvironmentDependency.node);
          expect(channel.sink, isNotNull);
        }
        if (exit) {
          channel.emit({'type': 'exit', 'runId': id, 'exitCode': 0});
        } else {
          owner.dispose();
          disposed = true;
        }
        await installing.timeout(const Duration(seconds: 2));
        await pumpEventQueue();
        expect(owner.busy, isFalse);
        expect(owner.failure, DependencyFailure.cancelled);
        expect(owner.lastInstalled, isNull);
        expect(channel.methods.where((m) => m == 'exec'), hasLength(1));
        expect(stoppedIds, isNotEmpty);
        expect(stoppedIds, everyElement(id));
        expect(channel.sink, isNull);
      },
    );
  }

  test('a pending PRoot option write survives environment disposal', () async {
    final preferences = createBusinessTestPreferences();
    final savingEnv = EnvironmentProvider(preferences: preferences);
    await savingEnv.loaded;
    final saving = savingEnv.setProotOptions(
      shell: '/bin/sh',
      arguments: '-k\n5.10.0',
    );
    savingEnv.dispose();
    await saving;
    final next = EnvironmentProvider(preferences: preferences);
    addTearDown(next.dispose);
    await next.loaded;
    expect(next.prootShell, '/bin/sh');
    expect(next.prootArguments, ['-k', '5.10.0']);
  });

  for (final alpine in [false, true]) {
    test(
      '${alpine ? 'apk' : 'apt'} installs and verifies each preset in the guest',
      () async {
        await setup(alpine: alpine);
        await service.refresh();
        expect(
          service.status(EnvironmentDependency.python),
          DependencyStatus.missing,
        );
        for (final dependency in EnvironmentDependency.values) {
          await service.install(dependency);
          expect(service.failure, isNull);
          expect(service.status(dependency), DependencyStatus.installed);
          expect(service.lastInstalled, dependency);
        }
        expect(runtime.requests.every((r) => r.cwd == '/'), isTrue);
        expect(
          runtime.requests
              .where(
                (r) =>
                    r.command.contains('install -y') ||
                    r.command.contains('apk --wait 60 add'),
              )
              .every((r) => r.timeout == const Duration(minutes: 30)),
          isTrue,
        );
      },
    );
  }
  test(
    'incomplete status output stays unknown instead of reporting missing',
    () async {
      await setup();
      runtime.incompleteProbe = true;
      await service.refresh();
      expect(service.failure, DependencyFailure.check);
      expect(
        service.status(EnvironmentDependency.python),
        DependencyStatus.unknown,
      );
    },
  );
  test(
    'failed install has log, remains retryable, then verifies success',
    () async {
      await setup();
      runtime.failInstall = true;
      await service.install(EnvironmentDependency.python);
      expect(service.failure, DependencyFailure.install);
      expect(
        service.status(EnvironmentDependency.python),
        DependencyStatus.unknown,
      );
      expect(service.log, contains('Installing packages'));
      runtime.failInstall = false;
      await service.install(EnvironmentDependency.python);
      expect(service.failure, isNull);
      expect(
        service.status(EnvironmentDependency.python),
        DependencyStatus.installed,
      );
    },
  );
  test(
    'serializes installs, cancels the active guest and never claims success',
    () async {
      await setup();
      runtime.installGate = Completer<void>();
      final installing = service.install(EnvironmentDependency.node);
      await Future<void>.delayed(Duration.zero);
      await service.install(EnvironmentDependency.git);
      expect(runtime.requests, hasLength(1));
      expect(service.busy, isTrue);
      await service.cancel();
      await installing;
      expect(runtime.cancelledId, runtime.requests.first.runId);
      expect(service.failure, DependencyFailure.cancelled);
      expect(service.lastInstalled, isNull);
      expect(service.busy, isFalse);
    },
  );
  test(
    'reapplies saved official and mirror sources before installing',
    () async {
      await setup();
      await env.setMirror(
        MirrorCategory.apt,
        const MirrorSelection(useMirror: false, manual: true),
      );
      await env.setMirror(
        MirrorCategory.pip,
        const MirrorSelection(
          useMirror: true,
          mirrorId: 'pip.tuna',
          manual: true,
        ),
      );
      await service.install(EnvironmentDependency.python);
      expect(mirrors.applied.map((v) => v.$1), [
        MirrorCategory.apt,
        MirrorCategory.pip,
      ]);
      expect(mirrors.applied.first.$2.host, 'ports.ubuntu.com');
      expect(mirrors.applied.last.$2.host, 'pypi.tuna.tsinghua.edu.cn');
    },
  );
  test(
    'reset clears detected packages and blocks installation until ready',
    () async {
      await setup();
      await service.install(EnvironmentDependency.git);
      await env.setState(const EnvironmentState());
      final count = runtime.requests.length;
      await service.install(EnvironmentDependency.node);
      expect(runtime.requests, hasLength(count));
      expect(
        service.status(EnvironmentDependency.git),
        DependencyStatus.unknown,
      );
    },
  );
}
