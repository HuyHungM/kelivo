import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:Kelivo/core/services/api/generation/model_request_attempts.dart';
import 'package:Kelivo/core/services/network/dio_http_client.dart';
import 'package:Kelivo/core/services/network/request_logger.dart';
import 'package:Kelivo/core/services/network/provider_http_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

class _RealHttpOverrides extends HttpOverrides {}

class _StreamingAdapter implements HttpClientAdapter {
  _StreamingAdapter(
    this.stream, {
    this.statusCode = 200,
    this.headers = const {},
    this.onFetch,
  });

  final Stream<Uint8List> stream;
  final int statusCode;
  final Map<String, List<String>> headers;
  final void Function()? onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    onFetch?.call();
    return ResponseBody(stream, statusCode, headers: headers);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late PathProviderPlatform previousPathProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('kelivo_dio_error_logs_');
    previousPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
    RequestLogger.saveOutput = false;
    await RequestLogger.setEnabled(true);
  });

  tearDown(() async {
    await RequestLogger.setEnabled(false);
    RequestLogger.saveOutput = false;
    PathProviderPlatform.instance = previousPathProvider;
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'logging an interrupted error body retains the no-retry verdict',
    () async {
      const failure = HttpException('Connection closed while receiving data');
      final client = DioHttpClient(
        adapter: _StreamingAdapter(
          Stream<Uint8List>.error(failure),
          statusCode: 503,
          headers: {
            'x-should-retry': ['false'],
          },
        ),
      );
      addTearDown(client.close);
      await expectLater(
        client.send(http.Request('GET', Uri.parse('https://test.invalid'))),
        throwsA(
          isA<ProviderHttpException>()
              .having((e) => e.prohibitsRetry, 'no retry', isTrue)
              .having((e) => e.bodyReadError, 'cause', same(failure)),
        ),
      );
    },
  );

  test(
    'disabling drains queued writes and reopening keeps the next sink usable',
    () async {
      RequestLogger.logLine('last-before-disable');
      final closing = RequestLogger.setEnabled(false);
      RequestLogger.logLine('while-disabled');
      await RequestLogger.setEnabled(true);
      RequestLogger.logLine('first-after-enable');
      await closing;
      await RequestLogger.setEnabled(false);
      final text = await File('${tempDir.path}/logs/logs.txt').readAsString();
      expect(text, contains('last-before-disable'));
      expect(text, isNot(contains('while-disabled')));
      expect(
        text.indexOf('first-after-enable'),
        greaterThan(text.indexOf('last-before-disable')),
      );
    },
  );

  Future<String> waitForLog(List<String> expected) async {
    final file = File('${tempDir.path}/logs/logs.txt');
    for (var attempt = 0; attempt < 50; attempt++) {
      if (await file.exists()) {
        final content = await file.readAsString();
        if (expected.every(content.contains)) return content;
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    return file.existsSync() ? file.readAsStringSync() : '';
  }

  Future<http.StreamedResponse> openLoggedStream(
    Stream<Uint8List> stream, {
    CancelToken? cancelToken,
  }) {
    RequestLogger.saveOutput = true;
    final client = DioHttpClient(
      adapter: _StreamingAdapter(stream),
      cancelToken: cancelToken,
    );
    addTearDown(client.close);
    return client.send(
      http.Request('GET', Uri.parse('https://test.invalid/stream')),
    );
  }

  Map<String, String> loggedChunks(String log) {
    final chunks = <String, String>{};
    for (final match in RegExp(r'\[RES (\d+)\] chunk=(.*)').allMatches(log)) {
      chunks.update(
        match[1]!,
        (text) => '$text${match[2]}',
        ifAbsent: () => match[2]!,
      );
    }
    return chunks;
  }

  test(
    'stream logs preserve Chinese and emoji across byte boundaries',
    () async {
      const text = 'data: 你好，流式😀输出\n\n';
      final bytes = utf8.encode(text);
      final response = await openLoggedStream(
        Stream.fromIterable(bytes.map((byte) => Uint8List.fromList([byte]))),
      );

      expect(await response.stream.toBytes(), bytes);
      final log = await waitForLog(const ['done']);
      expect(loggedChunks(log).values.single, RequestLogger.escape(text));
      expect(log, isNot(contains('\uFFFD')));
    },
  );

  test('stream logging stays incremental and preserves backpressure', () async {
    final source = StreamController<Uint8List>(sync: true);
    final response = await openLoggedStream(source.stream);
    expect(source.hasListener, isFalse);
    final received = <int>[];
    final resumed = Completer<void>();
    final done = Completer<void>();
    final subscription = response.stream.listen((bytes) {
      received.addAll(bytes);
      if (received.length == utf8.encode('prefix中').length) {
        resumed.complete();
      }
    }, onDone: done.complete);
    source.add(Uint8List.fromList([...utf8.encode('prefix'), 0xE4]));
    final partialLog = await waitForLog(const ['chunk=prefix']);
    expect(loggedChunks(partialLog).values.single, 'prefix');
    expect(partialLog, isNot(contains('\uFFFD')));

    subscription.pause();
    expect(source.isPaused, isTrue);
    source.add(Uint8List.fromList([0xB8, 0xAD]));
    expect(received, [...utf8.encode('prefix'), 0xE4]);
    subscription.resume();
    await resumed.future.timeout(const Duration(seconds: 1));
    await source.close();
    await done.future;

    expect(received, utf8.encode('prefix中'));
    final log = await waitForLog(const ['done']);
    expect(loggedChunks(log).values.single, 'prefix中');
  });

  test('interleaved responses keep independent UTF-8 log state', () async {
    final first = StreamController<Uint8List>(sync: true);
    final second = StreamController<Uint8List>(sync: true);
    final firstResponse = await openLoggedStream(first.stream);
    final secondResponse = await openLoggedStream(second.stream);
    final firstBytes = firstResponse.stream.toBytes();
    final secondBytes = secondResponse.stream.toBytes();
    final chinese = utf8.encode('中');
    final emoji = utf8.encode('😀');

    first.add(Uint8List.fromList(chinese.sublist(0, 1)));
    second.add(Uint8List.fromList(emoji.sublist(0, 2)));
    first.add(Uint8List.fromList(chinese.sublist(1)));
    second.add(Uint8List.fromList(emoji.sublist(2)));
    await first.close();
    await second.close();
    expect(await firstBytes, chinese);
    expect(await secondBytes, emoji);

    final log = await waitForLog(const ['chunk=中', 'chunk=😀']);
    final chunks = loggedChunks(log);
    expect(chunks.values, ['中', '😀']);
    final completed = await waitForLog([
      for (final id in chunks.keys) '[RES $id] done',
    ]);
    for (final id in chunks.keys) {
      expect(completed, contains('[RES $id] done'));
    }
  });

  test(
    'malformed bytes and an incomplete tail remain visible in logs',
    () async {
      final bytes = Uint8List.fromList([0x61, 0xFF, 0xE4, 0xB8]);
      final response = await openLoggedStream(Stream.value(bytes));

      expect(await response.stream.toBytes(), bytes);
      final log = await waitForLog(const ['done']);
      expect(loggedChunks(log).values.single, 'a\uFFFD\uFFFD');
      expect(log.lastIndexOf('chunk='), lessThan(log.indexOf('done')));
    },
  );

  test('a transport error flushes the incomplete log character once', () async {
    final source = StreamController<Uint8List>(sync: true);
    final response = await openLoggedStream(source.stream);
    final received = <int>[];
    final errors = <Object>[];
    final done = Completer<void>();
    response.stream.listen(
      received.addAll,
      onError: errors.add,
      onDone: done.complete,
    );
    final error = StateError('stream-broken');
    source.add(Uint8List.fromList([0xE4, 0xB8]));
    source.addError(error);
    await done.future.timeout(const Duration(seconds: 1));
    await source.close();

    expect(received, [0xE4, 0xB8]);
    expect(errors, [same(error)]);
    final log = await waitForLog(const ['error=Bad state: stream-broken']);
    expect(loggedChunks(log).values.single, '\uFFFD');
    expect(log.lastIndexOf('chunk='), lessThan(log.indexOf('error=')));
  });

  test('synchronous cancellation logs the last delivered bytes once', () async {
    var cancellations = 0;
    final source = StreamController<Uint8List>(
      sync: true,
      onCancel: () => cancellations++,
    );
    final response = await openLoggedStream(source.stream);
    final received = <int>[];
    late Future<void> cancellation;
    late StreamSubscription<List<int>> subscription;
    subscription = response.stream.listen((bytes) {
      received.addAll(bytes);
      cancellation = subscription.cancel();
    });
    source.add(Uint8List.fromList([...utf8.encode('prefix'), 0xE4, 0xB8]));
    await cancellation;
    await source.close();

    expect(cancellations, 1);
    expect(received, [...utf8.encode('prefix'), 0xE4, 0xB8]);
    final log = await waitForLog(const ['chunk=\uFFFD']);
    expect(loggedChunks(log).values.single, 'prefix\uFFFD');
  });

  test(
    'token cancellation flushes log state without changing the error',
    () async {
      var cancellations = 0;
      final source = StreamController<Uint8List>(
        sync: true,
        onCancel: () => cancellations++,
      );
      final token = CancelToken();
      final response = await openLoggedStream(
        source.stream,
        cancelToken: token,
      );
      final received = <int>[];
      final errors = <Object>[];
      final done = Completer<void>();
      response.stream.listen(
        received.addAll,
        onError: errors.add,
        onDone: done.complete,
      );
      source.add(Uint8List.fromList([0xE4, 0xB8]));
      token.cancel('stop logging');
      await done.future.timeout(const Duration(seconds: 1));
      await source.close();

      expect(cancellations, 1);
      expect(received, [0xE4, 0xB8]);
      expect(errors, [same(token.cancelError)]);
      final log = await waitForLog(const ['chunk=\uFFFD']);
      expect(loggedChunks(log).values.single, '\uFFFD');
    },
  );

  test('HTTP error body is logged when saveOutput is off', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await utf8.decoder.bind(request).drain<void>();
      request.response.statusCode = 401;
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'error': {'message': 'invalid api key'},
        }),
      );
      await request.response.close();
    });

    await HttpOverrides.runZoned(
      () async {
        final client = DioHttpClient();
        addTearDown(client.close);
        final uri = Uri.parse('http://127.0.0.1:${server.port}/chat');
        final response = await client.send(http.Request('POST', uri));
        await response.stream.bytesToString();
      },
      createHttpClient: (context) =>
          _RealHttpOverrides().createHttpClient(context),
    );

    final log = await waitForLog(const ['status=401', 'invalid api key']);
    expect(log, contains('status=401'));
    expect(log, contains('invalid api key'));
    expect(log, isNot(contains('chunk=')));
  });

  test('successful stream body is not logged when saveOutput is off', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await utf8.decoder.bind(request).drain<void>();
      request.response.statusCode = 200;
      request.response.write('data: unique-success-chunk-xyz\n\n');
      await request.response.close();
    });

    await HttpOverrides.runZoned(
      () async {
        final client = DioHttpClient();
        addTearDown(client.close);
        final uri = Uri.parse('http://127.0.0.1:${server.port}/chat');
        final response = await client.send(http.Request('POST', uri));
        await response.stream.bytesToString();
      },
      createHttpClient: (context) =>
          _RealHttpOverrides().createHttpClient(context),
    );

    final log = await waitForLog(const ['status=200', 'done']);
    expect(log, contains('status=200'));
    expect(log, isNot(contains('unique-success-chunk-xyz')));
    expect(log, isNot(contains('chunk=')));
  });

  test(
    'preserved logged error streams stay complete and log only a bounded prefix',
    () async {
      const logLimit = 256 * 1024;
      final source = StreamController<Uint8List>(sync: true);
      final client = DioHttpClient(
        adapter: _StreamingAdapter(source.stream, statusCode: 400),
        preserveErrorBody: true,
      );
      addTearDown(client.close);
      final response = await client
          .send(http.Request('POST', Uri.parse('https://test.invalid/chat')))
          .timeout(const Duration(seconds: 1));
      expect(response.statusCode, 400);
      expect(source.hasListener, isFalse);

      const secret = 'unique-preserved-error-password-zzzz';
      final redaction = utf8.encode('{"password":"$secret"}');
      final prefix = Uint8List.fromList([
        ...redaction,
        ...List<int>.filled(logLimit - redaction.length - 3, 0x61),
        0xE4,
      ]);
      final suffix = Uint8List.fromList([
        0xB8,
        0xAD,
        ...utf8.encode(' tail-marker-not-logged'),
      ]);
      final expected = [...prefix, ...suffix];
      var receivedComplete = false;
      final received = response.stream.toBytes().whenComplete(() {
        receivedComplete = true;
      });
      source.add(prefix);
      expect(receivedComplete, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(receivedComplete, isFalse);
      source.add(suffix);
      await source.close();

      expect(await received, expected);
      final log = await waitForLog(const ['done']);
      expect(log, contains('中'));
      expect(log, isNot(contains(secret)));
      expect(log, isNot(contains('tail-marker-not-logged')));
      final bodyLine = log
          .split('\n')
          .firstWhere((line) => line.contains('body='));
      expect(bodyLine.length, lessThan(logLimit + 1024));
    },
  );

  test(
    'preserved error body cancellation cancels the source and keeps its error',
    () async {
      var cancellations = 0;
      final source = StreamController<Uint8List>(
        sync: true,
        onCancel: () => cancellations++,
      );
      final token = CancelToken();
      final client = DioHttpClient(
        adapter: _StreamingAdapter(source.stream, statusCode: 429),
        cancelToken: token,
        preserveErrorBody: true,
      );
      addTearDown(client.close);
      final response = await client.send(
        http.Request('POST', Uri.parse('https://test.invalid/chat')),
      );
      final errors = <Object>[];
      final done = Completer<void>();
      response.stream.listen(
        (_) {},
        onError: errors.add,
        onDone: done.complete,
      );
      source.add(Uint8List.fromList(utf8.encode('{"error":"slow"}')));
      token.cancel('stop preserving error body');
      await done.future.timeout(const Duration(seconds: 1));

      expect(cancellations, 1);
      expect(errors, [same(token.cancelError)]);
      await source.close();
    },
  );

  test(
    'preserved error stream failures retain response metadata and original bytes',
    () async {
      final source = StreamController<Uint8List>(sync: true);
      final failure = StateError('error-body-stream-failed');
      final client = DioHttpClient(
        adapter: _StreamingAdapter(
          source.stream,
          statusCode: 503,
          headers: {
            'x-should-retry': ['false'],
          },
        ),
        preserveErrorBody: true,
      );
      addTearDown(client.close);
      final response = await client.send(
        http.Request('POST', Uri.parse('https://test.invalid/chat')),
      );
      expect(response.statusCode, 503);
      final prefix = utf8.encode('partial-error-body');
      final received = <int>[];
      final errors = <Object>[];
      final done = Completer<void>();
      response.stream.listen(
        received.addAll,
        onError: errors.add,
        onDone: done.complete,
      );
      source.add(Uint8List.fromList(prefix));
      source.addError(failure);
      await done.future.timeout(const Duration(seconds: 1));

      expect(received, prefix);
      expect(errors, hasLength(1));
      expect(errors.single, isA<ProviderHttpException>());
      final wrapped = errors.single as ProviderHttpException;
      expect(wrapped.statusCode, 503);
      expect(wrapped.prohibitsRetry, isTrue);
      expect(wrapped.bodyReadError, same(failure));
      await source.close();
    },
  );

  test(
    'cancellation while the attempt budget awaits prevents dispatch',
    () async {
      final token = CancelToken();
      var fetches = 0;
      final inner = DioHttpClient(
        adapter: _StreamingAdapter(
          const Stream<Uint8List>.empty(),
          onFetch: () => fetches++,
        ),
        cancelToken: token,
      );
      addTearDown(inner.close);
      final gate = Completer<void>();
      final budgetStarted = Completer<void>();
      var budgetRequests = 0;
      final uri = Uri.parse('https://test.invalid/chat');
      final running = ModelRequestAttempts.run(
        action: () async {
          final client = ModelRequestAttempts.wrap(inner);
          await (await client.send(
            http.Request('POST', uri),
          )).stream.drain<void>();
          await client.send(http.Request('POST', uri));
        },
        onAdditionalAttempt: () {
          budgetRequests++;
          budgetStarted.complete();
          return gate.future;
        },
      );
      await budgetStarted.future.timeout(const Duration(seconds: 1));
      expect(budgetRequests, 1);
      expect(fetches, 1);

      token.cancel('stop while the attempt budget awaits');
      gate.complete();
      await expectLater(
        running,
        throwsA(
          isA<TransportClientException>().having(
            (error) => error.cause,
            'cause',
            same(token.cancelError),
          ),
        ),
      );
      expect(fetches, 1);
    },
  );

  test('Authorization and query keys are redacted before write', () async {
    const rawKey = 'sk-test-redact-unique-key-zzzz';
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await utf8.decoder.bind(request).drain<void>();
      request.response.statusCode = 401;
      request.response.headers.set('set-cookie', 'sid=$rawKey; Path=/');
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'error': {'message': 'invalid api key'},
        }),
      );
      await request.response.close();
    });

    await HttpOverrides.runZoned(
      () async {
        final client = DioHttpClient();
        addTearDown(client.close);
        final uri = Uri.parse(
          'http://127.0.0.1:${server.port}/chat?key=$rawKey',
        );
        final request = http.Request('POST', uri);
        request.headers['Authorization'] = 'Bearer $rawKey';
        request.headers['x-goog-api-key'] = rawKey;
        request.body = jsonEncode({'api_key': rawKey, 'prompt': 'hi'});
        final response = await client.send(request);
        await response.stream.bytesToString();
      },
      createHttpClient: (context) =>
          _RealHttpOverrides().createHttpClient(context),
    );

    final log = await waitForLog(const ['status=401', 'headers=']);
    expect(log, contains('status=401'));
    expect(log, isNot(contains(rawKey)));
    expect(log, contains('***'));
  });

  test('a body the size of a file upload is logged by size only', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await request.drain<void>();
      request.response.statusCode = 200;
      request.response.write('ok');
      await request.response.close();
    });

    // Past the limit by one byte; a marker inside shows whether the bytes
    // were decoded into the log.
    final size = 4 * 1024 * 1024 + 1;
    final body = List<int>.filled(size, 0x61)
      ..setRange(0, 24, 'unique-upload-marker-xyz'.codeUnits);
    await HttpOverrides.runZoned(
      () async {
        final client = DioHttpClient();
        addTearDown(client.close);
        final uri = Uri.parse('http://127.0.0.1:${server.port}/files');
        final response = await client.send(
          http.Request('POST', uri)..bodyBytes = body,
        );
        await response.stream.bytesToString();
      },
      createHttpClient: (context) =>
          _RealHttpOverrides().createHttpClient(context),
    );

    final log = await waitForLog(const ['status=200']);
    expect(log, contains('body=<$size bytes, not logged>'));
    expect(log, isNot(contains('unique-upload-marker-xyz')));
  });

  test('a body that cannot be read fails the request as such', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var reached = 0;
    server.listen((request) async {
      reached++;
      await request.drain<void>();
      request.response.statusCode = 400;
      await request.response.close();
    });

    // A multipart upload whose file went away between the size check and
    // the read: the failure must reach the caller, not go out as an empty
    // body and come back as the server's 400.
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('http://127.0.0.1:${server.port}/files'),
          )
          ..files.add(
            http.MultipartFile(
              'file',
              Stream<List<int>>.error(
                const FileSystemException('Cannot open file'),
              ),
              3,
              filename: 'gone.csv',
            ),
          );
    await HttpOverrides.runZoned(
      () async {
        final client = DioHttpClient();
        addTearDown(client.close);
        await expectLater(
          client.send(request),
          throwsA(isA<FileSystemException>()),
        );
      },
      createHttpClient: (context) =>
          _RealHttpOverrides().createHttpClient(context),
    );
    expect(reached, 0);
  });
}
