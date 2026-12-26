import 'package:flutter/foundation.dart';

import '../database/business_preferences.dart';
import '../services/backup/backup_activity.dart';
import '../services/backup/backup_cancel_token.dart';
import '../services/backup/backup_task_progress.dart';
import 'backup_provider.dart';
import 'backup_reminder_provider.dart';
import 's3_backup_provider.dart';
import 'settings_provider.dart';

enum BackupDestination { webdav, s3 }

enum BackupDestinationError implements Exception { remote, destination }

class ExternalBackupAutoProvider extends ChangeNotifier {
  ExternalBackupAutoProvider({
    required this.preferences,
    required this.settings,
    required this.reminder,
    required this.webdav,
    required this.s3,
    this.clock = DateTime.now,
  });

  final BusinessPreferences preferences;
  final SettingsProvider settings;
  final BackupReminderProvider reminder;
  final BackupProvider webdav;
  final S3BackupProvider s3;
  final DateTime Function() clock;

  static const _destinationKey = 'backup_auto_destination_v1';
  static const _lastKey = 'backup_auto_last_destination_v1';
  bool get enabled => settings.autoBackupEnabled;
  BackupCancelToken? _active;
  bool get busy => _active != null;
  bool get cancellable => _active?.cancellable ?? false;
  Object? failure;
  DateTime? _attemptedDue;
  bool _disposed = false;
  List<BackupDestination> get available {
    final (:webDav, :s3) = settings.backupConfigs;
    return [
      if (webDav.url.trim().isNotEmpty) BackupDestination.webdav,
      if (s3.endpoint.trim().isNotEmpty &&
          s3.bucket.trim().isNotEmpty &&
          s3.accessKeyId.trim().isNotEmpty)
        BackupDestination.s3,
    ];
  }

  BackupDestination? get savedDestination => BackupDestination.values
      .where((d) => d.name == preferences.getString(_destinationKey))
      .firstOrNull;
  BackupDestination? get destination {
    if (savedDestination case final value?) return value;
    final options = available;
    return options
            .where((d) => d.name == preferences.getString(_lastKey))
            .firstOrNull ??
        options.firstOrNull;
  }

  Future<void> select(BackupDestination value) async {
    if (!available.contains(value)) throw BackupDestinationError.destination;
    await preferences.setString(_destinationKey, value.name);
    resetAttempt();
    if (!_disposed) notifyListeners();
  }

  Future<void> enable(bool value, {String? password}) async {
    if (value) {
      if (!reminder.enabled) return;
      final options = available;
      final selected = destination;
      // A destination saved by an older build (the desktop folder) no longer
      // names a remote: make the user choose instead of uploading to the
      // first configured remote on their behalf.
      final saved = preferences.getString(_destinationKey);
      if (selected == null ||
          !options.contains(selected) ||
          (saved != null && savedDestination == null)) {
        throw BackupDestinationError.remote;
      }
      await preferences.setString(_destinationKey, selected.name);
    }
    await settings.setAutomaticBackup(value, password: password);
    resetAttempt();
    if (!_disposed) notifyListeners();
  }

  Future<void> cleanupDestinations() async {
    Future<void> quiet(Future<void> Function() clean) async {
      try {
        await clean();
      } catch (_) {}
    }

    final options = available;
    await Future.wait([
      if (options.contains(BackupDestination.webdav))
        quiet(() => webdav.cleanPartials(settings.webDavConfig)),
      if (options.contains(BackupDestination.s3))
        quiet(() => s3.cleanPartials(settings.s3Config)),
    ]);
  }

  void allowNextCheck() {
    _attemptedDue = null;
  }

  void resetAttempt() {
    _attemptedDue = null;
    failure = null;
  }

  void cancel() => _active?.cancel();

  @override
  void dispose() {
    _disposed = true;
    cancel();
    super.dispose();
  }

  Future<void> run(
    BackupDestination target, {
    required Future<String?> Function() password,
    required BackupCancelToken token,
    BackupProgressSink? onProgress,
  }) => _run(
    target: target,
    password: password,
    token: token,
    onProgress: onProgress,
  );

  Future<BackupDestination> _scheduledDestination(
    BackupCancelToken token,
  ) async {
    final destinationIsBeingEdited = switch (savedDestination) {
      BackupDestination.webdav => settings.savingWebDavConfig,
      BackupDestination.s3 => settings.savingS3Config,
      null => settings.savingWebDavConfig || settings.savingS3Config,
    };
    if (destinationIsBeingEdited) await preferences.flushPendingWrites();
    token.throwIfCancelled();
    final target = destination;
    if (target == null || !available.contains(target)) {
      throw BackupDestinationError.remote;
    }
    return target;
  }

  Future<void> _run({
    BackupDestination? target,
    required Future<String?> Function() password,
    required BackupCancelToken token,
    BackupProgressSink? onProgress,
  }) async {
    if (busy || BackupActivity.externalActive) {
      throw StateError('Backup already running');
    }
    BackupActivity.externalActive = true;
    _active = token;
    var wasCancellable = token.cancellable;
    if (!_disposed) notifyListeners();
    void report(BackupProgress progress) {
      if (!progress.cancellable) token.setCancellable(false);
      onProgress?.call(progress);
      if (wasCancellable != token.cancellable) {
        wasCancellable = token.cancellable;
        if (!_disposed) notifyListeners();
      }
    }

    try {
      final selected = target ?? await _scheduledDestination(token);
      token.throwIfCancelled();
      final secret = await password();
      token.throwIfCancelled();
      switch (selected) {
        case BackupDestination.webdav:
          if (!await webdav.backup(
            settings.webDavConfig,
            password: secret,
            onProgress: report,
            cancelToken: token,
          )) {
            throw Exception(webdav.message ?? 'WebDAV backup failed');
          }
        case BackupDestination.s3:
          if (!await s3.backup(
            settings.s3Config,
            password: secret,
            onProgress: report,
            cancelToken: token,
          )) {
            throw Exception(s3.message ?? 'S3 backup failed');
          }
      }
      await reminder.recordBackupCompleted(now: clock());
      await preferences.setString(_lastKey, selected.name);
      resetAttempt();
    } finally {
      _active = null;
      BackupActivity.externalActive = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> runIfDue(DateTime now, {required bool foreground}) async {
    final due = reminder.nextReminderAt;
    if (!foreground ||
        !enabled ||
        !reminder.enabled ||
        due == null ||
        now.isBefore(due) ||
        busy ||
        BackupActivity.isActive ||
        _attemptedDue == due) {
      return false;
    }
    _attemptedDue = due;
    final token = BackupCancelToken();
    BackupActivity.begin();
    try {
      await _run(password: settings.automaticBackupPassword, token: token);
      return true;
    } catch (error) {
      failure = error;
      rethrow;
    } finally {
      token.dispose();
      BackupActivity.end();
      if (!_disposed) notifyListeners();
    }
  }
}
