import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

const _channelName = 'kelivo/opencode_free';
const _codec = StandardMethodCodec();

class _NativeRequest {
  final client = http.Client();
  Completer<void>? acknowledgement;

  void close() {
    if (acknowledgement?.isCompleted == false) acknowledgement!.complete();
    acknowledgement = null;
    client.close();
  }
}

/// Routes the production Android channel to a test-owned loopback server.
/// Every URL is rewritten locally, so these fixtures cannot call a provider.
void mockOpenCodeNativeLoopback(int port) {
  TestWidgetsFlutterBinding.ensureInitialized();
  // These were pure-Dart loopback suites before the channel fixture was added.
  HttpOverrides.global = null;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel(_channelName);
  final active = <String, _NativeRequest>{};

  Future<void> emit(String method, Map<String, Object?> arguments) async {
    await messenger.handlePlatformMessage(
      _channelName,
      _codec.encodeMethodCall(MethodCall(method, arguments)),
      (_) {},
    );
  }

  Future<void> serve(String id, Map<Object?, Object?> arguments) async {
    final native = active[id]!;
    try {
      final original = Uri.parse(arguments['url']! as String);
      final request = http.Request(
        arguments['method']! as String,
        original.replace(scheme: 'http', host: '127.0.0.1', port: port),
      );
      request.headers.addAll(
        (arguments['headers']! as Map).cast<String, String>(),
      );
      request.bodyBytes = (arguments['body']! as Uint8List);

      await emit('dispatched', {'id': id});
      final response = await native.client.send(request);
      await emit('headers', {
        'id': id,
        'statusCode': response.statusCode,
        'reasonPhrase': response.reasonPhrase,
        'headers': response.headers,
        'contentLength': response.contentLength,
      });
      var sequence = 0;
      await for (final chunk in response.stream) {
        final acknowledgement = Completer<void>();
        native.acknowledgement = acknowledgement;
        await emit('body', {
          'id': id,
          'sequence': sequence,
          'bytes': Uint8List.fromList(chunk),
        });
        await acknowledgement.future;
        sequence++;
      }
      await emit('end', {'id': id});
    } catch (error) {
      if (active.containsKey(id)) {
        await emit('error', {
          'id': id,
          'code': 'network_error',
          'message': error.toString(),
        });
      }
    } finally {
      active.remove(id);
      native.close();
    }
  }

  messenger.setMockMethodCallHandler(channel, (call) async {
    final arguments = Map<Object?, Object?>.from(call.arguments as Map);
    final id = arguments['id']! as String;
    switch (call.method) {
      case 'start':
        final native = _NativeRequest();
        active[id] = native;
        unawaited(serve(id, arguments));
        return {'id': id};
      case 'ack':
        active[id]?.acknowledgement?.complete();
        return null;
      case 'cancel':
        active.remove(id)?.close();
        return null;
      default:
        return null;
    }
  });
  addTearDown(() async {
    for (final native in active.values) {
      native.close();
    }
    active.clear();
    messenger.setMockMethodCallHandler(channel, null);
  });
}
