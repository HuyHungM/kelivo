import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/api/generation/model_request_attempts.dart';
import 'package:Kelivo/core/services/api/opencode_free.dart';
import 'package:Kelivo/core/services/api/request_timeout.dart';
import 'package:Kelivo/core/services/network/dio_http_client.dart';
import 'package:Kelivo/core/services/network/opencode_free_client.dart';
import 'package:Kelivo/core/services/network/provider_http_client.dart';
import 'package:Kelivo/core/services/network/provider_http_exception.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

const _cap = 64 * 1024;
const _nativeSession = 'ses_0123456789abABCDEFGHIJKLMN';
final _chatUri = Uri.parse('https://opencode.ai/inference/v1/chat/completions');

class _ZeroRandom implements Random {
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => 0;
}

class _ScriptedClient extends http.BaseClient {
  _ScriptedClient({
    List<http.StreamedResponse> responses = const [],
    this.handler,
    this.onDispatch,
  }) : _responses = Queue<http.StreamedResponse>.of(responses);

  final Queue<http.StreamedResponse> _responses;
  final FutureOr<http.StreamedResponse> Function(
    http.BaseRequest request,
    int attempt,
  )?
  handler;
  final void Function()? onDispatch;
  final sentBodies = <List<int>>[];
  final sentHeaders = <Map<String, String>>[];
  var attempts = 0;
  var closeCount = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    attempts++;
    sentBodies.add(await request.finalize().toBytes());
    sentHeaders.add(Map<String, String>.of(request.headers));
    onDispatch?.call();
    final custom = handler;
    if (custom != null) return await custom(request, attempts);
    if (_responses.isEmpty) throw StateError('Unexpected attempt $attempts');
    return _responses.removeFirst();
  }

  @override
  void close() => closeCount++;
}

http.Request _chat({String body = '{"messages":[]}', String? session}) {
  final request = http.Request('POST', _chatUri)
    ..headers.addAll({
      'content-type': 'application/json',
      'x-test-header': 'unchanged',
      if (session != null) 'x-opencode-session': session,
    })
    ..body = body;
  return request;
}

http.StreamedResponse _response(
  int status,
  String body, {
  Map<String, String> headers = const {'x-test-response': 'unchanged'},
}) => _chunks(status, [utf8.encode(body)], headers: headers);

http.StreamedResponse _chunks(
  int status,
  List<List<int>> chunks, {
  Map<String, String> headers = const {'x-test-response': 'unchanged'},
}) => http.StreamedResponse(
  Stream<List<int>>.fromIterable(chunks),
  status,
  headers: headers,
  reasonPhrase: 'scripted',
);

OpenCodeFreeClient _client(
  _ScriptedClient fallback, {
  http.Client? android,
  CancelToken? token,
  Random? random,
  Future<void> Function(Duration)? delay,
  void Function(int, Duration)? onRetry,
}) => OpenCodeFreeClient(
  fallback,
  androidClient: android,
  cancelToken: token,
  random: random ?? _ZeroRandom(),
  delay: delay ?? (_) async {},
  onRetryPending: onRetry,
);

Future<void> _pump() async {
  for (var i = 0; i < 4; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Future<({List<int> bytes, Object? error})> _readWithError(
  Stream<List<int>> stream,
) {
  final done = Completer<({List<int> bytes, Object? error})>();
  final bytes = <int>[];
  Object? failure;
  stream.listen(
    bytes.addAll,
    onError: (Object error, StackTrace _) => failure = error,
    onDone: () => done.complete((bytes: bytes, error: failure)),
  );
  return done.future;
}

class _Loopback extends HttpOverrides {
  _Loopback(this.port);
  final int port;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _LocalClient(
    super.createHttpClient(context)..findProxy = (_) => 'DIRECT',
    port,
  );
}

class _LocalClient implements HttpClient {
  _LocalClient(this.inner, this.port);
  final HttpClient inner;
  final int port;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => inner.openUrl(
    method,
    url.replace(scheme: 'http', host: '127.0.0.1', port: port),
  );

  @override
  set connectionTimeout(Duration? value) => inner.connectionTimeout = value;
  @override
  set idleTimeout(Duration value) => inner.idleTimeout = value;
  @override
  void close({bool force = false}) => inner.close(force: force);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only structured OpenCode Free quota failures get the quota label', () {
    final free = ProviderConfig.defaultsFor('OpenCode Free');
    const body =
        '{"error":{"type":"FreeUsageLimitError","message":"Limit reached"}}';
    final error = ProviderHttpException(_response(429, body), body);
    expect(
      openCodeFreeQuotaMessage(free, error),
      'OpenCode Free (HTTP 429): Limit reached',
    );
    expect(
      openCodeFreeQuotaMessage(
        ProviderConfig.defaultsFor('OpenCode Zen'),
        error,
      ),
      isNull,
    );
    for (final other in [
      ProviderHttpException(_response(403, body), body),
      ProviderHttpException(_response(429, ''), '{"error":'),
      ProviderHttpException(
        _response(429, ''),
        '{"error":{"type":"overloaded","message":"busy"}}',
      ),
      ProviderHttpException.bodyReadFailure(429, const {}, body),
    ]) {
      expect(openCodeFreeQuotaMessage(free, other), isNull);
    }
  });

  test(
    'success after overload replays identical bytes, headers, and session',
    () async {
      final fallback = _ScriptedClient(
        responses: [
          _chunks(429, [utf8.encode('over'), utf8.encode('LOADED later')]),
          _response(200, 'data: ok\n\n'),
        ],
      );
      final delays = <Duration>[];
      final retries = <(int, Duration)>[];
      final client = _client(
        fallback,
        delay: (duration) async => delays.add(duration),
        onRetry: (attempt, duration) => retries.add((attempt, duration)),
      );
      addTearDown(client.close);
      final request = _chat(session: _nativeSession);

      final response = await client.send(request);

      expect(response.statusCode, 200);
      expect(await response.stream.toBytes(), utf8.encode('data: ok\n\n'));
      expect(fallback.attempts, 2);
      expect(
        fallback.sentBodies,
        everyElement(orderedEquals(fallback.sentBodies.first)),
      );
      expect(fallback.sentBodies.first, utf8.encode('{"messages":[]}'));
      for (final headers in fallback.sentHeaders) {
        expect(headers['x-test-header'], 'unchanged');
        expect(headers['x-opencode-session'], _nativeSession);
      }
      expect(delays.map((d) => d.inMilliseconds), [800]);
      expect(retries.map((r) => r.$1), [1]);
      expect(identical(retries.single.$2, delays.single), isTrue);
    },
  );

  test(
    'eight-attempt exhaustion owns the exact schedule and attempt budget',
    () async {
      var dispatches = 0;
      final fallback = _ScriptedClient(
        responses: List.generate(8, (_) => _response(429, 'overloaded')),
        onDispatch: () => dispatches++,
      );
      final delays = <Duration>[];
      final retries = <int>[];
      var additionalAttempts = 0;
      final client = _client(
        fallback,
        delay: (duration) async => delays.add(duration),
        onRetry: (attempt, _) => retries.add(attempt),
      );
      addTearDown(client.close);

      late http.StreamedResponse response;
      await ModelRequestAttempts.run(
        action: () async {
          response = await ModelRequestAttempts.wrap(client).send(_chat());
        },
        onAdditionalAttempt: () async => additionalAttempts++,
      );

      expect(response.statusCode, 429);
      expect(await response.stream.toBytes(), utf8.encode('overloaded'));
      expect(fallback.attempts, 8);
      expect(dispatches, 8);
      expect(additionalAttempts, 7);
      expect(retries, [1, 2, 3, 4, 5, 6, 7]);
      expect(delays.map((d) => d.inMilliseconds), [
        800,
        1600,
        2400,
        3200,
        4000,
        4000,
        4000,
      ]);
      expect(
        fallback.sentBodies,
        everyElement(orderedEquals(fallback.sentBodies.first)),
      );
    },
  );

  test('eighth overloaded response preserves its split remainder', () async {
    final fallback = _ScriptedClient(
      responses: [
        ...List.generate(7, (_) => _response(429, 'overloaded')),
        _chunks(429, [
          utf8.encode('over'),
          utf8.encode('loaded'),
          utf8.encode('-tail'),
        ]),
      ],
    );
    final client = _client(fallback);
    addTearDown(client.close);

    final response = await client.send(_chat());

    expect(response.statusCode, 429);
    expect(await response.stream.toBytes(), utf8.encode('overloaded-tail'));
    expect(fallback.attempts, 8);
  });

  test('eighth overloaded response preserves a later body error', () async {
    Stream<List<int>> broken() async* {
      yield utf8.encode('over');
      yield utf8.encode('loaded');
      yield utf8.encode('-tail');
      throw StateError('final body interrupted');
    }

    final fallback = _ScriptedClient(
      responses: [
        ...List.generate(7, (_) => _response(429, 'overloaded')),
        http.StreamedResponse(broken(), 429),
      ],
    );
    final client = _client(fallback);
    addTearDown(client.close);

    final response = await client.send(_chat());
    final result = await _readWithError(response.stream);

    expect(result.bytes, utf8.encode('overloaded-tail'));
    expect(result.error, isA<StateError>());
    expect(fallback.attempts, 8);
  });

  test('injected nonzero jitter stays below 250 milliseconds', () async {
    final fallback = _ScriptedClient(
      responses: [_response(429, 'overloaded'), _response(200, 'ok')],
    );
    final delays = <Duration>[];
    final client = _client(
      fallback,
      random: Random(7),
      delay: (duration) async => delays.add(duration),
    );
    addTearDown(client.close);

    final response = await client.send(_chat());

    expect(response.statusCode, 200);
    expect(delays.single.inMicroseconds, greaterThan(800000));
    expect(delays.single.inMicroseconds, lessThan(1050000));
  });

  test('native selection follows only the exact official route', () async {
    for (final route in [
      (method: 'POST', path: '/inference/v1/chat/completions', native: true),
      (method: 'GET', path: '/inference/v1/models', native: true),
      (method: 'GET', path: '/inference/v1/chat/completions', native: false),
      (method: 'POST', path: '/inference/v1/responses', native: false),
      (method: 'GET', path: '/uploads/file', native: false),
    ]) {
      final fallback = _ScriptedClient(responses: [_response(200, 'fallback')]);
      final android = _ScriptedClient(responses: [_response(200, 'native')]);
      final client = _client(fallback, android: android);
      final request = http.Request(
        route.method,
        Uri.parse('https://opencode.ai${route.path}'),
      );
      if (route.method == 'POST') request.body = '{}';

      final response = await client.send(request);
      expect(
        await response.stream.toBytes(),
        utf8.encode(route.native ? 'native' : 'fallback'),
      );
      expect(android.attempts, route.native ? 1 : 0, reason: route.path);
      expect(fallback.attempts, route.native ? 0 : 1, reason: route.path);
      client.close();
    }
  });

  test('native failure never falls back to ordinary transport', () async {
    final fallback = _ScriptedClient(responses: [_response(200, 'fallback')]);
    final android = _ScriptedClient(
      handler: (_, __) =>
          throw http.ClientException('native missing', _chatUri),
    );
    final client = _client(fallback, android: android);
    addTearDown(client.close);

    await expectLater(
      client.send(_chat()),
      throwsA(
        isA<http.ClientException>().having(
          (error) => error.message,
          'message',
          contains('native missing'),
        ),
      ),
    );
    expect(fallback.attempts, 0);
  });

  test('403, quota 429, 500, and non-chat GET are not replayed', () async {
    for (final status in [403, 429, 500]) {
      final body = status == 429 ? 'FreeUsageLimitError quota' : 'overloaded';
      final fallback = _ScriptedClient(responses: [_response(status, body)]);
      final client = _client(fallback);
      final response = await client.send(_chat());
      expect(response.statusCode, status);
      expect(response.headers, {'x-test-response': 'unchanged'});
      expect(await response.stream.toBytes(), utf8.encode(body));
      expect(fallback.attempts, 1);
      client.close();
    }

    final fallback = _ScriptedClient(responses: [_response(429, 'overloaded')]);
    final client = _client(fallback);
    final response = await client.send(http.Request('GET', _chatUri));
    expect(response.statusCode, 429);
    expect(await response.stream.toBytes(), utf8.encode('overloaded'));
    expect(fallback.attempts, 1);
    client.close();
  });

  test(
    'non-overload rejection evicts only matching app-owned sessions',
    () async {
      final key = 'task-8-${DateTime.now().microsecondsSinceEpoch}';
      final owned = openCodeFreeSessions.resolve(conversationId: key);
      final rejected = _ScriptedClient(
        responses: [_response(403, 'forbidden')],
      );
      final rejectingClient = _client(rejected);
      final response = await rejectingClient.send(_chat(session: owned));
      expect(await response.stream.toBytes(), utf8.encode('forbidden'));
      expect(openCodeFreeSessions.forget(owned), isFalse);
      rejectingClient.close();

      final native = _ScriptedClient(
        responses: [_response(429, 'FreeUsageLimitError quota')],
      );
      final nativeClient = _client(native);
      final nativeResponse = await nativeClient.send(
        _chat(session: _nativeSession),
      );
      expect(
        utf8.decode(await nativeResponse.stream.toBytes()),
        contains('quota'),
      );
      expect(
        openCodeFreeSessions.resolve(
          conversationId: '$key-native',
          suppliedSession: _nativeSession,
        ),
        _nativeSession,
      );
      expect(openCodeFreeSessions.forget(_nativeSession), isFalse);
      nativeClient.close();
    },
  );

  test(
    'overloaded split across chunks and ending at the cap retries',
    () async {
      final keyword = utf8.encode('overloaded');
      final padding = List<int>.filled(_cap - keyword.length, 120);
      final fallback = _ScriptedClient(
        responses: [
          _chunks(429, [padding, utf8.encode('over'), utf8.encode('loaded')]),
          _response(200, 'ok'),
        ],
      );
      final client = _client(fallback);
      addTearDown(client.close);

      final response = await client.send(_chat());

      expect(response.statusCode, 200);
      expect(fallback.attempts, 2);
    },
  );

  test('one-byte mixed-case overload ending at the cap retries', () async {
    final body = utf8.encode('${'x' * (_cap - 10)}OvErLoAdEd');
    final fallback = _ScriptedClient(
      responses: [
        _chunks(429, [
          for (final byte in body) [byte],
        ]),
        _response(200, 'ok'),
      ],
    );
    final client = _client(fallback);
    addTearDown(client.close);
    final stopwatch = Stopwatch()..start();

    final response = await client
        .send(_chat())
        .timeout(const Duration(seconds: 5));

    expect(response.statusCode, 200);
    expect(await response.stream.toBytes(), utf8.encode('ok'));
    expect(fallback.attempts, 2);
    expect(
      stopwatch.elapsed,
      lessThan(const Duration(seconds: 5)),
      reason: 'classification must not rescan the accumulated prefix',
    );
  });

  test('one-byte cap preserves every byte and a later error', () async {
    final body = List<int>.generate(_cap, (index) => index % 251);
    final failure = StateError('after cap');
    Stream<List<int>> fragmented() async* {
      for (final byte in body) {
        yield [byte];
      }
      throw failure;
    }

    final fallback = _ScriptedClient(
      responses: [http.StreamedResponse(fragmented(), 429)],
    );
    final client = _client(fallback);
    addTearDown(client.close);
    final stopwatch = Stopwatch()..start();

    final response = await client
        .send(_chat())
        .timeout(const Duration(seconds: 5));
    final result = await _readWithError(
      response.stream,
    ).timeout(const Duration(seconds: 5));

    expect(result.bytes, orderedEquals(body));
    expect(result.error, same(failure));
    expect(fallback.attempts, 1);
    expect(
      stopwatch.elapsed,
      lessThan(const Duration(seconds: 5)),
      reason: 'classification must not rescan the accumulated prefix',
    );
  });

  test(
    'keyword beyond the cap returns identical bytes without retry',
    () async {
      final body = utf8.encode('${'x' * (_cap - 9)}overloaded');
      final fallback = _ScriptedClient(
        responses: [
          _chunks(429, [body]),
        ],
      );
      final client = _client(fallback);
      addTearDown(client.close);

      final response = await client.send(_chat());

      expect(response.statusCode, 429);
      expect(response.headers, {'x-test-response': 'unchanged'});
      expect(await response.stream.toBytes(), orderedEquals(body));
      expect(fallback.attempts, 1);
    },
  );

  test(
    'a single oversized chunk preserves bytes and does not classify beyond cap',
    () async {
      final body = utf8.encode('${'x' * (_cap + 25)}overloaded');
      final fallback = _ScriptedClient(
        responses: [
          _chunks(429, [body]),
        ],
      );
      final client = _client(fallback);
      addTearDown(client.close);

      final response = await client.send(_chat());

      expect(await response.stream.toBytes(), orderedEquals(body));
      expect(fallback.attempts, 1);
    },
  );

  test(
    'cap classification returns immediately with a nonterminating remainder',
    () async {
      var sourceCancelled = false;
      final source = StreamController<List<int>>(
        onCancel: () => sourceCancelled = true,
      );
      final chunk = List<int>.filled(_cap, 120);
      final fallback = _ScriptedClient(
        responses: [http.StreamedResponse(source.stream, 429)],
      );
      final client = _client(fallback);
      addTearDown(client.close);
      source.add(chunk);

      final response = await client
          .send(_chat())
          .timeout(const Duration(seconds: 1));

      expect(response.statusCode, 429);
      expect(fallback.attempts, 1);
      expect(await response.stream.first, orderedEquals(chunk));
      await _pump();
      expect(sourceCancelled, isTrue);
    },
  );

  test(
    'an overloaded discarded body is cancelled before the next dispatch',
    () async {
      final cancelled = Completer<void>();
      var cancelledBeforeSecond = false;
      late StreamController<List<int>> source;
      final fallback = _ScriptedClient(
        handler: (_, attempt) {
          if (attempt == 2) {
            cancelledBeforeSecond = cancelled.isCompleted;
            return _response(200, 'ok');
          }
          source = StreamController<List<int>>(onCancel: cancelled.complete);
          source.add(utf8.encode('overloaded'));
          return http.StreamedResponse(source.stream, 429);
        },
      );
      final client = _client(fallback);
      addTearDown(client.close);

      final response = await client.send(_chat());

      expect(response.statusCode, 200);
      expect(cancelledBeforeSecond, isTrue);
      expect(fallback.attempts, 2);
    },
  );

  test(
    'an inconclusive stream error preserves prefix bytes and the error',
    () async {
      Stream<List<int>> broken() async* {
        yield utf8.encode('prefix-');
        yield utf8.encode('still-inconclusive');
        throw StateError('body interrupted');
      }

      final fallback = _ScriptedClient(
        responses: [http.StreamedResponse(broken(), 429)],
      );
      final client = _client(fallback);
      addTearDown(client.close);

      final response = await client.send(_chat());
      final result = await _readWithError(response.stream);

      expect(result.bytes, utf8.encode('prefix-still-inconclusive'));
      expect(result.error, isA<StateError>());
      expect(fallback.attempts, 1);
    },
  );

  test('successful SSE is returned without pre-reading', () async {
    var listened = false;
    final source = StreamController<List<int>>(onListen: () => listened = true);
    final response = http.StreamedResponse(source.stream, 200);
    final fallback = _ScriptedClient(responses: [response]);
    final client = _client(fallback);
    addTearDown(client.close);

    final returned = await client.send(_chat());

    expect(identical(returned, response), isTrue);
    expect(listened, isFalse);
    expect(fallback.attempts, 1);
    final subscription = returned.stream.listen((_) {});
    await subscription.cancel();
    await source.close();
  });

  for (final interruption in ['cancel', 'deadline', 'close']) {
    test(
      '$interruption interrupts an in-flight send without another attempt',
      () async {
        final token = CancelToken();
        final pendingResponse = Completer<http.StreamedResponse>();
        final fallback = _ScriptedClient(
          handler: (_, __) => pendingResponse.future,
        );
        final client = _client(fallback, token: token);
        final pending = client.send(_chat());
        await _pump();

        _interrupt(interruption, client, token);

        await expectLater(pending, throwsA(isA<http.ClientException>()));
        expect(fallback.attempts, 1);
        expect(token.isCancelled, interruption != 'close');
        pendingResponse.complete(_response(200, 'late'));
      },
    );

    test(
      '$interruption interrupts body classification and releases the body',
      () async {
        final token = CancelToken();
        var sourceCancelled = false;
        final source = StreamController<List<int>>(
          onCancel: () => sourceCancelled = true,
        );
        final fallback = _ScriptedClient(
          responses: [http.StreamedResponse(source.stream, 429)],
        );
        final client = _client(fallback, token: token);
        source.add(utf8.encode('inconclusive'));
        final pending = client.send(_chat());
        await _pump();

        _interrupt(interruption, client, token);

        await expectLater(pending, throwsA(isA<http.ClientException>()));
        await _pump();
        expect(sourceCancelled, isTrue);
        expect(fallback.attempts, 1);
      },
    );

    test(
      '$interruption interrupts backoff and prevents the next attempt',
      () async {
        final token = CancelToken();
        final waiting = Completer<void>();
        final fallback = _ScriptedClient(
          responses: [
            _response(429, 'overloaded'),
            _response(200, 'unexpected'),
          ],
        );
        final client = _client(
          fallback,
          token: token,
          delay: (_) => waiting.future,
        );
        final pending = client.send(_chat());
        await _pump();

        _interrupt(interruption, client, token);

        await expectLater(pending, throwsA(isA<http.ClientException>()));
        expect(fallback.attempts, 1);
        expect(token.isCancelled, interruption != 'close');
      },
    );
  }

  test(
    'close owns both transports but does not cancel a shared token',
    () async {
      final token = CancelToken();
      final firstFallback = _ScriptedClient();
      final firstAndroid = _ScriptedClient();
      final first = _client(firstFallback, android: firstAndroid, token: token);

      first.close();

      expect(firstFallback.closeCount, 1);
      expect(firstAndroid.closeCount, 1);
      expect(token.isCancelled, isFalse);
      final secondFallback = _ScriptedClient(responses: [_response(200, 'ok')]);
      final second = _client(secondFallback, token: token);
      final response = await second.send(_chat());
      expect(response.statusCode, 200);
      expect(secondFallback.attempts, 1);
      second.close();
    },
  );

  group('provider factory', () {
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('kelivo/opencode_free'),
            null,
          );
    });

    test('strict Android proxy parsing does not change other selections', () {
      final openCode = ProviderConfig.defaultsFor('OpenCode Free').copyWith(
        proxyEnabled: true,
        proxyType: 'http',
        proxyHost: '127.0.0.1',
        proxyPort: 'invalid',
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(() => providerHttpClient(openCode), throwsFormatException);

      final ordinary = openCode.copyWith(id: 'Custom', name: 'Custom');
      final ordinaryClient = providerHttpClient(ordinary);
      expect(ordinaryClient, isA<DioHttpClient>());
      ordinaryClient.close();

      // Host selection does not bypass OpenCode's Android-backed retry wrapper.
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      final openCodeClient = providerHttpClient(
        openCode.copyWith(proxyPort: '8080'),
      );
      expect(openCodeClient, isA<OpenCodeFreeClient>());
      openCodeClient.close();
    });

    test(
      'invalid enabled Android proxies never start a direct request',
      () async {
        var nativeStarts = 0;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('kelivo/opencode_free'),
              (call) async {
                if (call.method == 'start') {
                  nativeStarts++;
                  throw PlatformException(code: 'unexpected_direct_request');
                }
                return null;
              },
            );
        debugDefaultTargetPlatformOverride = TargetPlatform.android;

        for (final invalid in [
          (host: ' ', port: '8080'),
          (host: '127.0.0.1', port: ' '),
          (host: '127.0.0.1', port: '0'),
          (host: '127.0.0.1', port: '-1'),
        ]) {
          final config = ProviderConfig.defaultsFor('OpenCode Free').copyWith(
            proxyEnabled: true,
            proxyType: 'http',
            proxyHost: invalid.host,
            proxyPort: invalid.port,
          );
          await expectLater(
            () async {
              final client = providerHttpClient(config);
              addTearDown(client.close);
              await client.send(_chat());
            }(),
            throwsFormatException,
            reason: 'proxy ${invalid.host}:${invalid.port}',
          );
        }
        expect(nativeStarts, 0);
      },
    );

    test(
      'Android preserves proxy credentials and missing native never falls back',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        var fallbackRequests = 0;
        server.listen((request) async {
          fallbackRequests++;
          await request.drain<void>();
          request.response.write('ordinary fallback');
          await request.response.close();
        });
        Map<String, Object?>? start;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('kelivo/opencode_free'),
              (call) async {
                if (call.method == 'start') {
                  start = Map<String, Object?>.from(call.arguments as Map);
                  throw PlatformException(code: 'missing_plugin');
                }
                return null;
              },
            );
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        final config = ProviderConfig.defaultsFor('OpenCode Free').copyWith(
          proxyEnabled: true,
          proxyType: 'http',
          proxyHost: ' 127.0.0.1 ',
          proxyPort: ' 8080 ',
          proxyUsername: ' user ',
          proxyPassword: ' pass ',
        );
        final client = providerHttpClient(config);
        addTearDown(client.close);

        await expectLater(
          HttpOverrides.runZoned(
            () => client.send(_chat()),
            createHttpClient: _Loopback(server.port).createHttpClient,
          ),
          throwsA(
            isA<http.ClientException>().having(
              (error) => error.message,
              'message',
              contains('missing_plugin'),
            ),
          ),
        );

        expect(fallbackRequests, 0);
        final proxy = Map<String, Object?>.from(start!['proxy'] as Map);
        expect(proxy['host'], '127.0.0.1');
        expect(proxy['port'], 8080);
        expect(proxy['username'], ' user ');
        expect(proxy['password'], ' pass ');
      },
    );
  });
}

void _interrupt(String kind, OpenCodeFreeClient client, CancelToken token) {
  switch (kind) {
    case 'close':
      client.close();
    case 'deadline':
      token.cancel(const RequestTimeoutException(Duration(seconds: 1)));
    default:
      token.cancel('cancelled');
  }
}
