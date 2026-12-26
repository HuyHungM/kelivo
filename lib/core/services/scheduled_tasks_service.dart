import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/scheduled_task.dart';
import 'notification_service.dart';

class ScheduledRunCancellation {
  bool cancelled = false;
  Future<void> Function()? onCancel;

  Future<void> cancel() async {
    cancelled = true;
    await onCancel?.call();
  }

  void check() {
    if (cancelled) throw StateError('cancelled');
  }
}

typedef ScheduledTaskExecutor =
    Future<Map<String, Object?>> Function(
      ScheduledTask task,
      ScheduledRunCancellation cancellation,
      Future<void> Function(String conversationId) onConversation,
    );

class ScheduledTasksService extends ChangeNotifier {
  ScheduledTasksService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('app.scheduled_tasks') {
    _channel.setMethodCallHandler(_handle);
  }

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static final ScheduledTasksService instance = ScheduledTasksService();

  final MethodChannel _channel;
  ScheduledTaskExecutor? _executor;
  final _active = <String, ScheduledRunCancellation>{};
  final _executions = <Completer<void>>{};
  List<ScheduledTask> tasks = const [];
  bool exactAlarms = false;
  bool loaded = false;
  String? error;
  bool _disposed = false;
  bool _stoppingForExit = false;

  Future<void> attach(ScheduledTaskExecutor executor) async {
    if (_stoppingForExit) return;
    _executor = executor;
    try {
      await _channel.invokeMethod<void>('ready');
      await refresh();
    } catch (e) {
      _recordError(e);
    }
  }

  void detach(ScheduledTaskExecutor executor) {
    if (!identical(_executor, executor)) return;
    _executor = null;
    for (final cancellation in _active.values.toList()) {
      unawaited(cancellation.cancel().catchError(_recordError));
    }
  }

  /// Stop dispatch before chat shutdown, then await run status persistence.
  Future<void> stopForExit() async {
    _stoppingForExit = true;
    try {
      await Future.wait([
        for (final cancellation in _active.values.toList())
          cancellation.cancel(),
      ]);
    } finally {
      await Future.wait([
        for (final execution in _executions) execution.future,
      ]);
    }
  }

  void discardPendingNotificationNavigation() {
    NotificationService.takePendingScheduledRunId();
  }

  Future<void> _handle(MethodCall call) async {
    switch (call.method) {
      case 'changed':
        await refresh();
      case 'run':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        final id = args['runId'] as String;
        if (_active.containsKey(id)) return;
        final ScheduledTask task;
        try {
          task = ScheduledTask.fromJson(
            jsonDecode(args['task'] as String) as Map<String, dynamic>,
          );
        } catch (_) {
          await _channel.invokeMethod<void>('finish', {
            'runId': id,
            'status': 'failed',
            'error': 'invalid_task',
          });
          return;
        }
        final cancellation = ScheduledRunCancellation();
        _active[id] = cancellation;
        unawaited(_execute(id, task, cancellation));
      case 'cancel':
        await _active[call.arguments]?.cancel();
    }
  }

  Future<void> _execute(
    String id,
    ScheduledTask task,
    ScheduledRunCancellation cancellation,
  ) async {
    final completion = Completer<void>();
    _executions.add(completion);
    try {
      if (_stoppingForExit) await cancellation.cancel();
      await _executeRun(id, task, cancellation);
    } finally {
      _executions.remove(completion);
      completion.complete();
    }
  }

  Future<void> _executeRun(
    String id,
    ScheduledTask task,
    ScheduledRunCancellation cancellation,
  ) async {
    Map<String, Object?> result;
    try {
      final executor = _executor;
      cancellation.check();
      if (executor == null) throw StateError('runner_not_ready');
      result = await executor(
        task,
        cancellation,
        (conversationId) => _channel.invokeMethod<void>('conversation', {
          'runId': id,
          'conversationId': conversationId,
        }),
      );
    } catch (e) {
      try {
        await cancellation.cancel();
      } catch (_) {
        // Still report the original execution failure if cleanup also fails.
      }
      result = {'status': 'failed', 'error': e.toString()};
    }
    try {
      await _channel.invokeMethod<void>('finish', {'runId': id, ...result});
    } catch (e) {
      _recordError(e);
    } finally {
      _active.remove(id);
      await refresh();
    }
  }

  void _apply(Map<Object?, Object?> data) {
    if (_disposed) return;
    tasks = (data['tasks'] as List)
        .map(
          (raw) => ScheduledTask.fromJson(
            jsonDecode(raw as String) as Map<String, dynamic>,
          ),
        )
        .toList();
    exactAlarms = data['exactAlarms'] == true;
    loaded = true;
    error = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      _apply((await _channel.invokeMapMethod<Object?, Object?>('list'))!);
    } catch (e) {
      _recordError(e);
    }
  }

  void _recordError(Object e) {
    if (_disposed) return;
    error = e.toString();
    loaded = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _channel.setMethodCallHandler(null);
    _executor = null;
    for (final cancellation in _active.values.toList()) {
      unawaited(cancellation.cancel().catchError(_recordError));
    }
    super.dispose();
  }

  Future<void> save(ScheduledTask task, {bool? enabled}) async {
    _apply(
      (await _channel.invokeMapMethod<Object?, Object?>(
        'save',
        task.toJson(enabled: enabled),
      ))!,
    );
  }

  Future<void> delete(String id) async {
    _apply(
      (await _channel.invokeMapMethod<Object?, Object?>('delete', {'id': id}))!,
    );
  }

  Future<void> runNow(String id) async {
    _apply(
      (await _channel.invokeMapMethod<Object?, Object?>('runNow', {'id': id}))!,
    );
  }

  Future<void> requestPermission() => _channel.invokeMethod<void>('permission');
}
