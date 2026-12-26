import 'dart:async';

import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/environment_dependencies.dart';
import 'package:Kelivo/core/services/sandbox/environment_manager.dart';
import 'package:Kelivo/core/services/sandbox/mirror_service.dart';
import 'package:Kelivo/core/services/sandbox/mobile_workspace_bootstrap.dart';

import 'workspace_runtime.dart';

class WorkspaceStack {
  const WorkspaceStack({
    this.runtime,
    this.environmentManager,
    this.mirrors,
    this.dependencies,
  });

  final EnvironmentDependencies? dependencies;
  final WorkspaceRuntime? runtime;
  final EnvironmentManager? environmentManager;
  final MirrorService? mirrors;
}

/// Builds the Android Workspace stack, empty on unsupported hosts.
Future<WorkspaceStack> createWorkspaceStack({
  required EnvironmentProvider env,
}) async {
  final mobile = await createMobileWorkspaceStack(env: env);
  return WorkspaceStack(
    runtime: mobile?.runtime,
    environmentManager: mobile?.manager,
    mirrors: mobile?.mirrors,
    dependencies: mobile?.dependencies,
  );
}

/// Registers [stack.runtime] when present and refreshes provider status.
void applyWorkspaceStack(
  WorkspaceRuntimeProvider provider,
  WorkspaceStack stack,
) {
  final runtime = stack.runtime;
  if (runtime != null) {
    provider.register(runtime);
  }
  unawaited(provider.refresh());
}
