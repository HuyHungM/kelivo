import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/sandbox/environment_dependencies.dart';
import 'package:Kelivo/core/services/sandbox/environment_installer.dart';
import 'package:Kelivo/core/services/sandbox/environment_manager.dart';
import 'package:Kelivo/core/services/sandbox/guest_script_runner.dart';
import 'package:Kelivo/core/services/sandbox/mirror_service.dart';
import 'package:Kelivo/core/services/sandbox/mirror_speed_test.dart';
import 'package:Kelivo/core/services/sandbox/rootfs_source.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'package:Kelivo/utils/app_directories.dart';

class MobileWorkspaceStack {
  const MobileWorkspaceStack({
    required this.runtime,
    required this.manager,
    required this.mirrors,
    required this.channel,
    required this.dependencies,
  });

  final EnvironmentDependencies dependencies;
  final WorkspaceRuntime runtime;
  final EnvironmentManager manager;
  final MirrorService mirrors;
  final WorkspaceChannel channel;
}

/// A suspended bootstrap can outlive its environment during app teardown.
Future<MobileWorkspaceStack?> createMobileWorkspaceStack({
  required EnvironmentProvider env,
}) async {
  if (!WorkspaceChannel.isSupportedPlatform || env.isDisposed) return null;
  return _android(env);
}

Future<MobileWorkspaceStack?> _android(EnvironmentProvider env) async {
  final environmentDir = await AppDirectories.getEnvironmentDirectory();
  if (env.isDisposed) return null;
  final channel = WorkspaceChannel();
  final speedTest = MirrorSpeedTest();
  final installer = EnvironmentInstaller(
    channel: channel,
    env: env,
    source: RootfsSource(),
    speedTest: speedTest,
    environmentDir: environmentDir,
  );
  await installer.recoverInterruptedInstall();
  if (env.isDisposed) return null;
  final runtime = AndroidProotRuntime(
    channel: channel,
    env: env,
    rootfsDir: installer.rootfsDir,
    tmpDir: installer.tmpDir,
  );
  final guest = _MirrorGuestRunner(runtime, env);
  final mirrors = MirrorService(
    env: env,
    speedTest: speedTest,
    runInGuest: guest.run,
    cancelGuest: guest.cancel,
  );
  return MobileWorkspaceStack(
    runtime: runtime,
    dependencies: EnvironmentDependencies(
      runtime: runtime,
      env: env,
      mirrors: mirrors,
    ),
    manager: installer,
    mirrors: mirrors,
    channel: channel,
  );
}

class _MirrorGuestRunner {
  _MirrorGuestRunner(this.runtime, this.env);

  final WorkspaceRuntime runtime;
  final EnvironmentProvider env;
  String? lastRunId;

  Future<int> run(String script) async {
    final id = 'mirror-guest-${DateTime.now().microsecondsSinceEpoch}';
    lastRunId = id;
    final config = await env.loadExecutionConfig();
    if (lastRunId != id) return -1;
    return runGuestScript(
      runtime,
      script,
      runId: id,
      timeout: MirrorService.guestScriptTimeout,
      environment: config.variables,
      isCancelled: () => lastRunId != id,
    );
  }

  Future<void> cancel() async {
    final id = lastRunId;
    lastRunId = null;
    if (id == null) return;
    await runtime.cancel(id);
  }
}
