import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:Kelivo/core/models/workspace_directory_access.dart';

const String kWorkspaceMethodChannel = 'app.workspace';
const String kWorkspaceEventChannel = 'app.workspace/events';

/// Typed client for the Android Workspace plugin.
class WorkspaceChannel {
  WorkspaceChannel({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
    BinaryMessenger? messenger,
  }) : _methods =
           methodChannel ??
           MethodChannel(
             kWorkspaceMethodChannel,
             const StandardMethodCodec(),
             messenger,
           ),
       _events =
           eventChannel ??
           EventChannel(
             kWorkspaceEventChannel,
             const StandardMethodCodec(),
             messenger,
           );

  final MethodChannel _methods;
  final EventChannel _events;
  Stream<Map<String, Object?>>? _eventStream;

  static bool get isSupportedPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Stream<Map<String, Object?>> get events {
    return _eventStream ??= _events.receiveBroadcastStream().map(_asEventMap);
  }

  Future<ProbeResult> probe() async {
    try {
      final raw = await _methods.invokeMethod<Object?>('probe');
      return ProbeResult.fromMap(_asStringKeyedMap(raw, 'probe'));
    } on MissingPluginException {
      return const ProbeResult(
        supported: false,
        abi: '',
        reason: 'missing_plugin',
      );
    }
  }

  Future<void> exec(ExecArgs args) async {
    await _invoke('exec', args.toMap());
  }

  Future<void> stdinWrite(String runId, Uint8List data) async {
    await _invoke('stdinWrite', {'runId': runId, 'data': data});
  }

  Future<bool> cancel(String runId) async {
    final raw = await _invoke('cancel', {'runId': runId});
    return raw == true;
  }

  Future<int?> ptyOpen({
    required String sessionId,
    required String rootfsDir,
    required String tmpDir,
    required String cwd,
    Map<String, String> env = const <String, String>{},
    List<BindMount> binds = const <BindMount>[],
    List<String> prootArguments = const [],
    String? shell,
    required int cols,
    required int rows,
  }) async {
    final raw = await _invoke('ptyOpen', {
      'sessionId': sessionId,
      'rootfsDir': rootfsDir,
      'tmpDir': tmpDir,
      'cwd': cwd,
      'env': env,
      'binds': [for (final bind in binds) bind.toMap()],
      if (prootArguments.isNotEmpty) 'prootArguments': prootArguments,
      if (shell != null && shell.isNotEmpty) 'shell': shell,
      'cols': cols,
      'rows': rows,
    });
    if (raw is Map) {
      return _readInt(_asStringKeyedMap(raw, 'ptyOpen')['pid']);
    }
    return _readInt(raw);
  }

  Future<void> ptyWrite({
    required String sessionId,
    required Uint8List data,
  }) async {
    await _invoke('ptyWrite', {'sessionId': sessionId, 'data': data});
  }

  Future<void> ptyResize({
    required String sessionId,
    required int cols,
    required int rows,
  }) async {
    await _invoke('ptyResize', {
      'sessionId': sessionId,
      'cols': cols,
      'rows': rows,
    });
  }

  Future<void> ptyClose(String sessionId) async {
    await _invoke('ptyClose', {'sessionId': sessionId});
  }

  Future<void> extractRootfs({
    required String archivePath,
    required String destDir,
    String format = 'tar.gz',
  }) async {
    await _invoke('extractRootfs', {
      'archivePath': archivePath,
      'destDir': destDir,
      'format': format,
    });
  }

  Future<Map<String, Object?>> inspectRootfs(String path, String arch) async =>
      _asStringKeyedMap(
        await _invoke('inspectRootfs', {'rootfsDir': path, 'arch': arch}),
        'inspectRootfs',
      );

  /// Android retries deletion after repairing guest directory permissions.
  Future<void> deleteEnvironmentDirectory(String path) async {
    await _invoke('deleteEnvironmentDirectory', {'path': path});
  }

  Future<void> setEnvironmentBusy(bool busy) async {
    await _invoke('setEnvironmentBusy', {'busy': busy});
  }

  Future<void> patchRootfs({
    required String rootfsDir,
    String? aptMirrorBaseUrl,
    required String arch,
    List<int> gids = const <int>[3003, 9997],
    String ubuntuCodename = 'noble',
    List<String>? dnsServers,
    String? hostname,
  }) async {
    await _invoke('patchRootfs', {
      'rootfsDir': rootfsDir,
      if (aptMirrorBaseUrl != null) 'aptMirrorBaseUrl': aptMirrorBaseUrl,
      'arch': arch,
      'gids': gids,
      'ubuntuCodename': ubuntuCodename,
      if (dnsServers != null) 'dnsServers': dnsServers,
      if (hostname != null) 'hostname': hostname,
    });
  }

  Future<String> sha256File(String path) async {
    final raw = await _invoke('sha256File', {'path': path});
    if (raw is String && raw.isNotEmpty) return raw;
    throw WorkspaceChannelException(
      code: 'workspace',
      message: 'sha256File returned no digest',
    );
  }

  Future<FreeSpace> freeSpace(String path) async {
    final raw = await _invoke('freeSpace', {'path': path});
    return FreeSpace.fromMap(_asStringKeyedMap(raw, 'freeSpace'));
  }

  Future<void> keepScreenOn(bool enabled) async {
    await _invoke('keepScreenOn', {'enabled': enabled});
  }

  Future<bool> hasDirectoryStorageAccess() async =>
      await _invoke('hasDirectoryStorageAccess') == true;

  Future<void> setExternalMounts(List<BindMount> mounts) async {
    await _invoke('setExternalMounts', {
      'mounts': [for (final mount in mounts) mount.toMap()],
    });
  }

  Future<bool> requestDirectoryStorageAccess() async =>
      await _invoke('requestDirectoryStorageAccess') == true;

  Future<WorkspaceDirectory?> pickDirectory() async {
    final raw = await _invoke('pickDirectory');
    return raw == null ? null : _directoryResult(raw);
  }

  Future<WorkspaceDirectory> resolveDirectory(
    WorkspaceDirectoryAccess access,
  ) async {
    _checkDirectoryPlatform(access);
    return _directoryResult(
      await _invoke('resolveDirectory', {'token': access.token}),
    );
  }

  Future<void> releaseDirectory(WorkspaceDirectoryAccess access) async {
    if (!isSupportedPlatform || access.platform != defaultTargetPlatform.name) {
      return;
    }
    await _invoke('releaseDirectory', {'token': access.token});
  }

  void _checkDirectoryPlatform(WorkspaceDirectoryAccess access) {
    if (!isSupportedPlatform || access.platform != defaultTargetPlatform.name) {
      throw const WorkspaceChannelException(
        code: 'external_folder_unavailable',
      );
    }
  }

  WorkspaceDirectory _directoryResult(Object? raw) {
    final map = _asStringKeyedMap(raw, 'directory');
    final path = map['path'] as String?;
    final token = map['token'] as String?;
    if (path == null || path.isEmpty || token == null || token.isEmpty) {
      throw const WorkspaceChannelException(
        code: 'external_folder_unavailable',
      );
    }
    return WorkspaceDirectory(
      path: path,
      access: WorkspaceDirectoryAccess(
        platform: defaultTargetPlatform.name,
        token: token,
      ),
    );
  }

  Future<Object?> _invoke(String method, [Map<String, Object?>? args]) async {
    try {
      return await _methods.invokeMethod<Object?>(method, args);
    } on MissingPluginException catch (error) {
      throw WorkspaceChannelException(
        code: 'missing_plugin',
        message: error.message,
      );
    } on PlatformException catch (error) {
      throw WorkspaceChannelException(
        code: error.code,
        message: error.message,
        details: error.details,
      );
    }
  }
}

class WorkspaceChannelException implements Exception {
  const WorkspaceChannelException({
    required this.code,
    this.message,
    this.details,
  });

  final String code;
  final String? message;
  final Object? details;

  @override
  String toString() => 'WorkspaceChannelException($code, $message)';
}

class ProbeResult {
  const ProbeResult({
    required this.supported,
    required this.abi,
    this.prootPath,
    this.loaderPath,
    this.nativeLibDir,
    this.reason,
  });

  final bool supported;
  final String abi;
  final String? prootPath;
  final String? loaderPath;
  final String? nativeLibDir;
  final String? reason;

  factory ProbeResult.fromMap(Map<String, Object?> map) {
    return ProbeResult(
      supported: map['supported'] == true,
      abi: _readString(map['abi']) ?? '',
      prootPath: _readString(map['prootPath']),
      loaderPath: _readString(map['loaderPath']),
      nativeLibDir: _readString(map['nativeLibDir']),
      reason: _readString(map['reason']),
    );
  }
}

class ExecArgs {
  const ExecArgs({
    required this.runId,
    required this.rootfsDir,
    required this.tmpDir,
    required this.cwd,
    required this.command,
    this.timeoutMs = 60000,
    this.keepStdinOpen = false,
    this.env = const <String, String>{},
    this.binds = const <BindMount>[],
    this.prootArguments = const [],
    this.shell,
  });

  final String runId;
  final String rootfsDir;
  final String tmpDir;
  final String cwd;
  final String command;
  final int timeoutMs;
  final bool keepStdinOpen;
  final Map<String, String> env;
  final List<BindMount> binds;
  final List<String> prootArguments;
  final String? shell;

  Map<String, Object?> toMap() => {
    'runId': runId,
    'rootfsDir': rootfsDir,
    'tmpDir': tmpDir,
    'cwd': cwd,
    'command': command,
    'timeoutMs': timeoutMs,
    if (keepStdinOpen) 'keepStdinOpen': true,
    'env': env,
    'binds': [for (final bind in binds) bind.toMap()],
    if (prootArguments.isNotEmpty) 'prootArguments': prootArguments,
    if (shell != null && shell!.isNotEmpty) 'shell': shell,
  };
}

class BindMount {
  const BindMount({
    required this.host,
    required this.guest,
    this.readOnly = false,
  });

  final String host;
  final String guest;
  final bool readOnly;

  Map<String, Object?> toMap() => {
    'host': host,
    'guest': guest,
    if (readOnly) 'readOnly': true,
  };
}

class FreeSpace {
  const FreeSpace({required this.freeBytes, required this.totalBytes});

  final int freeBytes;
  final int totalBytes;

  factory FreeSpace.fromMap(Map<String, Object?> map) {
    return FreeSpace(
      freeBytes: _readInt(map['freeBytes']) ?? 0,
      totalBytes: _readInt(map['totalBytes']) ?? 0,
    );
  }
}

Map<String, Object?> _asEventMap(dynamic event) {
  return _asStringKeyedMap(event, 'event');
}

Map<String, Object?> _asStringKeyedMap(Object? raw, String label) {
  if (raw is Map) {
    return <String, Object?>{
      for (final entry in raw.entries) entry.key.toString(): entry.value,
    };
  }
  throw WorkspaceChannelException(
    code: 'workspace',
    message: '$label result is not a map',
  );
}

String? _readString(Object? value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

int? _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
