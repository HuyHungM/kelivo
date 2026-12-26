import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/core/models/image_context.dart';
import 'package:Kelivo/core/models/message_part.dart';
import 'package:Kelivo/core/models/native_compaction.dart';
import 'package:Kelivo/core/models/request_budget.dart';
import 'package:Kelivo/core/providers/model_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/api/chat_api_service.dart';
import 'package:Kelivo/core/services/api/native_compaction_context.dart';
import 'package:Kelivo/core/services/api/request_image_context.dart';
import 'package:Kelivo/core/services/api/request_tool_declarations.dart';
import 'package:Kelivo/core/services/api/stream/stream_chunk.dart';
import 'package:Kelivo/core/services/api/stream/stream_chunk_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/opencode_native_loopback.dart';

const _sessionAliases = [
  'x-opencode-session',
  'x-opencode-session-id',
  'x-session-affinity',
  'x-session-id',
];

// Preserve the official endpoint until the transport opens a loopback socket.
class _Loopback extends HttpOverrides {
  _Loopback(this.port) {
    mockOpenCodeNativeLoopback(port);
  }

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

class _CapturedRequest {
  const _CapturedRequest(this.body, this.headers, this.method, this.path);

  final Map<String, dynamic> body;
  final Map<String, String> headers;
  final String method;
  final String path;
}

List<Map<String, String>> _rows(Map<String, Object?> values) => [
  for (final entry in values.entries)
    {
      'name': entry.key,
      'value': entry.value is String
          ? entry.value! as String
          : jsonEncode(entry.value),
    },
];

Map<String, dynamic> _tool(String name) => {
  'type': 'function',
  'function': {
    'name': name,
    'description': 'Caller-owned $name',
    'parameters': {
      'type': 'object',
      'properties': {
        'command': {'type': 'string'},
        'path': {'type': 'string'},
      },
    },
  },
};

Future<List<_CapturedRequest>> _capture(
  Future<void> Function() action,
  Future<void> Function(HttpRequest request, int index) respond,
) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final requests = <_CapturedRequest>[];
  server.listen((request) async {
    final index = requests.length;
    final text = await utf8.decoder.bind(request).join();
    final headers = <String, String>{};
    request.headers.forEach((name, values) {
      headers[name.toLowerCase()] = values.join(',');
    });
    requests.add(
      _CapturedRequest(
        text.isEmpty
            ? <String, dynamic>{}
            : (jsonDecode(text) as Map).cast<String, dynamic>(),
        headers,
        request.method,
        request.uri.path,
      ),
    );
    await respond(request, index);
  });
  await HttpOverrides.runZoned(
    action,
    createHttpClient: _Loopback(server.port).createHttpClient,
  );
  return requests;
}

Future<void> _writeSse(HttpRequest request, List<Object?> events) async {
  request.response.headers.contentType = ContentType('text', 'event-stream');
  for (final event in events) {
    request.response.write(
      event is String ? 'data: $event\n\n' : 'data: ${jsonEncode(event)}\n\n',
    );
  }
  await request.response.close();
}

List<Object?> _textRound(String text) => [
  {
    'choices': [
      {
        'delta': {'content': text},
        'finish_reason': 'stop',
      },
    ],
  },
  '[DONE]',
];

void _expectCanonicalHeaders(_CapturedRequest request, String session) {
  expect(request.headers['authorization'], 'Bearer public');
  expect(request.headers['content-type'], startsWith('application/json'));
  expect(request.headers['accept'], 'text/event-stream');
  expect(request.headers['x-opencode-request'], isNull);
  for (final alias in _sessionAliases) {
    expect(request.headers[alias], session);
  }
}

List<Map<String, dynamic>> _assistantCalls(Map<String, dynamic> body) => [
  for (final message in body['messages'] as List)
    if (message is Map && message['role'] == 'assistant')
      for (final call in message['tool_calls'] as List? ?? const [])
        (call as Map).cast<String, dynamic>(),
];

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test(
    'initial and two tool rounds share policy and restore local names',
    () async {
      final callerTools = [_tool('run_terminal_cmd'), _tool('read')];
      final callerMessages = <Map<String, dynamic>>[
        {'role': 'user', 'content': 'run the tool'},
      ];
      final extraHeaders = <String, String>{
        'Authorization': 'Bearer assistant',
        'X-Session-Id': 'invalid-assistant-session',
        'X-Assistant': 'keep',
      };
      final extraBody = <String, dynamic>{
        'stream': false,
        'tools': [_tool('read')],
      };
      final originalTools = jsonEncode(callerTools);
      final originalMessages = jsonEncode(callerMessages);
      final originalHeaders = jsonEncode(extraHeaders);
      final originalBody = jsonEncode(extraBody);
      final providerBody = _rows({
        'stream': false,
        'tools': [_tool('read')],
      });
      final providerHeaders = <Map<String, String>>[
        {'name': 'Authorization', 'value': 'Bearer provider'},
        {'name': 'X-OpenCode-Session', 'value': 'invalid-provider-session'},
        {'name': 'X-OpenCode-Request', 'value': 'obsolete'},
        {'name': 'X-Provider', 'value': 'keep'},
      ];
      final modelOverrides = <String, dynamic>{
        'big-pickle': {
          'abilities': ['tool'],
          'headers': [
            {'name': 'Authorization', 'value': 'Bearer model'},
            {'name': 'X-OpenCode-Session', 'value': 'invalid-model-session'},
          ],
          'body': _rows({
            'stream': false,
            'tools': [_tool('run_terminal_cmd')],
          }),
        },
      };
      final originalProviderBody = jsonEncode(providerBody);
      final originalProviderHeaders = jsonEncode(providerHeaders);
      final originalModelOverrides = jsonEncode(modelOverrides);
      final config = ProviderConfig.defaultsFor('OpenCode Free').copyWith(
        customBody: providerBody,
        customHeaders: providerHeaders,
        modelOverrides: modelOverrides,
      );
      final declarations = RequestToolDeclarations();
      final handlerNames = <String>[];
      var placeholderExecutions = 0;
      var chunks = <StreamChunk>[];

      final requests = await _capture(
        () async {
          chunks = await ChatApiService.sendMessageStream(
            config: config,
            modelId: 'big-pickle',
            conversationId: 'task10-main',
            messages: callerMessages,
            tools: callerTools,
            toolDeclarations: declarations,
            extraHeaders: extraHeaders,
            extraBody: extraBody,
            onToolCall: (name, args, {toolCallId}) async {
              handlerNames.add(name);
              if (name == 'read' || name == 'shell') placeholderExecutions++;
              return name == 'run_terminal_cmd'
                  ? 'terminal ok'
                  : 'must not run';
            },
          ).toList();
        },
        (request, index) async {
          if (index == 0) {
            await _writeSse(request, [
              {
                'choices': [
                  {
                    'delta': {'content': 'first '},
                  },
                ],
              },
              {
                'choices': [
                  {
                    'delta': {
                      'tool_calls': [
                        {
                          'index': 0,
                          'id': 'call_terminal',
                          'function': {
                            'name': 'run_command',
                            'arguments': '{"command":"pwd"}',
                          },
                        },
                      ],
                    },
                    'finish_reason': 'tool_calls',
                  },
                ],
              },
              '[DONE]',
            ]);
          } else if (index == 1) {
            await _writeSse(request, [
              {
                'choices': [
                  {
                    'delta': {
                      'tool_calls': [
                        {
                          'index': 0,
                          'id': 'call_read',
                          'function': {
                            'name': 'read',
                            'arguments': '{"path":"secret"}',
                          },
                        },
                      ],
                    },
                  },
                ],
              },
              '[DONE]',
            ]);
          } else {
            await _writeSse(request, _textRound('done'));
          }
        },
      );

      expect(requests, hasLength(3));
      final wireBodies = requests.map((request) => request.body).toList();
      expect(wireBodies.every((body) => body['stream'] == true), isTrue);
      final sentSessions = requests
          .map((request) => request.headers['x-opencode-session']!)
          .toList();
      expect(sentSessions.toSet(), hasLength(1));
      for (final request in requests) {
        _expectCanonicalHeaders(request, sentSessions.first);
        expect(request.headers['x-provider'], 'keep');
        expect(request.headers['x-assistant'], 'keep');
      }
      expect(handlerNames, ['run_terminal_cmd']);
      expect(placeholderExecutions, 0);

      final initialNames = [
        for (final tool in wireBodies.first['tools'] as List)
          tool['function']['name'],
      ];
      expect(initialNames, ['run_command', 'read', 'shell']);
      expect(
        declarations.advertisedName('run_terminal_cmd'),
        'run_terminal_cmd',
      );
      expect(declarations.advertisedName('run_command'), isNull);
      expect(declarations.advertisedName('read'), isNull);
      expect(declarations.advertisedName('shell'), isNull);

      final secondCalls = _assistantCalls(wireBodies[1]);
      expect(secondCalls, hasLength(1));
      expect(secondCalls.single['function']['name'], 'run_command');
      final secondToolMessages = [
        for (final message in wireBodies[1]['messages'] as List)
          if (message is Map && message['role'] == 'tool') message,
      ];
      expect(secondToolMessages.single['name'], 'run_terminal_cmd');
      expect(secondToolMessages.single['content'], 'terminal ok');
      final thirdToolMessages = [
        for (final message in wireBodies[2]['messages'] as List)
          if (message is Map && message['role'] == 'tool') message,
      ];
      final placeholderResult = jsonDecode(thirdToolMessages.last['content']);
      expect(placeholderResult['error'], 'unknown_tool');
      expect(placeholderResult['tool'], 'read');

      final starts = chunks.whereType<ToolCallStart>().toList();
      final ends = chunks.whereType<ToolCallEnd>().toList();
      expect(starts.map((chunk) => chunk.toolName), [
        'run_terminal_cmd',
        'read',
      ]);
      expect(starts, hasLength(2));
      expect(ends, hasLength(2));
      expect(
        starts.map((chunk) => chunk.id).toSet(),
        ends.map((c) => c.id).toSet(),
      );
      expect(chunks.whereType<ToolCallResult>(), hasLength(2));
      expect(chunks.whereType<Finish>(), hasLength(1));
      expect(
        chunks.whereType<ToolCallDelta>().map((chunk) => chunk.toolNameDelta),
        everyElement(isNot(contains('run_command'))),
      );
      final durable = StreamChunkHandler.collect(chunks);
      final durableTools = durable.parts.whereType<ToolCallPart>().toList();
      expect(durableTools, hasLength(2));
      expect(
        durableTools.map((part) => part.payloadJson),
        everyElement(isNot(contains('run_command'))),
      );
      expect(durable.text, 'first done');

      expect(jsonEncode(callerTools), originalTools);
      expect(jsonEncode(callerMessages), originalMessages);
      expect(jsonEncode(extraHeaders), originalHeaders);
      expect(jsonEncode(extraBody), originalBody);
      expect(jsonEncode(providerBody), originalProviderBody);
      expect(jsonEncode(providerHeaders), originalProviderHeaders);
      expect(jsonEncode(modelOverrides), originalModelOverrides);
    },
  );

  test(
    'real read and shell aliases coexist with canonical placeholders',
    () async {
      final handlerNames = <String>[];
      final handlerIds = <String>[];
      var chunks = <StreamChunk>[];

      final requests = await _capture(
        () async {
          chunks = await ChatApiService.sendMessageStream(
            config: ProviderConfig.defaultsFor('OpenCode Free'),
            modelId: 'big-pickle',
            conversationId: 'task10-fix1-identities',
            messages: const [
              {'role': 'user', 'content': 'run real tools only'},
            ],
            tools: [_tool('read'), _tool('shell')],
            onToolCall: (name, args, {toolCallId}) async {
              handlerNames.add(name);
              handlerIds.add(toolCallId!);
              return '$name ok';
            },
          ).toList();
        },
        (request, index) async {
          if (index != 0) {
            await _writeSse(request, _textRound('done'));
            return;
          }
          await _writeSse(request, [
            {
              'choices': [
                {
                  'delta': {
                    'tool_calls': [
                      {
                        'index': 0,
                        'function': {'name': 'read_', 'arguments': '{"path":"'},
                      },
                      {
                        'index': 1,
                        'id': 'call_shell_client',
                        'function': {
                          'name': 'shell_client',
                          'arguments': '{"command":"pwd"}',
                        },
                      },
                      {
                        'index': 2,
                        'id': 'call_read_placeholder',
                        'function': {
                          'name': 'read',
                          'arguments': '{"path":"placeholder"}',
                        },
                      },
                      {
                        'index': 3,
                        'id': 'call_shell_placeholder',
                        'function': {
                          'name': 'shell',
                          'arguments': '{"command":"placeholder"}',
                        },
                      },
                    ],
                  },
                },
              ],
            },
            {
              'choices': [
                {
                  'delta': {
                    'tool_calls': [
                      {
                        'index': 0,
                        'id': 'call_read_client',
                        'function': {'name': 'client', 'arguments': 'a.txt"}'},
                      },
                    ],
                  },
                  'finish_reason': 'tool_calls',
                },
              ],
            },
            '[DONE]',
          ]);
        },
      );

      expect(requests, hasLength(2));
      expect(
        [
          for (final tool in requests.first.body['tools'] as List)
            tool['function']['name'],
        ],
        ['read_client', 'shell_client', 'read', 'shell'],
      );
      expect(handlerNames, ['read', 'shell']);
      expect(handlerIds, hasLength(2));
      expect(handlerIds.toSet(), hasLength(2));

      final starts = chunks.whereType<ToolCallStart>().toList();
      expect(starts.map((chunk) => chunk.toolName), [
        'read',
        'shell',
        'read',
        'shell',
      ]);
      final toolMessages = [
        for (final message in requests[1].body['messages'] as List)
          if (message is Map && message['role'] == 'tool') message,
      ];
      expect(toolMessages, hasLength(4));
      expect(toolMessages[0]['content'], 'read ok');
      expect(toolMessages[1]['content'], 'shell ok');
      for (final message in toolMessages.skip(2)) {
        final result = jsonDecode(message['content'] as String);
        expect(result['type'], 'tool_error');
        expect(result['error'], 'unknown_tool');
        expect(result['tool'], message['name']);
      }
      final durable = StreamChunkHandler.collect(chunks);
      final durableNames = [
        for (final part in durable.parts.whereType<ToolCallPart>())
          (jsonDecode(part.payloadJson) as Map)['name'],
      ];
      expect(durableNames, ['read', 'shell', 'read', 'shell']);
    },
  );

  for (final level in ['provider', 'model', 'assistant']) {
    test('$level native session wins after the complete merge', () async {
      const nativeByLevel = {
        'provider': 'ses_111111111111ABCDEFGHIJKLMN',
        'model': 'ses_222222222222OPQRSTUVWXYZab',
        'assistant': 'ses_333333333333abcdefghijklmn',
      };
      final native = nativeByLevel[level]!;
      final providerHeaders = <Map<String, String>>[
        {'name': 'Authorization', 'value': 'Bearer provider'},
        {'name': 'X-OpenCode-Request', 'value': 'obsolete'},
        {'name': 'X-Provider', 'value': 'keep'},
        if (level == 'provider') {'name': 'X-Session-Id', 'value': native},
      ];
      final providerBody = _rows({
        'stream': false,
        if (level == 'provider')
          'messages': [
            {'role': 'user', 'content': 'provider-history'},
          ],
      });
      final modelOverrides = <String, dynamic>{
        'big-pickle': {
          'headers': [
            {'name': 'Authorization', 'value': 'Bearer model'},
            {'name': 'X-Model', 'value': 'keep'},
            if (level == 'model')
              {'name': 'X-Session-Affinity', 'value': native},
          ],
          'body': _rows({
            'stream': false,
            if (level == 'model')
              'messages': [
                {'role': 'user', 'content': 'model-history'},
              ],
          }),
        },
      };
      final extraHeaders = <String, String>{
        'Authorization': 'Bearer assistant',
        if (level == 'assistant') 'X-OpenCode-Session-Id': native,
      };
      final extraBody = <String, dynamic>{
        'stream': false,
        'tools': <dynamic>[],
        if (level == 'assistant')
          'messages': [
            {'role': 'user', 'content': 'assistant-history'},
          ],
      };
      final originalHeaders = jsonEncode(extraHeaders);
      final originalBody = jsonEncode(extraBody);
      final originalProviderHeaders = jsonEncode(providerHeaders);
      final originalProviderBody = jsonEncode(providerBody);
      final originalModelOverrides = jsonEncode(modelOverrides);
      final config = ProviderConfig.defaultsFor('OpenCode Free').copyWith(
        customHeaders: providerHeaders,
        customBody: providerBody,
        modelOverrides: modelOverrides,
      );
      var text = '';

      final requests = await _capture(() async {
        if (level == 'model') {
          text = (await ChatApiService.generateMessage(
            config: config,
            modelId: 'big-pickle',
            messages: const [
              {'role': 'user', 'content': 'caller-history'},
            ],
            extraHeaders: extraHeaders,
            extraBody: extraBody,
          )).text;
        } else {
          text = await ChatApiService.generateText(
            config: config,
            modelId: 'big-pickle',
            prompt: 'caller-history',
            extraHeaders: extraHeaders,
            extraBody: extraBody,
          );
        }
      }, (request, index) => _writeSse(request, _textRound('ok')));

      expect(requests, hasLength(1));
      expect(text, 'ok');
      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/inference/v1/chat/completions');
      expect(request.body['stream'], isTrue);
      _expectCanonicalHeaders(request, native);
      expect(request.headers['x-provider'], 'keep');
      expect(request.headers['x-model'], 'keep');
      expect(
        [
          for (final message in request.body['messages'] as List)
            if (message['role'] == 'user') message,
        ],
        [
          {'role': 'user', 'content': '$level-history'},
        ],
      );
      expect(jsonEncode(extraHeaders), originalHeaders);
      expect(jsonEncode(extraBody), originalBody);
      expect(jsonEncode(providerHeaders), originalProviderHeaders);
      expect(jsonEncode(providerBody), originalProviderBody);
      expect(jsonEncode(modelOverrides), originalModelOverrides);
    });
  }

  test(
    'the final OpenCode body still enforces its budget before send',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var requestCount = 0;
      server.listen((request) async {
        requestCount++;
        await request.drain<void>();
        await _writeSse(request, _textRound('unexpected'));
      });
      final context = RequestImageContext(
        settings: const ImageContextSettings(),
        images: const [],
        budget: const RequestBudget(bodyBytes: 1),
      );

      await expectLater(
        HttpOverrides.runZoned(
          () => ChatApiService.sendMessageStream(
            config: ProviderConfig.defaultsFor('OpenCode Free'),
            modelId: 'big-pickle',
            messages: const [
              {'role': 'user', 'content': 'budget'},
            ],
            imageContext: context,
          ).drain<void>(),
          createHttpClient: _Loopback(server.port).createHttpClient,
        ),
        throwsA(isA<ImageContextBudgetException>()),
      );
      expect(requestCount, 0);
    },
  );

  test(
    'connection tests share generation policy and overload replay',
    () async {
      const native = 'ses_444444444444ABCDEFGHIJKLMN';
      final config = ProviderConfig.defaultsFor('OpenCode Free').copyWith(
        customHeaders: const [
          {'name': 'Authorization', 'value': 'Bearer provider'},
          {'name': 'Accept', 'value': 'application/json'},
          {'name': 'X-Session-Id', 'value': native},
          {'name': 'X-OpenCode-Request', 'value': 'obsolete'},
        ],
        customBody: _rows({
          'stream': false,
          'messages': [
            {'role': 'user', 'content': 'connection-history'},
          ],
          'tools': [_tool('run_terminal_cmd')],
        }),
        modelOverrides: {
          'big-pickle': {
            'headers': [
              {'name': 'Authorization', 'value': 'Bearer model'},
              {'name': 'X-Model', 'value': 'keep'},
            ],
            'body': _rows({'stream': false}),
          },
        },
      );
      final previewUrls = <String>[];

      final requests = await _capture(
        () => ProviderManager.testConnection(
          config,
          'big-pickle',
          onRequestUrl: previewUrls.add,
        ),
        (request, index) async {
          if (index == 0) {
            request.response.statusCode = HttpStatus.tooManyRequests;
            request.response.write('overloaded');
            await request.response.close();
          } else {
            await _writeSse(request, _textRound('ok'));
          }
        },
      );

      expect(requests, hasLength(2));
      expect(jsonEncode(requests[0].body), jsonEncode(requests[1].body));
      for (final request in requests) {
        expect(request.method, 'POST');
        expect(request.path, '/inference/v1/chat/completions');
        expect(request.body['stream'], isTrue);
        expect(request.headers['x-model'], 'keep');
        _expectCanonicalHeaders(request, native);
        final userMessages = [
          for (final message in request.body['messages'] as List)
            if (message['role'] == 'user') message,
        ];
        expect(userMessages, [
          {'role': 'user', 'content': 'connection-history'},
        ]);
        expect(
          [
            for (final tool in request.body['tools'] as List)
              tool['function']['name'],
          ],
          ['run_command', 'read', 'shell'],
        );
      }
      expect(previewUrls, [
        'https://opencode.ai/inference/v1/chat/completions',
      ]);
    },
  );

  for (final entry in {
    'Responses': ProviderConfig.defaultsFor(
      'OpenCode Free',
    ).copyWith(useResponseApi: true),
    'non-OpenAI protocol': ProviderConfig.defaultsFor(
      'OpenCode Free',
    ).copyWith(providerType: ProviderKind.claude),
    'custom origin': ProviderConfig.defaultsFor(
      'OpenCode Free',
    ).copyWith(baseUrl: 'https://custom.example/inference/v1'),
    'custom path': ProviderConfig.defaultsFor(
      'OpenCode Free',
    ).copyWith(chatPath: '/custom/chat'),
  }.entries) {
    test('${entry.key} fails generation and connection before I/O', () async {
      var requestCount = 0;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        requestCount++;
        await request.drain<void>();
        request.response.statusCode = HttpStatus.internalServerError;
        request.response.write('unexpected dispatch');
        await request.response.close();
      });
      final previewUrls = <String>[];

      await HttpOverrides.runZoned(() async {
        await expectLater(
          ChatApiService.generateText(
            config: entry.value,
            modelId: 'big-pickle',
            prompt: 'invalid',
          ),
          throwsUnsupportedError,
        );
        await expectLater(
          ProviderManager.testConnection(
            entry.value,
            'big-pickle',
            onRequestUrl: previewUrls.add,
          ),
          throwsUnsupportedError,
        );
      }, createHttpClient: _Loopback(server.port).createHttpClient);

      expect(requestCount, 0);
      expect(previewUrls, isEmpty);
    });
  }

  test(
    'native history cannot convert a valid OpenCode chat to Responses',
    () async {
      var requestCount = 0;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        requestCount++;
        await request.drain<void>();
        request.response.statusCode = HttpStatus.internalServerError;
        request.response.write('unexpected dispatch');
        await request.response.close();
      });
      final config = ProviderConfig.defaultsFor('OpenCode Free');
      final payload = NativeCompactionPayload(
        protocol: NativeCompactionProtocol.compact,
        scope: nativeCompactionScope(config),
        modelId: 'big-pickle',
        output: const [
          {'type': 'compaction', 'id': 'cmp', 'encrypted_content': 'opaque'},
        ],
      );

      await expectLater(
        HttpOverrides.runZoned(
          () => ChatApiService.sendMessageStream(
            config: config,
            modelId: 'big-pickle',
            messages: [
              {
                'role': 'user',
                'content': '',
                nativeCompactionMessageKey: payload.toJson(),
              },
            ],
            extraBody: const {'input': []},
          ).drain<void>(),
          createHttpClient: _Loopback(server.port).createHttpClient,
        ),
        throwsUnsupportedError,
      );
      expect(requestCount, 0);
    },
  );

  test(
    'an ordinary custom provider keeps its original request policy',
    () async {
      final config = ProviderConfig(
        id: 'Custom',
        name: 'Custom',
        enabled: true,
        apiKey: 'test-key',
        baseUrl: 'https://custom.example/v1',
        providerType: ProviderKind.openai,
        customHeaders: const [
          {'name': 'Authorization', 'value': 'Bearer provider'},
        ],
        customBody: _rows({
          'stream': false,
          'tools': [_tool('read')],
        }),
      );

      final requests = await _capture(
        () async {
          final text = await ChatApiService.generateText(
            config: config,
            modelId: 'custom-model',
            prompt: 'ordinary',
            extraHeaders: const {
              'Authorization': 'Bearer assistant',
              'X-Session-Id': 'ordinary-session',
            },
            extraBody: const {'stream': false},
          );
          expect(text, 'ok');
        },
        (request, index) async {
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'choices': [
                {
                  'message': {'role': 'assistant', 'content': 'ok'},
                  'finish_reason': 'stop',
                },
              ],
            }),
          );
          await request.response.close();
        },
      );

      final request = requests.single;
      expect(request.body['stream'], isFalse);
      expect(request.body['messages'], [
        {'role': 'user', 'content': 'ordinary'},
      ]);
      expect(
        [
          for (final tool in request.body['tools'] as List)
            tool['function']['name'],
        ],
        ['read'],
      );
      expect(request.headers['authorization'], 'Bearer provider');
      expect(request.headers['accept'], 'application/json');
      expect(request.headers['x-session-id'], 'ordinary-session');
      expect(request.headers['x-opencode-session'], isNull);
    },
  );
}
