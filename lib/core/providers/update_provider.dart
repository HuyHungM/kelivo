import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/update/update_downloader.dart';
import '../services/update/update_installer.dart';
import '../services/update/update_manifest.dart';
import '../services/update/update_source.dart';

enum UpdatePhase { idle, available, downloading, failed, ready, installing }

enum UpdateCheck { idle, checking, current, found, failed }

class UpdateProvider extends ChangeNotifier {
  UpdateProvider({
    UpdateSource? source,
    UpdateDownloader? downloader,
    UpdateInstaller? installer,
    this.detectPlatform = UpdatePlatform.detect,
  }) : source = source ?? UpdateSource(UpdateHttp()),
       downloader = downloader ?? UpdateDownloader(UpdateHttp()),
       installer = installer ?? UpdateInstaller();

  final UpdateSource source;
  final UpdateDownloader downloader;
  final UpdateInstaller installer;
  final Future<UpdatePlatform> Function() detectPlatform;

  static const _snapshotKey = 'kelivo_update_release';
  static const _installedKey = 'kelivo_update_installed';
  static const _skippedKey = 'kelivo_update_skipped';
  static const _invalidKey = 'kelivo_update_invalid_asset';
  static const _lastCheckKey = 'kelivo_update_last_check';
  late SharedPreferences _prefs;
  UpdatePlatform platform = const UpdatePlatform(UpdateTarget.releasePage);
  String currentVersion = '';
  UpdateManifest? release;
  UpdateManifest? installed;
  // Only populated on the first launch after an upgrade.
  String? previousVersion;
  int total = 0, received = 0;
  int? secondsLeft;
  UpdatePhase phase = UpdatePhase.idle;
  UpdateCheck check = UpdateCheck.idle;
  DateTime? lastCheck;
  bool openFailed = false;
  bool _confirmingInstall = false;
  bool _packageMissing = false;
  String? _invalidName;
  bool get invalidPackage =>
      _invalidName != null && _invalidName == release?.filename(platform);
  bool get external => platform.target.external || _packageMissing;
  bool get visible => phase != UpdatePhase.idle && release != null;
  double get progress => total > 0 ? (received / total).clamp(0.0, 1.0) : 0;
  Future<void>? _initializing;
  // An explicit action owns the cached package while the server is being queried.
  int _actionRevision = 0;
  bool _applyingCheck = false;
  CancelToken? _transfer;
  File? _file;
  bool _disposed = false;

  Future<void> initialize() =>
      _initializing ??= _restore().onError((Object e, StackTrace s) {
        _initializing = null;
        Error.throwWithStackTrace(e, s);
      });

  Future<void> _restore() async {
    _prefs = await SharedPreferences.getInstance();
    platform = await detectPlatform();
    currentVersion = (await PackageInfo.fromPlatform()).version;
    await _restoreInstalled();
    _invalidName = _prefs.getString(_invalidKey);
    final last = _prefs.getInt(_lastCheckKey);
    if (last != null) lastCheck = DateTime.fromMillisecondsSinceEpoch(last);
    final saved = _prefs.getString(_snapshotKey);
    if (saved == null) {
      if (lastCheck != null && !platform.target.external) {
        await downloader.cleanObsolete(null);
      }
      _notify();
      return;
    }
    try {
      final snapshot = jsonDecode(saved) as Map<String, dynamic>;
      final info = UpdateManifest.fromJson(
        snapshot['release'] as Map<String, dynamic>,
      );
      final comparison = UpdateManifest.compareVersions(
        info.version,
        currentVersion,
      );
      final name = info.filename(platform);
      if (comparison <= 0) {
        if (comparison == 0) {
          final from = snapshot['from'] as String?;
          if (from != currentVersion) previousVersion = from;
          await _rememberInstalled(info);
        }
        await _prefs.remove(_snapshotKey);
      } else if (name != null &&
          snapshot['name'] == name &&
          _prefs.getString(_skippedKey) != info.version) {
        final file = await downloader.package(name);
        release = info;
        total = snapshot['total'] as int;
        _file = file;
        await _inspectDownload();
        // An available-only release is announced again after an authorized check.
        if (phase == UpdatePhase.available) phase = UpdatePhase.idle;
        if (visible) check = UpdateCheck.found;
      }
    } on FormatException {
      await _prefs.remove(_snapshotKey);
    } on TypeError {
      await _prefs.remove(_snapshotKey);
    }
    if (!platform.target.external) {
      await downloader.cleanObsolete(_file?.path);
    }
    _notify();
  }

  Future<void> _restoreInstalled() async {
    final saved = _prefs.get(_installedKey);
    if (saved == null) return;
    try {
      final info = UpdateManifest.fromJson(
        jsonDecode(saved as String) as Map<String, dynamic>,
      );
      if (UpdateManifest.compareVersions(info.version, currentVersion) == 0) {
        installed = info;
        return;
      }
    } catch (e) {
      debugPrint('Invalid cached release notes: $e');
    }
    await _rememberInstalled(null);
  }

  Future<void> _rememberInstalled(UpdateManifest? info) async {
    installed = info;
    // A notes cache failure must not block restoring or clearing a pending update.
    try {
      if (info == null) {
        await _prefs.remove(_installedKey);
        return;
      }
      final data = jsonEncode(info.toJson());
      if (_prefs.get(_installedKey) != data) {
        await _prefs.setString(_installedKey, data);
      }
    } on Exception catch (e) {
      debugPrint('Caching release notes: $e');
    }
  }

  Future<void> _inspectDownload() async {
    final file = _file;
    if (file != null && total > 0) {
      if (invalidPackage) {
        received = 0;
        phase = UpdatePhase.failed;
        return;
      }
      if (await file.exists() && await file.length() == total) {
        received = total;
        final failed = await File('${file.path}.failed').exists();
        phase = !failed && await installer.canInstall(platform)
            ? UpdatePhase.ready
            : UpdatePhase.failed;
        return;
      }
      received = await downloader.partialLength(file);
      if (received > 0 && received < total) {
        phase = UpdatePhase.failed;
        return;
      }
    }
    received = 0;
    phase = UpdatePhase.available;
  }

  Future<void> checkForUpdates({bool manual = false}) async {
    try {
      await initialize();
    } catch (e) {
      debugPrint('Update initialization: $e');
      check = UpdateCheck.failed;
      _notify();
      return;
    }
    if (_disposed ||
        check == UpdateCheck.checking ||
        _transfer != null ||
        _confirmingInstall ||
        phase == UpdatePhase.installing) {
      return;
    }
    final revision = _actionRevision;
    check = UpdateCheck.checking;
    _notify();
    try {
      final result = await source.check(currentVersion);
      if (_disposed || revision != _actionRevision) return;
      final info = result.available;
      if (info == null ||
          !manual && _prefs.getString(_skippedKey) == info.version) {
        _applyingCheck = true;
        if (result.current case final current?) {
          await _rememberInstalled(current);
        }
        if (_file != null) await downloader.removePackage(_file!);
        await _prefs.remove(_snapshotKey);
        release = null;
        _file = null;
        received = 0;
        total = 0;
        phase = UpdatePhase.idle;
        check = info == null ? UpdateCheck.current : UpdateCheck.idle;
      } else {
        final name = info.filename(platform);
        var file = name == null ? null : await downloader.package(name);
        var size = 0;
        var missing = false;
        if (file != null && name != null) {
          try {
            size = await source.packageSize(info.packageUrls(platform));
          } on UpdatePackageUnavailable {
            // A release may omit an optional architecture or renderer.
            missing = true;
            file = null;
          }
        }
        if (_disposed || revision != _actionRevision) return;
        _applyingCheck = true;
        final changedSize =
            _file != null && _file!.path == file?.path && total != size;
        if (changedSize) {
          // Revoke the obsolete bytes before any file operation that can fail.
          phase = UpdatePhase.failed;
          received = 0;
          await _rememberRejected(name!);
        } else if (_file != null && _file!.path != file?.path) {
          await downloader.removePackage(_file!);
        }
        if (manual) await _prefs.remove(_skippedKey);
        await _prefs.setString(
          _snapshotKey,
          jsonEncode({
            'release': info.toJson(),
            'from': currentVersion,
            'total': size,
            'name': file == null ? null : name,
          }),
        );
        _packageMissing = missing;
        release = info;
        total = size;
        _file = file;
        openFailed = false;
        if (changedSize) {
          await downloader.removePackage(file!, mustRemove: true);
          await _clearRejected();
        }
        await _inspectDownload();
        check = UpdateCheck.found;
      }
      lastCheck = DateTime.now();
      await _prefs.setInt(_lastCheckKey, lastCheck!.millisecondsSinceEpoch);
    } catch (e) {
      if (revision == _actionRevision) {
        debugPrint('Update check: $e');
        check = UpdateCheck.failed;
      }
    } finally {
      _applyingCheck = false;
      if (check == UpdateCheck.checking) {
        check = visible ? UpdateCheck.found : UpdateCheck.idle;
      }
      _notify();
    }
  }

  Future<void> skip() async {
    if (phase != UpdatePhase.available || _applyingCheck) return;
    _actionRevision++;
    final version = release!.version;
    phase = UpdatePhase.idle;
    if (check != UpdateCheck.checking) check = UpdateCheck.idle;
    _notify();
    await Future.wait([
      _prefs.setString(_skippedKey, version),
      _prefs.remove(_snapshotKey),
    ]);
  }

  Future<void> download() async {
    final info = release;
    final file = _file;
    if (info == null ||
        file == null ||
        _transfer != null ||
        _applyingCheck ||
        !(phase == UpdatePhase.available || phase == UpdatePhase.failed)) {
      return;
    }
    _actionRevision++;
    final token = _transfer = CancelToken();
    openFailed = false;
    secondsLeft = null;
    phase = UpdatePhase.downloading;
    _notify();
    final watch = Stopwatch()..start();
    int? initial;
    try {
      if (invalidPackage) {
        await downloader.removePackage(file, mustRemove: true);
        await _clearRejected();
      }
      await downloader.download(
        urls: info.packageUrls(platform),
        file: file,
        total: total,
        cancel: token,
        onProgress: (bytes) {
          initial ??= bytes;
          received = bytes;
          final transferred = bytes - initial!;
          if (transferred > 0 && watch.elapsedMilliseconds >= 500) {
            secondsLeft =
                ((total - bytes) *
                        watch.elapsedMilliseconds /
                        transferred /
                        1000)
                    .ceil();
          }
          _notify();
        },
      );
      await _inspectDownload();
    } catch (e) {
      phase = UpdatePhase.failed;
      received = 0;
      if (token.isCancelled && !_disposed) {
        try {
          await downloader.discardPartial(file);
          phase = UpdatePhase.available;
        } on FileSystemException catch (cleanupError) {
          debugPrint('Update cancel: $cleanupError');
        }
      } else {
        debugPrint('Update download: $e');
      }
      if (phase == UpdatePhase.failed) {
        received = await downloader.partialLength(file);
      }
    } finally {
      _transfer = null;
      _notify();
    }
  }

  void cancelDownload() => _transfer?.cancel();

  Future<bool> _openLink(Uri url) async {
    try {
      return await installer.openLink(url);
    } catch (_) {
      return false;
    }
  }

  Future<bool> openInstalledRelease() =>
      _openLink(UpdateManifest.releasePage(currentVersion));

  Future<void> openRelease() async {
    openFailed = !await _openLink(UpdateManifest.downloadPage);
    _notify();
  }

  Future<void> confirmInstall(Future<void> Function() confirm) async {
    if (_disposed ||
        _confirmingInstall ||
        _applyingCheck ||
        phase != UpdatePhase.ready) {
      return;
    }
    _actionRevision++;
    _confirmingInstall = true;
    try {
      await confirm();
    } catch (e) {
      debugPrint('Update permission or confirmation: $e');
      openFailed = true;
      _notify();
    } finally {
      _confirmingInstall = false;
    }
  }

  Future<void> install() async {
    final file = _file;
    final info = release;
    if (_disposed ||
        info == null ||
        file == null ||
        _applyingCheck ||
        phase != UpdatePhase.ready) {
      return;
    }
    _actionRevision++;
    phase = UpdatePhase.installing;
    openFailed = false;
    _notify();
    try {
      if (UpdateManifest.compareVersions(info.version, currentVersion) <= 0) {
        phase = UpdatePhase.idle;
        return;
      }
      if (!await file.exists() || await file.length() != total) {
        received = 0;
        phase = UpdatePhase.failed;
        return;
      }
      if (_disposed) return;
      openFailed = !await installer.openPackage(file);
      phase = UpdatePhase.ready;
    } catch (e) {
      debugPrint('Update install: $e');
      openFailed = true;
      phase = UpdatePhase.ready;
    } finally {
      _notify();
    }
  }

  Future<void> _rememberRejected(String name) async {
    _invalidName = name;
    await _prefs.setString(_invalidKey, name);
  }

  Future<void> _clearRejected() async {
    await _prefs.remove(_invalidKey);
    _invalidName = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _transfer?.cancel();
    super.dispose();
  }
}
