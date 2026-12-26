import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart' show CancelToken;
import 'package:http/http.dart' as http;

import '../api/generation/model_request_attempts.dart';
import '../api/opencode_free.dart';
import 'dio_http_client.dart' show TransportClientException;
import 'request_logger.dart';

const _classificationLimit = 64 * 1024;
const _maxAttempts = 8;
const _baseDelays = [800, 1600, 2400, 3200, 4000, 4000, 4000];
const _overloadMarker = 'overloaded';
// KMP fallback offsets for _overloadMarker.
const _overloadFallback = [0, 0, 0, 0, 0, 1, 0, 0, 0, 0];

/// OpenCode's sole overload-replay owner. Both transports remain owned here;
/// the Android transport is selected by route, never used as a failure fallback.
final class OpenCodeFreeClient extends http.BaseClient {
  OpenCodeFreeClient(
    http.Client fallback, {
    http.Client? androidClient,
    CancelToken? cancelToken,
    Random? random,
    Future<void> Function(Duration)? delay,
    void Function(int attempt, Duration delay)? onRetryPending,
  }) : _fallback = fallback,
       // Public client options need not expose the owned transport fields.
       // ignore: prefer_initializing_formals
       _androidClient = androidClient,
       _cancelToken = cancelToken ?? CancelToken(),
       _random = random ?? Random.secure(),
       _delay = delay ?? ((value) => Future<void>.delayed(value)),
       // ignore: prefer_initializing_formals
       _onRetryPending = onRetryPending;

  final http.Client _fallback;
  final http.Client? _androidClient;
  final CancelToken _cancelToken;
  final Random _random;
  final Future<void> Function(Duration) _delay;
  final void Function(int attempt, Duration delay)? _onRetryPending;
  final Completer<void> _closed = Completer<void>();
  var _isClosed = false;

  @override
  void close() {
    if (_isClosed) return;
    _isClosed = true;
    if (!_closed.isCompleted) _closed.complete();
    _fallback.close();
    _androidClient?.close();
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    _checkActive(request.url);
    final official = isOpenCodeFreeApiRequest(request.method, request.url);
    final transport = official ? (_androidClient ?? _fallback) : _fallback;
    final chat = official && request.method == 'POST';
    if (!chat) {
      final response = await _awaitOperation(
        transport.send(request),
        request.url,
        discardLate: _discardResponse,
      );
      await _checkResponseActive(response, request.url);
      return response;
    }

    // Buffer once, then create a fresh request for every transport dispatch.
    final bodyBytes = await request.finalize().toBytes();
    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      _checkActive(request.url);
      if (attempt > 1) {
        await ModelRequestAttempts.additionalAttempt();
        _checkActive(request.url);
      }
      final response = await _awaitOperation(
        transport.send(_cloneChat(request, bodyBytes)),
        request.url,
        discardLate: _discardResponse,
      );
      await _checkResponseActive(response, request.url);
      if (response.statusCode != 403 && response.statusCode != 429) {
        return response;
      }
      if (response.statusCode == 403) {
        _forgetSession(request);
        return response;
      }

      final rejection = _RejectedBody(response);
      final bool overloaded;
      try {
        overloaded = await _awaitOperation(rejection.decision, request.url);
        _checkActive(request.url);
      } catch (_) {
        await rejection.cancel();
        rethrow;
      }
      if (!overloaded) {
        _forgetSession(request);
        return rejection.retain();
      }
      if (attempt == _maxAttempts) {
        RequestLogger.logLine(
          '[OpenCode] overload replay exhausted after $_maxAttempts attempts',
        );
        return rejection.retain();
      }

      await _awaitOperation(rejection.cancel(), request.url);
      _checkActive(request.url);
      final delay = Duration(
        milliseconds: _baseDelays[attempt - 1],
        microseconds: (_random.nextDouble() * 250000).floor(),
      );
      _onRetryPending?.call(attempt, delay);
      RequestLogger.logLine(
        '[OpenCode] overloaded; replay ${attempt + 1}/$_maxAttempts '
        'after ${delay.inMilliseconds}ms',
      );
      await _awaitOperation(_delay(delay), request.url);
    }
    throw StateError('unreachable');
  }

  http.Request _cloneChat(http.BaseRequest source, List<int> bodyBytes) {
    return http.Request(source.method, source.url)
      ..headers.addAll(source.headers)
      ..bodyBytes = bodyBytes
      ..followRedirects = source.followRedirects
      ..maxRedirects = source.maxRedirects
      ..persistentConnection = source.persistentConnection;
  }

  Future<void> _checkResponseActive(
    http.StreamedResponse response,
    Uri url,
  ) async {
    try {
      _checkActive(url);
    } catch (_) {
      await _discardResponse(response);
      rethrow;
    }
  }

  void _checkActive(Uri url) {
    if (_isClosed) throw http.ClientException('OpenCode client is closed', url);
    final cancellation = _cancelToken.cancelError;
    if (cancellation != null) throw TransportClientException(cancellation, url);
  }

  Future<T> _awaitOperation<T>(
    Future<T> operation,
    Uri url, {
    Future<void> Function(T value)? discardLate,
  }) {
    final completer = Completer<T>();
    Completer<T>? pending = completer;
    final result = completer.future;

    operation.then<void>(
      (value) {
        final completion = pending;
        pending = null;
        if (completion == null) {
          if (discardLate != null) {
            unawaited(discardLate(value).catchError((_) {}));
          }
        } else {
          completion.complete(value);
        }
      },
      onError: (Object error, StackTrace stack) {
        final completion = pending;
        pending = null;
        if (completion != null) completion.completeError(error, stack);
      },
    );
    unawaited(
      _cancelToken.whenCancel.then((error) {
        final completion = pending;
        pending = null;
        if (completion != null) {
          completion.completeError(
            TransportClientException(error, url),
            StackTrace.current,
          );
        }
      }),
    );
    unawaited(
      _closed.future.then((_) {
        final completion = pending;
        pending = null;
        if (completion != null) {
          completion.completeError(
            http.ClientException('OpenCode client is closed', url),
            StackTrace.current,
          );
        }
      }),
    );
    return result;
  }

  void _forgetSession(http.BaseRequest request) {
    for (final entry in request.headers.entries) {
      if (entry.key.toLowerCase() == 'x-opencode-session') {
        openCodeFreeSessions.forget(entry.value);
        return;
      }
    }
  }
}

Future<void> _discardResponse(http.StreamedResponse response) async {
  final subscription = response.stream.listen((_) {}, onError: (_) {});
  await subscription.cancel();
}

/// Buffers only the consumed prefix for a retained rejection. The original
/// subscription is paused at the decision and resumed by the returned stream.
final class _RejectedBody {
  _RejectedBody(this._response) {
    _controller = StreamController<List<int>>(
      sync: true,
      onListen: () {
        if (_retained) _subscription?.resume();
      },
      onPause: () => _subscription?.pause(),
      onResume: () {
        if (_retained) _subscription?.resume();
      },
      onCancel: () {
        _discarded = true;
        return _subscription?.cancel();
      },
    );
    _subscription = _response.stream.listen(
      _onData,
      onError: _onError,
      onDone: () {
        if (!_decision.isCompleted) _decision.complete(false);
        unawaited(_controller.close());
      },
      cancelOnError: false,
    );
    if (_pauseRequested) _subscription?.pause();
  }

  final http.StreamedResponse _response;
  final Completer<bool> _decision = Completer<bool>();
  late final StreamController<List<int>> _controller;
  StreamSubscription<List<int>>? _subscription;
  var _classified = 0;
  var _overloadMatched = 0;
  var _retained = false;
  var _discarded = false;
  var _pauseRequested = false;

  Future<bool> get decision => _decision.future;

  void _onData(List<int> chunk) {
    if (_discarded) return;
    if (_decision.isCompleted) {
      _controller.add(chunk);
      return;
    }
    final remaining = _classificationLimit - _classified;
    final take = min(remaining, chunk.length);
    if (take > 0) {
      for (var index = 0; index < take; index++) {
        var byte = chunk[index];
        if (byte >= 0x41 && byte <= 0x5a) byte += 0x20;
        while (_overloadMatched > 0 &&
            byte != _overloadMarker.codeUnitAt(_overloadMatched)) {
          _overloadMatched = _overloadFallback[_overloadMatched - 1];
        }
        if (byte == _overloadMarker.codeUnitAt(_overloadMatched)) {
          _overloadMatched++;
          if (_overloadMatched == _overloadMarker.length) break;
        }
      }
      _classified += take;
    }
    _controller.add(chunk);
    if (_overloadMatched == _overloadMarker.length) {
      _finishDecision(true);
    } else if (_classified >= _classificationLimit) {
      _finishDecision(false);
    }
  }

  void _onError(Object error, StackTrace stack) {
    if (_discarded) return;
    if (!_decision.isCompleted) _finishDecision(false);
    _controller.addError(error, stack);
  }

  void _finishDecision(bool overloaded) {
    if (_decision.isCompleted) return;
    _decision.complete(overloaded);
    _pauseRequested = true;
    _subscription?.pause();
  }

  http.StreamedResponse retain() {
    _retained = true;
    _pauseRequested = false;
    return http.StreamedResponse(
      _controller.stream,
      _response.statusCode,
      contentLength: _response.contentLength,
      request: _response.request,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      reasonPhrase: _response.reasonPhrase,
    );
  }

  Future<void> cancel() async {
    if (_discarded) return;
    _discarded = true;
    await _subscription?.cancel();
    unawaited(_controller.close());
  }
}
