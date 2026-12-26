import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:Kelivo/core/services/api/opencode_android_transport.dart';
import 'package:Kelivo/core/services/network/dio_http_client.dart';
import 'package:Kelivo/core/services/network/provider_http_exception.dart';
import 'package:Kelivo/core/services/network/request_logger.dart';
import 'package:dio/dio.dart' show CancelToken, DioException;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

const _channel = 'kelivo/opencode_free';
const _codec = StandardMethodCodec();
const _timeout = Duration(seconds: 2);

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

class _FakeMessenger implements BinaryMessenger {
  final Map<String, MessageHandler?> handlers = <String, MessageHandler?>{};
  final List<MethodCall> calls = <MethodCall>[];
  int handlerInstalls = 0;
  int handlerReplacements = 0;
  FutureOr<Object?> Function(MethodCall call) onCall = (_) => null;

  List<MethodCall> callsNamed(String method) =>
      calls.where((call) => call.method == method).toList();

  Future<MethodCall> waitForCall(String method, {int index = 0}) async {
    for (var i = 0; i < 200; i++) {
      final matches = callsNamed(method);
      if (matches.length > index) return matches[index];
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    fail(
      'Timed out waiting for $method at $index; '
      'calls=${calls.map((call) => call.method).toList()}',
    );
  }

  Future<void> emit(String method, Map<String, Object?> arguments) async {
    final handler = handlers[_channel];
    expect(handler, isNotNull, reason: 'transport handler must be installed');
    final reply = handler!(
      _codec.encodeMethodCall(MethodCall(method, arguments)),
    );
    if (reply != null) await reply;
  }

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    expect(channel, _channel);
    final call = _codec.decodeMethodCall(message);
    calls.add(call);
    return () async {
      try {
        final result = await onCall(call);
        return _codec.encodeSuccessEnvelope(result);
      } on PlatformException catch (error) {
        return _codec.encodeErrorEnvelope(
          code: error.code,
          message: error.message,
          details: error.details,
        );
      }
    }();
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) {
    if (channel != _channel) return;
    if (handler != null) {
      handlerInstalls++;
      if (handlers[channel] != null) handlerReplacements++;
    }
    handlers[channel] = handler;
  }

  @override
  // ignore: deprecated_member_use
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? data,
    ui.PlatformMessageResponseCallback? callback,
  ) async {}
}

Map<String, Object?> _args(MethodCall call) =>
    Map<String, Object?>.from(call.arguments as Map);

String _idOf(MethodCall call) => _args(call)['id'] as String;

http.Request _chatRequest({
  Map<String, String>? headers,
  String body = '{"messages":[]}',
}) {
  final request = http.Request(
    'POST',
    Uri.parse('https://opencode.ai/inference/v1/chat/completions'),
  );
  if (headers != null) request.headers.addAll(headers);
  request.headers.putIfAbsent('content-type', () => 'application/json');
  request.body = body;
  return request;
}

Future<void> _pump([int turns = 3]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'cancel before delayed start ack repeats cancel and never revives the ID',
    () async {
      final messenger = _FakeMessenger();
      final startReply = Completer<Object?>();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return startReply.future;
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final token = CancelToken();
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      expect(openCodeTransportActiveRequestCount(messenger), 1);

      token.cancel('stop before start ack');
      await expectLater(
        pending.timeout(_timeout),
        throwsA(isA<http.ClientException>()),
      );
      expect(cancels, [id]);
      expect(openCodeTransportActiveRequestCount(messenger), 0);

      await messenger.emit('headers', {
        'id': id,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{},
        'contentLength': null,
      });
      await messenger.emit('body', {
        'id': id,
        'sequence': 0,
        'bytes': Uint8List.fromList([1]),
      });

      startReply.complete({'id': id});
      await _pump();
      expect(cancels, [id, id]);
      expect(openCodeTransportActiveRequestCount(messenger), 0);

      await messenger.emit('end', {'id': id});
      await _pump();
      expect(acks, isEmpty);
      expect(openCodeTransportActiveRequestCount(messenger), 0);
    },
  );

  test(
    'cancel after start ack but before headers settles send and releases ownership',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final token = CancelToken();
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();

      token.cancel('stop before headers');
      await expectLater(
        pending.timeout(_timeout),
        throwsA(isA<http.ClientException>()),
      );
      expect(cancels, [id]);
      expect(openCodeTransportActiveRequestCount(messenger), 0);

      await messenger.emit('headers', {
        'id': id,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{},
        'contentLength': null,
      });
      await messenger.emit('body', {
        'id': id,
        'sequence': 0,
        'bytes': Uint8List.fromList([1]),
      });
      await _pump();
      expect(acks, isEmpty);
      expect(openCodeTransportActiveRequestCount(messenger), 0);
    },
  );

  test('start RPC failure settles send without leaking ownership', () async {
    final messenger = _FakeMessenger();
    messenger.onCall = (call) {
      if (call.method == 'start') {
        throw PlatformException(
          code: 'validation_error',
          message: 'invalid proxy sk-live-secretkey12345',
        );
      }
      return null;
    };
    final client = OpenCodeAndroidClient(
      messenger: messenger,
      logMode: HttpLogMode.disabled,
    );
    addTearDown(client.close);

    await expectLater(
      client.send(_chatRequest()).timeout(_timeout),
      throwsA(
        isA<http.ClientException>().having(
          (error) => error.message,
          'message',
          isNot(contains('sk-live-secretkey12345')),
        ),
      ),
    );
    await _pump();
    expect(openCodeTransportActiveRequestCount(messenger), 0);
  });

  test(
    'error before headers fails send and redacts the native message',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();

      final expectation = expectLater(
        pending.timeout(_timeout),
        throwsA(
          isA<http.ClientException>()
              .having(
                (error) => error.message,
                'message',
                contains('tls_failed'),
              )
              .having(
                (error) => error.message,
                'redacted message',
                isNot(contains('sk-live-secretkey12345')),
              ),
        ),
      );
      await messenger.emit('error', {
        'id': id,
        'code': 'tls_failed',
        'message': 'certificate rejected sk-live-secretkey12345',
      });
      await expectation;
      await _pump();
      expect(openCodeTransportActiveRequestCount(messenger), 0);
      expect(cancels, isEmpty);
      expect(acks, isEmpty);
    },
  );

  for (final status in [200, 503]) {
    test(
      'error after headers fails the body and preserves metadata for status $status',
      () async {
        final messenger = _FakeMessenger();
        final cancels = <String>[];
        final acks = <int>[];
        messenger.onCall = (call) {
          final args = Map<String, Object?>.from(call.arguments as Map);
          if (call.method == 'start') return {'id': args['id']};
          if (call.method == 'cancel') cancels.add(args['id'] as String);
          if (call.method == 'ack') acks.add(args['sequence'] as int);
          return null;
        };
        final client = OpenCodeAndroidClient(
          messenger: messenger,
          logMode: HttpLogMode.disabled,
        );
        addTearDown(client.close);

        final pending = client.send(_chatRequest());
        final start = await messenger.waitForCall('start');
        final id = _idOf(start);
        await _pump();
        await messenger.emit('headers', {
          'id': id,
          'statusCode': status,
          'reasonPhrase': 'Reason',
          'headers': <String, String>{'x-should-retry': 'false'},
          'contentLength': null,
        });
        final response = await pending.timeout(_timeout);
        expect(response.statusCode, status);
        expect(response.reasonPhrase, 'Reason');
        expect(response.headers['x-should-retry'], 'false');

        final errors = <Object>[];
        final done = Completer<void>();
        response.stream.listen(
          (_) {},
          onError: (Object error, StackTrace _) => errors.add(error),
          onDone: done.complete,
        );
        await messenger.emit('body', {
          'id': id,
          'sequence': 0,
          'bytes': Uint8List.fromList([1, 2]),
        });
        await _pump();
        expect(acks, [0]);

        await messenger.emit('error', {
          'id': id,
          'code': 'stream_failed',
          'message': 'proxy reset sk-live-secretkey12345',
        });
        await done.future.timeout(_timeout);
        await _pump();
        if (status == 200) {
          expect(
            errors.single,
            isA<http.ClientException>()
                .having(
                  (error) => error.message,
                  'message',
                  contains('stream_failed'),
                )
                .having(
                  (error) => error.message,
                  'redacted',
                  isNot(contains('sk-live-secretkey12345')),
                ),
          );
        } else {
          expect(
            errors.single,
            isA<ProviderHttpException>()
                .having((error) => error.statusCode, 'status', 503)
                .having((error) => error.prohibitsRetry, 'no retry', isTrue)
                .having(
                  (error) => error.headers['x-should-retry'],
                  'headers',
                  'false',
                )
                .having(
                  (error) => error.bodyReadError,
                  'cause',
                  isA<http.ClientException>()
                      .having(
                        (error) => error.message,
                        'message',
                        contains('stream_failed'),
                      )
                      .having(
                        (error) => error.message,
                        'redacted',
                        isNot(contains('sk-live-secretkey12345')),
                      ),
                ),
          );
        }
        expect(openCodeTransportActiveRequestCount(messenger), 0);
        expect(cancels, isEmpty);
      },
    );
  }

  test(
    'duplicate headers, chunks, and terminal events are ignored while equal payload chunks deliver twice',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();
      await messenger.emit('headers', {
        'id': id,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{'x-test': 'first'},
        'contentLength': 4,
      });
      final response = await pending.timeout(_timeout);
      expect(response.statusCode, 200);
      expect(response.headers, {'x-test': 'first'});
      await messenger.emit('headers', {
        'id': id,
        'statusCode': 500,
        'reasonPhrase': 'Ignored',
        'headers': <String, String>{'x-test': 'second'},
        'contentLength': 1,
      });

      final received = <List<int>>[];
      final errors = <Object>[];
      final done = Completer<void>();
      response.stream.listen(
        received.add,
        onError: errors.add,
        onDone: done.complete,
      );
      final same = Uint8List.fromList([1, 2, 3, 4]);
      await messenger.emit('body', {'id': id, 'sequence': 0, 'bytes': same});
      await messenger.emit('body', {'id': id, 'sequence': 0, 'bytes': same});
      await _pump();
      expect(received, [
        [1, 2, 3, 4],
      ]);
      expect(acks, [0]);

      await messenger.emit('body', {'id': id, 'sequence': 1, 'bytes': same});
      await _pump();
      expect(received, [
        [1, 2, 3, 4],
        [1, 2, 3, 4],
      ]);
      expect(acks, [0, 1]);

      await messenger.emit('end', {'id': id});
      await messenger.emit('end', {'id': id});
      await done.future.timeout(_timeout);
      await _pump();
      expect(errors, isEmpty);
      expect(openCodeTransportActiveRequestCount(messenger), 0);
      expect(cancels, isEmpty);

      await messenger.emit('body', {
        'id': id,
        'sequence': 2,
        'bytes': Uint8List.fromList([5]),
      });
      await _pump();
      expect(received, hasLength(2));
      expect(acks, [0, 1]);
    },
  );

  test('a sequence gap fails the body without acknowledging the gap', () async {
    final messenger = _FakeMessenger();
    final cancels = <String>[];
    final acks = <int>[];
    messenger.onCall = (call) {
      final args = Map<String, Object?>.from(call.arguments as Map);
      if (call.method == 'start') return {'id': args['id']};
      if (call.method == 'cancel') cancels.add(args['id'] as String);
      if (call.method == 'ack') acks.add(args['sequence'] as int);
      return null;
    };
    final client = OpenCodeAndroidClient(
      messenger: messenger,
      logMode: HttpLogMode.disabled,
    );
    addTearDown(client.close);

    final pending = client.send(_chatRequest());
    final start = await messenger.waitForCall('start');
    final id = _idOf(start);
    await _pump();
    await messenger.emit('headers', {
      'id': id,
      'statusCode': 200,
      'reasonPhrase': 'OK',
      'headers': <String, String>{},
      'contentLength': null,
    });
    final response = await pending.timeout(_timeout);
    final received = <List<int>>[];
    final errors = <Object>[];
    final done = Completer<void>();
    response.stream.listen(
      received.add,
      onError: errors.add,
      onDone: done.complete,
    );

    await messenger.emit('body', {
      'id': id,
      'sequence': 0,
      'bytes': Uint8List.fromList([1]),
    });
    await _pump();
    expect(received, [
      [1],
    ]);
    expect(acks, [0]);

    await messenger.emit('body', {
      'id': id,
      'sequence': 2,
      'bytes': Uint8List.fromList([3]),
    });
    await done.future.timeout(_timeout);
    await _pump();
    expect(
      errors.single,
      isA<http.ClientException>().having(
        (error) => error.message.toLowerCase(),
        'message',
        contains('sequence'),
      ),
    );
    expect(received, [
      [1],
    ]);
    expect(acks, [0]);
    expect(cancels, [id]);
    expect(openCodeTransportActiveRequestCount(messenger), 0);
  });

  test(
    'paused body delivery holds acknowledgement until resume and keeps equal chunks',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();
      await messenger.emit('headers', {
        'id': id,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{},
        'contentLength': null,
      });
      final response = await pending.timeout(_timeout);
      final received = <List<int>>[];
      final errors = <Object>[];
      final done = Completer<void>();
      final subscription = response.stream.listen(
        received.add,
        onError: errors.add,
        onDone: done.complete,
      );
      final same = Uint8List.fromList([9, 8, 7]);

      subscription.pause();
      await _pump();
      await messenger.emit('body', {'id': id, 'sequence': 0, 'bytes': same});
      await _pump();
      expect(received, isEmpty);
      expect(acks, isEmpty);
      expect(openCodeTransportActiveRequestCount(messenger), 1);

      subscription.resume();
      await _pump();
      expect(received, [
        [9, 8, 7],
      ]);
      expect(acks, [0]);

      subscription.pause();
      await _pump();
      await messenger.emit('body', {'id': id, 'sequence': 1, 'bytes': same});
      await _pump();
      expect(received, hasLength(1));
      expect(acks, [0]);

      subscription.resume();
      await _pump();
      expect(received, [
        [9, 8, 7],
        [9, 8, 7],
      ]);
      expect(acks, [0, 1]);

      await messenger.emit('end', {'id': id});
      await done.future.timeout(_timeout);
      await _pump();
      expect(errors, isEmpty);
      expect(cancels, isEmpty);
      expect(openCodeTransportActiveRequestCount(messenger), 0);
    },
  );

  test(
    'never-listened body releases demand on close without cancelling the token',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final token = CancelToken();
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();
      await messenger.emit('headers', {
        'id': id,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{},
        'contentLength': null,
      });
      final response = await pending.timeout(_timeout);
      await messenger.emit('body', {
        'id': id,
        'sequence': 0,
        'bytes': Uint8List.fromList([1, 2]),
      });
      await _pump();
      expect(acks, isEmpty);
      expect(openCodeTransportActiveRequestCount(messenger), 1);

      client.close();
      await _pump();
      expect(cancels, [id]);
      expect(acks, isEmpty);
      expect(token.isCancelled, isFalse);
      expect(openCodeTransportActiveRequestCount(messenger), 0);

      await expectLater(
        response.stream.toList().timeout(_timeout),
        throwsA(isA<http.ClientException>()),
      );
      await messenger.emit('end', {'id': id});
      await _pump();
      expect(cancels, [id]);
      expect(acks, isEmpty);
    },
  );

  test(
    'cancelled paused body subscription releases native demand exactly once',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final token = CancelToken();
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();
      await messenger.emit('headers', {
        'id': id,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{},
        'contentLength': null,
      });
      final response = await pending.timeout(_timeout);
      final subscription = response.stream.listen((_) {});
      subscription.pause();
      await _pump();
      await messenger.emit('body', {
        'id': id,
        'sequence': 0,
        'bytes': Uint8List.fromList([1, 2]),
      });
      await _pump();
      expect(acks, isEmpty);

      await subscription.cancel();
      await _pump();
      expect(cancels, [id]);
      expect(acks, isEmpty);
      expect(token.isCancelled, isFalse);
      expect(openCodeTransportActiveRequestCount(messenger), 0);

      await messenger.emit('body', {
        'id': id,
        'sequence': 1,
        'bytes': Uint8List.fromList([3]),
      });
      await messenger.emit('end', {'id': id});
      await _pump();
      expect(cancels, [id]);
      expect(acks, isEmpty);
    },
  );

  test(
    'token cancellation while body demand is paused keeps the cancellation error',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final token = CancelToken();
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final pending = client.send(_chatRequest());
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();
      await messenger.emit('headers', {
        'id': id,
        'statusCode': 503,
        'reasonPhrase': 'Service Unavailable',
        'headers': <String, String>{'x-should-retry': 'false'},
        'contentLength': null,
      });
      final response = await pending.timeout(_timeout);
      final errors = <Object>[];
      final done = Completer<void>();
      final subscription = response.stream.listen(
        (_) {},
        onError: errors.add,
        onDone: done.complete,
      );
      subscription.pause();
      await _pump();
      await messenger.emit('body', {
        'id': id,
        'sequence': 0,
        'bytes': Uint8List.fromList([1]),
      });
      await _pump();
      expect(acks, isEmpty);

      token.cancel('stop while paused');
      await _pump();
      expect(cancels, [id]);
      expect(acks, isEmpty);
      expect(openCodeTransportActiveRequestCount(messenger), 0);
      subscription.resume();
      await done.future.timeout(_timeout);
      expect(errors.single, same(token.cancelError));
      expect(errors.single, isA<DioException>());
      await _pump();
      expect(cancels, [id]);
    },
  );

  test(
    'two clients share one handler and closing one preserves the other',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final token = CancelToken();
      final first = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        logMode: HttpLogMode.disabled,
      );
      final second = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(first.close);
      addTearDown(second.close);

      final firstPending = first.send(_chatRequest());
      final firstStart = await messenger.waitForCall('start');
      final firstId = _idOf(firstStart);
      final secondPending = second.send(_chatRequest());
      final secondStart = await messenger.waitForCall('start', index: 1);
      final secondId = _idOf(secondStart);
      expect(secondId, isNot(firstId));
      expect(messenger.handlerInstalls, 1);
      expect(messenger.handlerReplacements, 0);

      await _pump();
      await messenger.emit('headers', {
        'id': firstId,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{},
        'contentLength': null,
      });
      await messenger.emit('headers', {
        'id': secondId,
        'statusCode': 200,
        'reasonPhrase': 'OK',
        'headers': <String, String>{},
        'contentLength': null,
      });
      final firstResponse = await firstPending.timeout(_timeout);
      final secondResponse = await secondPending.timeout(_timeout);

      final firstErrors = <Object>[];
      final firstDone = Completer<void>();
      firstResponse.stream.listen(
        (_) {},
        onError: (Object error, StackTrace _) => firstErrors.add(error),
        onDone: firstDone.complete,
      );
      final secondReceived = <int>[];
      final secondDone = Completer<void>();
      secondResponse.stream.listen(
        secondReceived.addAll,
        onError: (Object error, StackTrace _) => fail('$error'),
        onDone: secondDone.complete,
      );

      first.close();
      await _pump();
      expect(cancels, [firstId]);
      expect(token.isCancelled, isFalse);
      expect(openCodeTransportActiveRequestCount(messenger), 1);

      await messenger.emit('body', {
        'id': firstId,
        'sequence': 0,
        'bytes': Uint8List.fromList([7]),
      });
      await messenger.emit('body', {
        'id': secondId,
        'sequence': 0,
        'bytes': Uint8List.fromList([4, 5]),
      });
      await _pump();
      expect(secondReceived, [4, 5]);
      expect(acks, [0]);

      await messenger.emit('end', {'id': secondId});
      await secondDone.future.timeout(_timeout);
      await firstDone.future.timeout(_timeout);
      await _pump();
      expect(firstErrors.single, isA<http.ClientException>());
      expect(cancels, [firstId]);
      expect(token.isCancelled, isFalse);
      expect(openCodeTransportActiveRequestCount(messenger), 0);

      second.close();
      await _pump();
      expect(cancels, [firstId]);
      expect(token.isCancelled, isFalse);
    },
  );

  test(
    'start serializes URL, method, headers, body, proxy, and timeout exactly',
    () async {
      final messenger = _FakeMessenger();
      final cancels = <String>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'cancel') cancels.add(args['id'] as String);
        return null;
      };
      final token = CancelToken();
      final proxy = NetworkProxyConfig(
        enabled: true,
        type: 'socks5',
        host: 'proxy.test',
        port: 1080,
        username: 'user name',
        password: ' secret ',
      );
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        cancelToken: token,
        timeout: const Duration(milliseconds: 1234),
        proxy: proxy,
        logMode: HttpLogMode.disabled,
      );
      addTearDown(client.close);

      final body = '{"client_secret":"body-secret-value"}';
      final request = _chatRequest(
        headers: {'Authorization': 'Bearer request-secret-token-value'},
        body: body,
      );
      final pending = client.send(request);
      final start = await messenger.waitForCall('start');
      final args = _args(start);
      final id = args['id'] as String;

      expect(id, isNotEmpty);
      expect(args['url'], request.url.toString());
      expect(args['method'], 'POST');
      final headers = Map<String, String>.from(args['headers'] as Map);
      expect(headers['content-length'], '${utf8.encode(body).length}');
      expect(headers['User-Agent'], 'Kelivo');
      expect(headers['Authorization'], 'Bearer request-secret-token-value');
      final encoded = args['body'] as Uint8List;
      expect(encoded, utf8.encode(body));
      expect(args['proxy'], {
        'type': 'socks5',
        'host': 'proxy.test',
        'port': 1080,
        'username': 'user name',
        'password': ' secret ',
      });
      expect(args['timeoutMs'], 1234);

      await _pump();
      token.cancel('stop after inspecting start');
      await expectLater(
        pending.timeout(_timeout),
        throwsA(isA<http.ClientException>()),
      );
      await _pump();
      expect(cancels, [id]);
      expect(openCodeTransportActiveRequestCount(messenger), 0);
    },
  );

  test(
    'request, status, stream, and error logs are redacted without proxy credentials',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'kelivo_opencode_transport_logs_',
      );
      final previousPathProvider = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
      addTearDown(() async {
        await RequestLogger.setEnabled(false);
        RequestLogger.saveOutput = false;
        PathProviderPlatform.instance = previousPathProvider;
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
      RequestLogger.saveOutput = true;
      await RequestLogger.setEnabled(true);

      final messenger = _FakeMessenger();
      final acks = <int>[];
      messenger.onCall = (call) {
        final args = Map<String, Object?>.from(call.arguments as Map);
        if (call.method == 'start') return {'id': args['id']};
        if (call.method == 'ack') acks.add(args['sequence'] as int);
        return null;
      };
      final client = OpenCodeAndroidClient(
        messenger: messenger,
        proxy: const NetworkProxyConfig(
          enabled: true,
          type: 'http',
          host: 'proxy.test',
          port: 8080,
          username: 'proxy-user',
          password: 'proxy-secret-password',
        ),
      );
      addTearDown(client.close);

      final pending = client.send(
        _chatRequest(
          headers: {'Authorization': 'Bearer request-secret-token-value'},
          body: '{"client_secret":"body-secret-value"}',
        ),
      );
      final start = await messenger.waitForCall('start');
      final id = _idOf(start);
      await _pump();
      await messenger.emit('headers', {
        'id': id,
        'statusCode': 401,
        'reasonPhrase': 'Unauthorized',
        'headers': <String, String>{
          'set-cookie': 'session=response-cookie-secret',
          'x-should-retry': 'false',
        },
        'contentLength': null,
      });
      final response = await pending.timeout(_timeout);
      final errors = <Object>[];
      final done = Completer<void>();
      response.stream.listen(
        (_) {},
        onError: (Object error, StackTrace _) => errors.add(error),
        onDone: done.complete,
      );
      await messenger.emit('body', {
        'id': id,
        'sequence': 0,
        'bytes': Uint8List.fromList(
          utf8.encode('{"client_secret":"stream-secret-value"}'),
        ),
      });
      await _pump();
      expect(acks, [0]);
      await messenger.emit('error', {
        'id': id,
        'code': 'upstream_auth',
        'message':
            'failed sk-live-secretkey12345 https://opencode.ai/path?token=url-secret-token',
      });
      await done.future.timeout(_timeout);
      expect(errors.single, isA<ProviderHttpException>());

      Future<String> waitForLog() async {
        final file = File('${tempDir.path}/logs/logs.txt');
        for (var attempt = 0; attempt < 100; attempt++) {
          if (await file.exists()) {
            final content = await file.readAsString();
            if (content.contains('status=401') && content.contains('error=')) {
              return content;
            }
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        return file.existsSync() ? file.readAsStringSync() : '';
      }

      final log = await waitForLog();
      expect(log, contains('[REQ '));
      expect(log, contains('status=401'));
      expect(log, contains('chunk='));
      expect(log, contains('error='));
      for (final secret in [
        'request-secret-token-value',
        'body-secret-value',
        'stream-secret-value',
        'proxy-secret-password',
        'response-cookie-secret',
        'sk-live-secretkey12345',
        'url-secret-token',
      ]) {
        expect(log, isNot(contains(secret)), reason: 'leaked $secret');
      }
    },
  );
}
