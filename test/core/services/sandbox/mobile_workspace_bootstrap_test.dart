import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/sandbox/environment_installer.dart';
import 'package:Kelivo/core/services/sandbox/mobile_workspace_bootstrap.dart';

import '../../../support/business_test_harness.dart';
import 'sandbox_channel_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late EnvironmentProvider env;

  setUp(() async {
    env = EnvironmentProvider(preferences: createBusinessTestPreferences());
    addTearDown(env.dispose);
    await env.loaded;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('only Android has a mobile Workspace runtime', () async {
    for (final platform in TargetPlatform.values) {
      if (platform == TargetPlatform.android) continue;
      debugDefaultTargetPlatformOverride = platform;
      final stack = await createMobileWorkspaceStack(env: env);
      addTearDown(() => stack?.dependencies.dispose());
      expect(stack, isNull, reason: platform.name);
    }
  });

  test(
    'disposal during bootstrap prevents late dependency registration',
    () async {
      await useAndroidWorkspaceDirectory();
      final closing = EnvironmentProvider(preferences: env.preferences);
      await closing.loaded;
      final pending = createMobileWorkspaceStack(env: closing);
      closing.dispose();
      expect(await pending, isNull);
    },
  );

  test(
    'Android recovers the previous PRoot install after interrupted patching',
    () async {
      final root = await useAndroidWorkspaceDirectory();
      final workspace = SandboxChannelHarness()..install();
      addTearDown(workspace.dispose);
      final previous = await Directory(
        '${root.path}/environment/previous-rootfs',
      ).create(recursive: true);
      await File(
        '${previous.path}/$kKelivoVersionFile',
      ).writeAsString('debian 13 arm64 trixie');
      await env.setState(
        const EnvironmentState(phase: EnvironmentPhase.patching, version: '1'),
      );
      final stack = await createMobileWorkspaceStack(env: env);
      addTearDown(() => stack?.dependencies.dispose());
      expect(stack!.runtime, isA<AndroidProotRuntime>());
      expect(stack.manager, isA<EnvironmentInstaller>());
      expect(stack.dependencies.runtime, same(stack.runtime));
      expect(stack.dependencies.mirrors, same(stack.mirrors));
      expect(env.state.phase, EnvironmentPhase.ready);
      expect(env.state.distro, 'debian');
      expect(env.state.version, '13');
      expect(env.state.codename, 'trixie');
      expect((await stack.runtime.status()).ready, isTrue);
      expect(await previous.exists(), isFalse);
    },
  );
}
