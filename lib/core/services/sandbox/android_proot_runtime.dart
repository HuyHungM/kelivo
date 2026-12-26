import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/channel_command_run.dart';
import 'package:Kelivo/core/services/sandbox/channel_pty_session.dart';
import 'package:Kelivo/core/services/sandbox/environment_installer.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';

/// Android proot [WorkspaceRuntime] over [WorkspaceChannel].
class AndroidProotRuntime implements WorkspaceStdioRuntime {
  AndroidProotRuntime({
    required this.channel,
    required this.env,
    required this.rootfsDir,
    required this.tmpDir,
  });

  final WorkspaceChannel channel;
  final EnvironmentProvider env;
  final Directory rootfsDir;
  final Directory tmpDir;

  @override
  bool get supportsPty => true;

  @override
  Future<RuntimeStatus> status() async {
    await env.loaded;
    if (!{
          EnvironmentPhase.ready,
          EnvironmentPhase.notInstalled,
          EnvironmentPhase.error,
        }.contains(env.state.phase) ||
        !await rootfsDir.exists()) {
      return const RuntimeStatus(
        ready: false,
        reason: 'environment_not_installed',
        engine: 'proot',
      );
    }
    final probe = await channel.probe();
    if (!probe.supported) {
      final native = probe.reason;
      return RuntimeStatus(
        ready: false,
        reason: native == null || native.isEmpty
            ? 'proot_missing'
            : 'proot_missing: $native',
        engine: 'proot',
      );
    }
    if (!await validateInstalledRootfsArchitecture(
      env: env,
      rootfsDir: rootfsDir,
      abi: probe.abi,
    )) {
      return RuntimeStatus(
        ready: false,
        reason: env.state.errorMessage,
        engine: 'proot',
      );
    }
    await _adoptOnDiskInstall();
    if (env.state.phase != EnvironmentPhase.ready) {
      return const RuntimeStatus(
        ready: false,
        reason: 'environment_not_installed',
        engine: 'proot',
      );
    }
    return const RuntimeStatus(ready: true, engine: 'proot');
  }

  @override
  Stream<CommandEvent> run(CommandRequest request) async* {
    await _requireReady();
    yield* runChannelCommand(
      channel: channel,
      request: request,
      args: _execArgs(request),
    );
  }

  @override
  Future<void> writeStdin(String runId, Uint8List data) =>
      channel.stdinWrite(runId, data);

  @override
  Future<void> cancel(String runId) async {
    await channel.cancel(runId);
  }

  @override
  Future<PtySession> openPty({
    required List<Mount> mounts,
    required String cwd,
    required Map<String, String> env,
    required int cols,
    required int rows,
  }) async {
    await _requireReady();
    // The native session map outlives a hot restart. Reusing an id kills the older PTY.
    final sessionId = 'pty-${const Uuid().v4()}';
    final session = ChannelPtySession(channel: channel, sessionId: sessionId);
    try {
      await channel.ptyOpen(
        sessionId: sessionId,
        rootfsDir: rootfsDir.path,
        tmpDir: tmpDir.path,
        cwd: cwd,
        env: env,
        binds: _binds(mounts),
        cols: cols,
        rows: rows,
        prootArguments: this.env.prootArguments,
        shell: this.env.prootShell,
      );
      return session;
    } catch (_) {
      await session.detach();
      rethrow;
    }
  }

  Future<void> _requireReady() async {
    final current = await status();
    if (!current.ready) {
      throw StateError(current.reason ?? 'environment_not_installed');
    }
  }

  ExecArgs _execArgs(CommandRequest request) {
    return ExecArgs(
      runId: request.runId,
      rootfsDir: rootfsDir.path,
      tmpDir: tmpDir.path,
      cwd: request.cwd,
      command: request.command,
      timeoutMs: request.timeout.inMilliseconds,
      keepStdinOpen: request.keepStdinOpen,
      env: request.env,
      binds: _binds(request.mounts),
      prootArguments: env.prootArguments,
      shell: env.prootShell,
    );
  }

  List<BindMount> _binds(List<Mount> mounts) {
    return [
      for (final mount in mounts)
        BindMount(
          host: mount.host,
          guest: mount.guest,
          readOnly: mount.readOnly,
        ),
    ];
  }

  /// Prefs can be empty after a reinstall while the rootfs is still on
  /// disk. Adopt that install so Settings and `shell` see `ready`.
  Future<void> _adoptOnDiskInstall() async {
    await env.loaded;
    if (env.state.phase == EnvironmentPhase.ready) return;
    if (env.state.phase != EnvironmentPhase.notInstalled &&
        env.state.phase != EnvironmentPhase.error) {
      return;
    }
    final versionFile = File(p.join(rootfsDir.path, kKelivoVersionFile));
    if (!await versionFile.exists()) return;
    final parts = (await versionFile.readAsString()).trim().split(
      RegExp(r'\s+'),
    );
    await env.setState(
      EnvironmentState(
        phase: EnvironmentPhase.ready,
        distro: parts.isNotEmpty ? parts[0] : 'custom',
        version: parts.length > 1 ? parts[1] : 'local',
        arch: parts.length > 2 ? parts[2] : 'arm64',
        codename: parts.length > 3 ? parts[3] : null,
        installedAt: DateTime.now().toUtc(),
        rootfsDir: rootfsDir.path,
        lastMirrorBase: env.state.lastMirrorBase,
      ),
    );
  }
}
