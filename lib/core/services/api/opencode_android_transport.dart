import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart' show CancelToken, DioException;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../logging/log_redactor.dart';
import '../network/dio_http_client.dart'
    show HttpLogMode, NetworkProxyConfig, TransportClientException;
import '../network/media_http_log.dart';
import '../network/provider_http_exception.dart';
import '../network/request_logger.dart';

const String _channelName = 'kelivo/opencode_free';
const int _loggedBodyLimit = 4 * 1024 * 1024;

final Expando<_OpenCodeTransportRouter> _routers = Expando(
  'OpenCode transport routers',
);
int _nextAttemptId = 0;

/// Number of requests currently owned by the native bridge for [messenger].
///
/// Exposed for bridge tests so handler replacement and owner cleanup can be
/// asserted without reaching into private maps.
int openCodeTransportActiveRequestCount(BinaryMessenger messenger) =>
    _routers[messenger]?.activeCount ?? 0;

_OpenCodeTransportRouter _routerFor(BinaryMessenger messenger) {
  final existing = _routers[messenger];
  if (existing != null) return existing;
  final router = _OpenCodeTransportRouter(messenger);
  _routers[messenger] = router;
  return router;
}

class OpenCodeAndroidClient extends http.BaseClient {
  OpenCodeAndroidClient({
    CancelToken? cancelToken,
    Duration? timeout,
    NetworkProxyConfig? proxy,
    this.logMode = HttpLogMode.standard,
    this.onRequestDispatched,
    BinaryMessenger? messenger,
  }) : _cancelToken = cancelToken ?? CancelToken(),
       // ignore: prefer_initializing_formals
       _timeout = timeout,
       // ignore: prefer_initializing_formals
       _proxy = proxy,
       _router = _routerFor(
         messenger ?? ServicesBinding.instance.defaultBinaryMessenger,
       );

  final CancelToken _cancelToken;
  final Duration? _timeout;
  final NetworkProxyConfig? _proxy;
  final HttpLogMode logMode;
  final void Function(http.BaseRequest)? onRequestDispatched;
  final _OpenCodeTransportRouter _router;
  final Set<_OpenCodeRequest> _owned = <_OpenCodeRequest>{};
  bool _closed = false;

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    for (final request in List<_OpenCodeRequest>.of(_owned)) {
      request.cancelFromClientClose();
    }
    _owned.clear();
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final reqId = RequestLogger.nextRequestId();
    final uri = request.url;
    final method = request.method.toUpperCase();
    final media = logMode == HttpLogMode.media;
    final logged = logMode != HttpLogMode.disabled && RequestLogger.enabled;
    String headerText(Map<String, String> headers) =>
        RequestLogger.encodeObject(
          media
              ? MediaHttpLog.headers(headers)
              : LogRedactor.redactHeaders(headers),
        );
    String errorText(Object error) => media
        ? MediaHttpLog.text(error.toString())
        : LogRedactor.redactText(error.toString());

    if (logged) {
      if (media) MediaHttpLog.started(request, reqId);
      final address = media
          ? MediaHttpLog.url(uri)
          : LogRedactor.redactUrl(uri.toString());
      RequestLogger.logLine('[REQ $reqId] $method $address');
    }

    final Uint8List bodyBytes;
    try {
      bodyBytes = await request.finalize().toBytes();
    } catch (error) {
      if (logged) {
        RequestLogger.logLine(
          '[RES $reqId] error=${RequestLogger.escape(errorText(error))}',
        );
      }
      rethrow;
    }

    final reqHeaders = Map<String, String>.from(request.headers);
    if (!reqHeaders.keys.any((key) => key.toLowerCase() == 'user-agent')) {
      reqHeaders['User-Agent'] = 'Kelivo';
    }
    if (bodyBytes.isNotEmpty) {
      reqHeaders['content-length'] = bodyBytes.length.toString();
    }

    if (logged && RequestLogger.enabled) {
      if (reqHeaders.isNotEmpty) {
        RequestLogger.logLine('[REQ $reqId] headers=${headerText(reqHeaders)}');
      }
      if (media && bodyBytes.isNotEmpty) {
        final description = MediaHttpLog.requestBody(
          request,
          bodyBytes,
          request.headers['content-type'],
        );
        RequestLogger.logLine(
          '[REQ $reqId] body=${RequestLogger.escape(description)}',
        );
      } else if (bodyBytes.length > _loggedBodyLimit) {
        RequestLogger.logLine(
          '[REQ $reqId] body=<${bodyBytes.length} bytes, not logged>',
        );
      } else if (bodyBytes.isNotEmpty) {
        final decoded = RequestLogger.safeDecodeUtf8(bodyBytes);
        final bodyText = decoded.isNotEmpty
            ? LogRedactor.redactBody(RequestLogger.elidePayloads(decoded))
            : 'base64:${base64Encode(bodyBytes)}';
        RequestLogger.logLine(
          '[REQ $reqId] body=${RequestLogger.escape(bodyText)}',
        );
      }
    }

    if (_closed) {
      throw http.ClientException('OpenCode client is closed', uri);
    }
    if (_cancelToken.isCancelled) {
      throw TransportClientException(_cancelToken.cancelError!, uri);
    }

    final id = 'opencode-${++_nextAttemptId}';
    final proxy = _proxy;
    final proxyArgs = proxy != null && proxy.isValid
        ? <String, Object?>{
            'type': proxy.type,
            'host': proxy.host,
            'port': proxy.port,
            'username': proxy.username,
            'password': proxy.password,
          }
        : null;
    final state = _OpenCodeRequest(
      client: this,
      router: _router,
      id: id,
      request: request,
      reqId: reqId,
      logged: logged,
      media: media,
      startArgs: <String, Object?>{
        'id': id,
        'url': uri.toString(),
        'method': method,
        'headers': reqHeaders,
        'body': bodyBytes,
        'proxy': proxyArgs,
        'timeoutMs': _timeout?.inMilliseconds ?? 0,
      },
    );

    _owned.add(state);
    _router.register(state);
    final weakState = WeakReference(state);
    _cancelToken.whenCancel.then((error) {
      weakState.target?.cancelFromToken(error);
    });
    state.start();
    return state.response;
  }
}

class _OpenCodeTransportRouter {
  _OpenCodeTransportRouter(BinaryMessenger messenger)
    : _channel = MethodChannel(
        _channelName,
        const StandardMethodCodec(),
        messenger,
      ) {
    _channel.setMethodCallHandler(_handleEvent);
  }

  final MethodChannel _channel;
  final Map<String, _OpenCodeRequest> _active = <String, _OpenCodeRequest>{};

  int get activeCount => _active.length;

  void register(_OpenCodeRequest request) {
    _active[request.id] = request;
  }

  void unregister(_OpenCodeRequest request) {
    if (identical(_active[request.id], request)) {
      _active.remove(request.id);
    }
  }

  Future<Object?> start(Map<String, Object?> arguments) =>
      _channel.invokeMethod<Object?>('start', arguments);

  void cancel(String id) {
    unawaited(
      _channel
          .invokeMethod<Object?>('cancel', <String, Object?>{'id': id})
          .then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    );
  }

  Future<void> acknowledge(String id, int sequence) async {
    await _channel.invokeMethod<Object?>('ack', <String, Object?>{
      'id': id,
      'sequence': sequence,
    });
  }

  Future<Object?> _handleEvent(MethodCall call) async {
    final raw = call.arguments;
    if (raw is! Map) return null;
    final arguments = Map<Object?, Object?>.from(raw);
    final id = arguments['id'];
    if (id is! String) return null;
    final request = _active[id];
    if (request == null) return null;

    switch (call.method) {
      case 'dispatched':
        request.onDispatched();
      case 'headers':
        request.onHeaders(arguments);
      case 'body':
        request.onBody(arguments);
      case 'end':
        request.onEnd();
      case 'error':
        request.onError(arguments);
      default:
        return null;
    }
    return null;
  }
}

class _PendingChunk {
  const _PendingChunk(this.sequence, this.bytes);

  final int sequence;
  final Uint8List bytes;
}

class _BodyTerminal {
  const _BodyTerminal.done() : error = null, stackTrace = null;
  const _BodyTerminal.error(this.error, this.stackTrace);

  final Object? error;
  final StackTrace? stackTrace;
}

class _OpenCodeRequest {
  _OpenCodeRequest({
    required this.client,
    required this.router,
    required this.id,
    required this.request,
    required this.reqId,
    required this.logged,
    required this.media,
    required this.startArgs,
  }) : uri = request.url;

  final OpenCodeAndroidClient client;
  final _OpenCodeTransportRouter router;
  final String id;
  final http.BaseRequest request;
  final Uri uri;
  final int reqId;
  final bool logged;
  final bool media;
  final Map<String, Object?> startArgs;
  final Completer<http.StreamedResponse> _response =
      Completer<http.StreamedResponse>();
  late final StreamController<List<int>> _bodyController =
      StreamController<List<int>>(
        sync: true,
        onListen: _onListen,
        onPause: _onPause,
        onResume: _onResume,
        onCancel: _onCancel,
      );

  Future<http.StreamedResponse> get response => _response.future;

  bool _released = false;
  bool _startAcknowledged = false;
  bool _repeatCancelOnAck = false;
  bool _dispatched = false;
  bool _headersReceived = false;
  bool _bodyClosed = false;
  bool _bodyListening = false;
  bool _bodyPaused = false;
  bool _flushScheduled = false;

  int? _statusCode;
  String? _reasonPhrase;
  Map<String, String> _headers = const <String, String>{};
  int? _contentLength;
  int _expectedSequence = 0;
  int? _awaitingAckSequence;
  _PendingChunk? _pendingChunk;
  _BodyTerminal? _pendingTerminal;

  ByteConversionSink? _chunkDecoder;
  MediaResponseLog? _mediaBody;
  bool _logFinished = false;

  bool get _canLog => logged && RequestLogger.enabled;

  void start() {
    unawaited(_runStart());
  }

  Future<void> _runStart() async {
    try {
      final result = await router.start(startArgs);
      _onStartSuccess(result);
    } catch (error, stackTrace) {
      _onStartFailure(error, stackTrace);
    }
  }

  void _onStartSuccess(Object? result) {
    _startAcknowledged = true;
    final returnedId = result is Map ? result['id'] : null;
    if (returnedId != id) {
      if (_repeatCancelOnAck) {
        _repeatCancelOnAck = false;
        router.cancel(id);
      }
      if (!_released) {
        _failLocal(
          'invalid start acknowledgement',
          cancelNative: true,
          logCause: StateError('Unexpected start reply'),
        );
      }
      return;
    }
    if (_repeatCancelOnAck) {
      _repeatCancelOnAck = false;
      router.cancel(id);
    }
  }

  void _onStartFailure(Object error, StackTrace stackTrace) {
    _startAcknowledged = true;
    _repeatCancelOnAck = false;
    if (_released) return;
    final code = switch (error) {
      PlatformException(:final code) => LogRedactor.redactText(code),
      MissingPluginException() => 'missing_plugin',
      _ => error.runtimeType.toString(),
    };
    final safe = code.length > 80 ? code.substring(0, 80) : code;
    final failure = http.ClientException(
      'OpenCode transport start failed ($safe)',
      uri,
    );
    _finishLog(complete: false);
    _logError(failure);
    _release(sendCancel: false);
    if (!_response.isCompleted) {
      _response.completeError(failure, stackTrace);
    }
    unawaited(_bodyController.close());
  }

  void onDispatched() {
    if (_released || _dispatched) return;
    _dispatched = true;
    try {
      client.onRequestDispatched?.call(request);
    } catch (error, stackTrace) {
      _failLocal(
        'request dispatch callback failed',
        cancelNative: true,
        logCause: error,
        stackTrace: stackTrace,
      );
    }
  }

  void onHeaders(Map<Object?, Object?> arguments) {
    if (_released || _headersReceived) return;
    final rawStatus = arguments['statusCode'];
    final rawReason = arguments['reasonPhrase'];
    final rawHeaders = arguments['headers'];
    final rawLength = arguments['contentLength'];
    if (rawStatus is! int ||
        (rawReason != null && rawReason is! String) ||
        rawHeaders is! Map ||
        (rawLength != null && rawLength is! int)) {
      _failLocal('invalid headers event', cancelNative: true);
      return;
    }
    final headers = <String, String>{};
    for (final entry in rawHeaders.entries) {
      if (entry.key is! String || entry.value is! String) {
        _failLocal('invalid headers event', cancelNative: true);
        return;
      }
      headers[entry.key as String] = entry.value as String;
    }

    _headersReceived = true;
    _statusCode = rawStatus;
    _reasonPhrase = rawReason as String?;
    _headers = Map<String, String>.from(headers);
    _contentLength = rawLength as int?;
    if (_canLog) {
      RequestLogger.logLine('[RES $reqId] status=$rawStatus');
      if (_headers.isNotEmpty) {
        RequestLogger.logLine(
          '[RES $reqId] headers=${RequestLogger.encodeObject(media ? MediaHttpLog.headers(_headers) : LogRedactor.redactHeaders(_headers))}',
        );
      }
    }
    if (_canLog && !media && RequestLogger.saveOutput) {
      _chunkDecoder = const Utf8Decoder(
        allowMalformed: true,
      ).startChunkedConversion(_ResponseChunkLogSink(reqId));
    }
    if (_canLog && media && RequestLogger.saveOutput) {
      _mediaBody = MediaResponseLog(
        _headers.entries
            .where((entry) => entry.key.toLowerCase() == 'content-type')
            .firstOrNull
            ?.value,
        _contentLength,
      );
    }
    if (!_response.isCompleted) {
      _response.complete(
        http.StreamedResponse(
          http.ByteStream(_bodyController.stream),
          rawStatus,
          contentLength: _contentLength,
          request: request,
          headers: _headers,
          reasonPhrase: _reasonPhrase,
        ),
      );
    }
  }

  void onBody(Map<Object?, Object?> arguments) {
    if (_released || !_headersReceived) {
      if (!_released) _failLocal('body before headers', cancelNative: true);
      return;
    }
    final rawSequence = arguments['sequence'];
    final rawBytes = arguments['bytes'];
    final bytes = _asBytes(rawBytes);
    if (rawSequence is! int || rawSequence < 0 || bytes == null) {
      _failLocal('invalid body event', cancelNative: true);
      return;
    }
    if (rawSequence < _expectedSequence) return;
    if (rawSequence > _expectedSequence) {
      _failLocal('body sequence gap', cancelNative: true);
      return;
    }
    if (_pendingChunk != null || _awaitingAckSequence != null) {
      _failLocal('out-of-order body chunk', cancelNative: true);
      return;
    }
    _expectedSequence = rawSequence + 1;
    _pendingChunk = _PendingChunk(rawSequence, bytes);
    _flushBody();
  }

  void onEnd() {
    if (_released) return;
    if (!_headersReceived) {
      _failLocal(
        'end before headers',
        cancelNative: false,
        wrapBodyError: false,
      );
      return;
    }
    _release(sendCancel: false);
    _pendingTerminal ??= const _BodyTerminal.done();
    _maybeFinishTerminal();
  }

  void onError(Map<Object?, Object?> arguments) {
    final rawCode = arguments['code'];
    final rawMessage = arguments['message'];
    if (rawCode is! String || rawMessage is! String) {
      if (!_released) {
        _failLocal('invalid error event', cancelNative: true);
      }
      return;
    }
    if (_released) return;
    final safeCode = LogRedactor.redactText(rawCode);
    final safeMessage = LogRedactor.redactText(rawMessage);
    final failure = http.ClientException(
      'OpenCode transport error ($safeCode)'
      '${safeMessage.isEmpty ? '' : ': $safeMessage'}',
      uri,
    );
    _logError(failure);
    _release(sendCancel: false);
    if (!_headersReceived) {
      _finishLog(complete: false);
      if (!_response.isCompleted) {
        _response.completeError(failure);
      }
      unawaited(_bodyController.close());
      return;
    }
    final bodyFailure = _wrapBodyError(failure);
    _pendingTerminal ??= _BodyTerminal.error(bodyFailure, null);
    _maybeFinishTerminal();
  }

  void cancelFromToken(DioException error) {
    if (_released) return;
    if (!_headersReceived) {
      _finishLog(complete: false);
      _logError(error);
      _release(sendCancel: true);
      final failure = TransportClientException(error, uri);
      if (!_response.isCompleted) {
        _response.completeError(failure, error.stackTrace);
      }
      unawaited(_bodyController.close());
      return;
    }
    _cancelActiveBody(error, error.stackTrace);
  }

  void cancelFromClientClose() {
    if (_released) return;
    final failure = http.ClientException('OpenCode client closed', uri);
    if (!_headersReceived) {
      _finishLog(complete: false);
      _logError(failure);
      _release(sendCancel: true);
      if (!_response.isCompleted) _response.completeError(failure);
      unawaited(_bodyController.close());
      return;
    }
    _cancelActiveBody(failure, null);
  }

  void _cancelActiveBody(Object error, StackTrace? stackTrace) {
    _logError(error);
    _pendingChunk = null;
    _awaitingAckSequence = null;
    _pendingTerminal = null;
    _flushBody();
    _release(sendCancel: true);
    _finishLog(complete: false, logDone: media);
    _finishBodyError(error, stackTrace);
  }

  void _onListen() {
    _bodyListening = true;
    _bodyPaused = false;
    _scheduleFlush();
  }

  void _onPause() {
    _bodyPaused = true;
  }

  void _onResume() {
    _bodyPaused = false;
    _scheduleFlush();
  }

  void _onCancel() {
    if (_bodyClosed) return;
    _bodyClosed = true;
    if (_released) return;
    _pendingChunk = null;
    _awaitingAckSequence = null;
    _pendingTerminal = null;
    _flushBody();
    _finishLog(complete: false, logDone: media);
    _logDoneOrCancelled();
    _release(sendCancel: true);
  }

  void _logDoneOrCancelled() {
    if (!_canLog) return;
    if (media) RequestLogger.logLine('[RES $reqId] done');
  }

  void _scheduleFlush() {
    if (_flushScheduled || _bodyClosed) return;
    _flushScheduled = true;
    scheduleMicrotask(() {
      _flushScheduled = false;
      _flushBody();
    });
  }

  void _flushBody() {
    if (_bodyClosed) return;
    if (_bodyListening && !_bodyPaused && _pendingChunk != null) {
      final chunk = _pendingChunk!;
      _pendingChunk = null;
      _deliverChunk(chunk);
    }
    _maybeAcknowledge();
    _maybeFinishTerminal();
  }

  void _deliverChunk(_PendingChunk chunk) {
    _logChunk(chunk.bytes);
    _awaitingAckSequence = chunk.sequence;
    if (_bodyClosed) return;
    _bodyController.add(chunk.bytes);
    _maybeAcknowledge();
  }

  void _maybeAcknowledge() {
    if (_released ||
        _bodyClosed ||
        !_bodyListening ||
        _bodyPaused ||
        _awaitingAckSequence == null) {
      return;
    }
    final sequence = _awaitingAckSequence!;
    _awaitingAckSequence = null;
    unawaited(
      router
          .acknowledge(id, sequence)
          .then<void>(
            (_) {},
            onError: (Object error, StackTrace stackTrace) {
              if (_released) return;
              _failLocal(
                'acknowledgement failed',
                cancelNative: true,
                logCause: error,
                stackTrace: stackTrace,
              );
            },
          ),
    );
  }

  void _maybeFinishTerminal() {
    final terminal = _pendingTerminal;
    if (terminal == null || _bodyClosed) return;
    if (_pendingChunk != null) {
      if (!(_bodyListening && !_bodyPaused)) return;
      _flushBody();
      return;
    }
    if (terminal.error == null) {
      _finishBodyDone();
    } else {
      _finishBodyError(terminal.error!, terminal.stackTrace);
    }
  }

  void _finishBodyDone() {
    if (_bodyClosed) return;
    _pendingTerminal = null;
    _bodyClosed = true;
    _finishLog(complete: true);
    if (_canLog) RequestLogger.logLine('[RES $reqId] done');
    unawaited(_bodyController.close());
  }

  void _finishBodyError(Object error, StackTrace? stackTrace) {
    if (_bodyClosed) return;
    _pendingTerminal = null;
    _bodyClosed = true;
    _finishLog(complete: false);
    _bodyController.addError(error, stackTrace);
    unawaited(_bodyController.close());
  }

  void _failLocal(
    String reason, {
    required bool cancelNative,
    Object? logCause,
    StackTrace? stackTrace,
    bool wrapBodyError = true,
  }) {
    if (_released) return;
    final failure = http.ClientException(
      'OpenCode transport protocol error: $reason',
      uri,
    );
    _logError(logCause ?? failure);
    _release(sendCancel: cancelNative);
    if (!_headersReceived) {
      _finishLog(complete: false);
      if (!_response.isCompleted) {
        _response.completeError(failure, stackTrace);
      }
      unawaited(_bodyController.close());
      return;
    }
    _pendingChunk = null;
    _awaitingAckSequence = null;
    _pendingTerminal = null;
    _flushBody();
    _finishBodyError(
      wrapBodyError ? _wrapBodyError(failure) : failure,
      stackTrace,
    );
  }

  void _release({required bool sendCancel}) {
    if (_released) return;
    _released = true;
    router.unregister(this);
    client._owned.remove(this);
    if (!sendCancel) return;
    router.cancel(id);
    if (!_startAcknowledged) _repeatCancelOnAck = true;
  }

  Object _wrapBodyError(Object error) {
    final status = _statusCode;
    if (status != null && (status < 200 || status >= 300)) {
      return ProviderHttpException.bodyReadFailure(status, _headers, error);
    }
    return error;
  }

  void _logError(Object error) {
    if (!_canLog) return;
    final text = media
        ? MediaHttpLog.text(error.toString())
        : LogRedactor.redactText(error.toString());
    RequestLogger.logLine('[RES $reqId] error=${RequestLogger.escape(text)}');
  }

  void _logChunk(Uint8List bytes) {
    if (!_canLog || _bodyClosed) return;
    final mediaBody = _mediaBody;
    if (mediaBody != null) {
      final shouldKeep = RequestLogger.saveOutput || (_statusCode ?? 0) >= 400;
      if (shouldKeep) {
        mediaBody.add(bytes);
      } else {
        _mediaBody = null;
      }
    }
    _chunkDecoder?.add(bytes);
  }

  void _finishLog({required bool complete, bool logDone = false}) {
    if (_logFinished) return;
    _logFinished = true;
    final mediaBody = _mediaBody;
    _mediaBody = null;
    if (mediaBody != null &&
        _canLog &&
        (RequestLogger.saveOutput || (_statusCode ?? 0) >= 400)) {
      final summary = mediaBody.finish(complete: complete);
      if (summary != null) {
        RequestLogger.logLine(
          '[RES $reqId] body=${RequestLogger.escape(summary)}',
        );
      }
    }
    final decoder = _chunkDecoder;
    _chunkDecoder = null;
    try {
      decoder?.close();
    } catch (_) {}
    if (logDone && _canLog) RequestLogger.logLine('[RES $reqId] done');
  }
}

Uint8List? _asBytes(Object? value) {
  if (value is Uint8List) return value;
  if (value is ByteData) {
    return value.buffer.asUint8List(value.offsetInBytes, value.lengthInBytes);
  }
  if (value is List<int>) return Uint8List.fromList(value);
  return null;
}

class _ResponseChunkLogSink implements Sink<String> {
  _ResponseChunkLogSink(this.reqId);

  final int reqId;

  @override
  void add(String text) {
    if (text.isEmpty) return;
    RequestLogger.logLine(
      '[RES $reqId] chunk=${RequestLogger.escape(LogRedactor.redactBody(RequestLogger.elidePayloads(text)))}',
    );
  }

  @override
  void close() {}
}
