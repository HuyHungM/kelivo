import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/sandbox/environment_installer.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime_bootstrap.dart';

import '../../../support/business_test_harness.dart';
import '../../../support/fake_workspace_runtime.dart';
import '../sandbox/sandbox_channel_harness.dart';

class _PendingRuntime extends FakeWorkspaceRuntime {
  final gate = Completer<RuntimeStatus>();

  @override
  Future<RuntimeStatus> status() => gate.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late EnvironmentProvider env;

  setUp(() async {
    env = EnvironmentProvider(preferences: createBusinessTestPreferences());
    addTearDown(env.dispose);
    await env.loaded;
  });

  test('createWorkspaceStack leaves non-Android hosts empty', () async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      if (platform == TargetPlatform.android) continue;
      debugDefaultTargetPlatformOverride = platform;
      final stack = await createWorkspaceStack(env: env);
      expect(stack.runtime, isNull, reason: platform.name);
      expect(stack.environmentManager, isNull);
      expect(stack.mirrors, isNull);
      expect(stack.dependencies, isNull);
    }
  });

  test('applyWorkspaceStack registers the Android PRoot runtime', () async {
    await useAndroidWorkspaceDirectory();
    final stack = await createWorkspaceStack(env: env);
    addTearDown(() => stack.dependencies?.dispose());
    expect(stack.runtime, isA<AndroidProotRuntime>());
    expect(stack.environmentManager, isA<EnvironmentInstaller>());
    expect(stack.mirrors, isNotNull);
    expect(stack.dependencies!.runtime, same(stack.runtime));
    expect(stack.dependencies!.mirrors, same(stack.mirrors));
    final provider = WorkspaceRuntimeProvider();
    addTearDown(provider.dispose);
    applyWorkspaceStack(provider, stack);
    expect(provider.runtime, same(stack.runtime));
    expect((await provider.refresh()).engine, 'proot');
  });

  test('dispose invalidates a pending Workspace status refresh', () async {
    final runtime = _PendingRuntime();
    final provider = WorkspaceRuntimeProvider()..register(runtime);
    final pending = provider.refresh();
    provider.dispose();
    const status = RuntimeStatus(ready: true, engine: 'proot');
    runtime.gate.complete(status);
    expect(await pending, same(status));
    expect(provider.lastStatus, isNull);
  });
}
