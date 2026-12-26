import 'dart:async';
import '../../models/provider_oauth.dart';

class OAuthCancellation {
  final _cancelled = Completer<void>();
  final _saving = Completer<void>();
  bool get isCancelled => _cancelled.isCompleted;
  bool get isSaving => _saving.isCompleted;
  Future<void> get whenCancelled => _cancelled.future;
  Future<void> get whenSaving => _saving.future;

  // Once the grant write starts, direct cancellation cannot undo its commit.
  void beginSaving() {
    check();
    _saving.complete();
  }

  void cancel() {
    if (!isCancelled && !isSaving) _cancelled.complete();
  }

  void check() {
    if (isCancelled) {
      throw const ProviderOAuthException(ProviderOAuthFailure.cancelled);
    }
  }

  Future<void> wait(Duration duration) async {
    check();
    final elapsed = Completer<void>();
    final timer = Timer(duration, elapsed.complete);
    try {
      await Future.any([elapsed.future, whenCancelled]);
    } finally {
      timer.cancel();
    }
    check();
  }
}
