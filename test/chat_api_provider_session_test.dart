import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/core/database/business_data.dart';
import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/core/models/api_keys.dart';
import 'package:Kelivo/core/models/auto_retry_options.dart';
import 'package:Kelivo/core/providers/model_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/api/chat_api_service.dart';
import 'package:Kelivo/core/services/api/provider_request_headers.dart';
import 'package:Kelivo/core/services/api/stream/stream_chunk.dart';
import 'package:Kelivo/core/services/auth/provider_oauth_service.dart';
import 'package:Kelivo/core/services/network/provider_http_client.dart';
import 'package:Kelivo/core/services/network/provider_http_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/business_test_harness.dart';

// Keep the actual endpoint until the transport opens the connection.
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

const _commandCode = 'https://api.commandcode.ai/provider/v1';
const _commandHeader = 'CommandCode-Session-Id';
const _uuid =
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$';

ProviderConfig _zenConfig() =>
    ProviderConfig.defaultsFor('OpenCode Zen').copyWith(
      enabled: true,
      apiKey: 'test-key',
      customHeaders: const [
        {'name': 'X-OpenCode-Session', 'value': 'fixed-provider'},
        {'name': 'X-Provider', 'value': 'provider'},
      ],
      modelOverrides: const {
        'zen-model': {
          'headers': [
            {'name': 'X-OPENCODE-SESSION', 'value': 'fixed-model'},
            {'name': 'X-Model', 'value': 'model'},
          ],
        },
      },
    );

void _expectCustomHeaders(HttpHeaders headers) {
  expect(headers.value('x-provider'), 'provider');
  expect(headers.value('x-model'), 'model');
  expect(headers.value('x-assistant'), 'assistant');
}

ProviderConfig _config({
  required String baseUrl,
  ProviderKind kind = ProviderKind.openai,
  bool responses = false,
}) => ProviderConfig(
  id: 'Custom',
  name: 'Custom',
  enabled: true,
  apiKey: 'test-key',
  baseUrl: baseUrl,
  providerType: kind,
  useResponseApi: responses,
);

const _reply = {
  'data': [
    {
      'id': 'test-model',
      'index': 0,
      'embedding': [0.1],
    },
  ],
  'choices': [
    {
      'message': {'role': 'assistant', 'content': 'ok'},
      'finish_reason': 'stop',
    },
  ],
  'content': [
    {'type': 'text', 'text': 'ok'},
  ],
  'output': [
    {
      'type': 'message',
      'role': 'assistant',
      'content': [
        {'type': 'output_text', 'text': 'ok'},
      ],
    },
  ],
};

typedef _CapturedRequest = ({String path, HttpHeaders headers, String body});

Future<List<_CapturedRequest>> _captureRequests(
  Future<void> Function() send, {
  int statusCode = HttpStatus.ok,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final requests = <_CapturedRequest>[];
  server.listen((request) async {
    requests.add((
      path: request.uri.path,
      headers: request.headers,
      body: await utf8.decoder.bind(request).join(),
    ));
    request.response.statusCode = statusCode;
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(_reply));
    await request.response.close();
  });
  await HttpOverrides.runZoned(
    send,
    createHttpClient: _Loopback(server.port).createHttpClient,
  );
  return requests;
}

void main() {
  test('OpenCode identity uses only the exact stable ID, not name or host', () {
    final config = ProviderConfig.defaultsFor('OpenCode Free');
    for (final id in ['Custom', 'OpenCode Free Custom', ' OpenCode Free']) {
      final custom = config.copyWith(id: id, name: 'OpenCode Free');
      expect(providerSessionHeaders(custom, conversationId: 'chat'), isNull);
      expect(providerDefaultHeaders(custom), isEmpty);
    }
    for (final id in ['OpenCode Free', 'opencode free', 'OPENCODE FREE']) {
      final builtin = config.copyWith(id: id, name: 'Renamed by user');
      final headers = providerSessionHeaders(builtin, conversationId: 'chat')!;
      final session = headers['x-opencode-session']!;
      expect(session, matches(r'^ses_[0-9a-f]{12}[0-9A-Za-z]{14}$'));
      expect(headers, {
        'x-opencode-session': session,
        'x-opencode-session-id': session,
        'x-session-affinity': session,
        'x-session-id': session,
      });
      expect(providerDefaultHeaders(builtin), {
        'User-Agent': 'opencode/latest/2.0.26/cli',
        'x-opencode-client': 'cli',
        'x-opencode-project': 'global',
      });
    }
    for (final host in [
      'opencode.ai',
      'opencode.ai.example.com',
      'fakeopencode.ai',
    ]) {
      final custom = _config(baseUrl: 'https://$host/inference/v1');
      expect(providerSessionHeaders(custom, conversationId: 'chat'), isNull);
      expect(providerDefaultHeaders(custom), isEmpty);
    }
  });

  test('OpenCode Zen resolves an authoritative session by exact ID', () {
    final config = ProviderConfig.defaultsFor('OpenCode Zen');
    expect(providerSessionHeaders(config, conversationId: 'chat-a'), {
      'x-opencode-session': 'chat-a',
    });
    for (final id in ['Custom', 'OpenCode Zen Custom', ' OpenCode Zen']) {
      final custom = config.copyWith(id: id, name: 'OpenCode Zen');
      expect(providerSessionHeaders(custom, conversationId: 'chat-a'), isNull);
    }
    for (final id in ['OpenCode Zen', 'opencode zen', 'OPENCODE ZEN']) {
      final headers = providerSessionHeaders(
        config.copyWith(id: id, name: 'Renamed by user'),
        conversationId: 'chat-a',
        extraHeaders: const {
          'x-opencode-session': 'override',
          'X-OpenCode-Session': 'another override',
          'X-Custom': 'keep',
        },
      );
      expect(headers, {'x-opencode-session': 'chat-a', 'X-Custom': 'keep'});
    }
    final generated = providerSessionHeaders(config, conversationId: '  ')!;
    expect(generated.keys, ['x-opencode-session']);
    expect(generated.values.single, matches(_uuid));
    expect(providerDefaultHeaders(config), isEmpty);
  });

  test('OpenCode Zen chat uses its API key and stable sessions', () async {
    final config = _zenConfig();
    final requests = await _captureRequests(() async {
      for (final id in ['chat-a', 'chat-a', 'chat-b']) {
        final result = await ChatApiService.generateText(
          config: config,
          modelId: 'zen-model',
          prompt: 'hello',
          conversationId: id,
          extraHeaders: const {
            'x-opencode-session': 'override',
            'X-Assistant': 'assistant',
          },
        );
        expect(result, 'ok');
      }
    });

    expect(requests, hasLength(3));
    for (final request in requests) {
      expect(request.path, '/inference/openai/v1/chat/completions');
      expect(request.headers.value('authorization'), 'Bearer test-key');
      expect(request.headers.value('x-opencode-client'), isNull);
      _expectCustomHeaders(request.headers);
      final body = jsonDecode(request.body) as Map;
      expect(body['model'], 'zen-model');
      expect(body['stream'], isNot(true));
      expect(body['messages'], [
        {'role': 'user', 'content': 'hello'},
      ]);
    }
    expect(
      requests.map((request) => request.headers.value('x-opencode-session')),
      ['chat-a', 'chat-a', 'chat-b'],
    );
  });

  test('custom providers keep their saved session header precedence', () async {
    final requests = await _captureRequests(() async {
      await ChatApiService.generateText(
        config: _zenConfig().copyWith(id: 'OpenCode Zen Custom'),
        modelId: 'zen-model',
        prompt: 'hello',
        conversationId: 'chat-a',
        extraHeaders: const {'x-opencode-session': 'assistant'},
      );
    });
    expect(requests.single.headers.value('x-opencode-session'), 'fixed-model');
  });

  final grok = ProviderConfig(
    id: 'account',
    name: 'Grok',
    enabled: true,
    apiKey: '',
    keyManagement: const KeyManagementConfig(),
    baseUrl: OAuthProvider.grok.baseUrl,
    oauthProvider: OAuthProvider.grok,
    oauthCredentials: ProviderOAuthCredentials(
      accessToken: 'test-access',
      refreshToken: 'test-refresh',
      expiresAt: DateTime.utc(2100),
      sessionId: 'test-session',
    ),
  );
  final rejected = throwsA(
    isA<ProviderOAuthException>().having(
      (error) => error.kind,
      'failure',
      ProviderOAuthFailure.requestRejected,
    ),
  );

  test(
    'Nous rejects stale utility choices and paid model overrides before dispatch',
    () async {
      final harness = await createBusinessTestHarness(
        initial: {'request_log_enabled_v1': false},
      );
      final settings = SettingsProvider(harness.preferences);
      addTearDown(settings.dispose);
      await settings.loaded;
      final config = ProviderConfig.defaultsFor(nousProviderId).copyWith(
        enabled: true,
        oauthCredentials: grok.oauthCredentials,
        models: ['nous/welcome', 'alias'],
        oauthModelsClientVersion: nousFreeCatalogVersion,
        modelOverrides: {
          'alias': {'apiModelId': 'paid'},
        },
      );
      await settings.setProviderConfig(config.id, config);
      final sent = await _captureRequests(() async {
        for (final model in ['paid', 'alias', 'nous/welcome']) {
          await expectLater(
            ChatApiService.generateText(
              config: config,
              modelId: model,
              prompt: 'title',
              extraBody: model == 'nous/welcome' ? {'model': 'paid'} : null,
            ),
            rejected,
          );
        }
        expect(
          await ChatApiService.generateText(
            config: config,
            modelId: 'nous/welcome',
            prompt: 'title',
          ),
          'ok',
        );
      });
      expect(jsonDecode(sent.single.body)['model'], 'nous/welcome');
    },
  );

  test(
    'Nous and Free auth conflicts cannot use a copied account or an API key',
    () async {
      final harness = await createBusinessTestHarness(
        initial: {'request_log_enabled_v1': false},
      );
      final settings = SettingsProvider(harness.preferences);
      addTearDown(settings.dispose);
      await settings.loaded;
      final service = ProviderOAuthService.instance;
      const free = 'OpenCode Free';
      const nous = 'Nous Research';
      final account = ProviderConfig.defaultsFor(nous).copyWith(
        id: 'oauth_nous_saved',
        enabled: true,
        oauthCredentials: grok.oauthCredentials,
      );
      final api = _config(baseUrl: 'https://example.test/v1');
      await settings.setProviderConfig(account.id, account);
      await settings.setProviderConfig(api.id, api);
      for (final (key, value) in [
        (nous, account),
        (
          free,
          ProviderConfig.defaultsFor(free).copyWith(
            oauthProvider: OAuthProvider.nous,
            oauthCredentials: grok.oauthCredentials,
          ),
        ),
        (free, account),
        ('oauth_nous_copy', account),
        ('copy', account.copyWith(id: nous)),
        (nous, api),
        (nous, grok),
        ('copy', api.copyWith(id: nous)),
        ('copy', account.copyWith(id: free)),
      ]) {
        await settings.setProviderConfig(key, value);
        final stored = settings.getProviderConfig(key);
        expect(stored.id, key);
        final blocked = await _captureRequests(() async {
          await expectLater(service.resolve(stored), rejected);
          expect(() => providerHttpClient(stored), rejected);
          await expectLater(ProviderManager.listModels(stored), rejected);
          await expectLater(
            ChatApiService.generateText(
              config: stored,
              modelId: 'test-model',
              prompt: 'hello',
            ),
            rejected,
          );
          await expectLater(
            service.login(
              provider: value.oauthProvider ?? OAuthProvider.nous,
              providerId: stored.id,
              cancellation: OAuthCancellation(),
              onPrompt: (_) => fail('Conflicting identity cannot start login'),
              launcher: (_) async => false,
            ),
            rejected,
          );
        });
        expect(blocked, isEmpty);
        await service.logout(stored.id);
        expect(settings.getProviderConfig(key).toJson(), stored.toJson());
        expect(
          settings.getProviderConfig(account.id).toJson(),
          account.toJson(),
        );
      }
      expect((await service.resolve(account)).id, account.id);
      expect((await service.resolve(api)).id, api.id);
      expect(settings.getProviderConfig(account.id).toJson(), account.toJson());
    },
  );

  for (final operation in ['discovery', 'chat', 'refresh', 'login']) {
    test(
      'stored Zen OAuth conflict blocks $operation without losing provider data',
      () async {
        final custom = ProviderConfig.defaultsFor(
          'OpenAI Custom',
        ).copyWith(enabled: true, models: ['saved-model']);
        final harness = await createBusinessTestHarness(
          initial: {
            'provider_configs_v1': jsonEncode({custom.id: custom.toJson()}),
            'request_log_enabled_v1': false,
          },
        );
        final conflict = _zenConfig().copyWith(
          oauthProvider: OAuthProvider.grok,
          oauthCredentials: grok.oauthCredentials,
        );
        // Simulate a row already on disk before restore validation was added.
        await harness.repository.upsertEntity(
          BusinessEntityKind.provider,
          BusinessEntityValue(
            id: conflict.id,
            sortOrder: 1,
            payload: jsonEncode(conflict.toJson()),
          ),
        );
        final settings = SettingsProvider(
          BusinessPreferences(harness.repository),
        );
        addTearDown(settings.dispose);
        await settings.loaded;
        final stored = settings.providerConfigs[conflict.id]!;
        expect(stored.toJson(), conflict.toJson());
        expect(settings.providerConfigs[custom.id]?.toJson(), custom.toJson());

        final requests = await _captureRequests(() async {
          final request = switch (operation) {
            'discovery' => ProviderManager.listModels(stored),
            'chat' => ChatApiService.generateText(
              config: stored,
              modelId: 'zen-model',
              prompt: 'hello',
            ),
            'login' => ProviderOAuthService.instance.login(
              provider: OAuthProvider.grok,
              providerId: stored.id,
              cancellation: OAuthCancellation(),
              onPrompt: (_) => fail('Zen cannot prompt for OAuth'),
              launcher: (_) async => false,
            ),
            _ => ProviderOAuthService.instance.resolve(stored, force: true),
          };
          await expectLater(request, rejected);
        });
        expect(requests, isEmpty);
        final updated = custom.copyWith(name: 'Renamed');
        await settings.setProviderConfig(custom.id, updated);
        final reloaded = SettingsProvider(
          BusinessPreferences(harness.repository),
        );
        addTearDown(reloaded.dispose);
        await reloaded.loaded;
        expect(
          reloaded.providerConfigs[conflict.id]?.toJson(),
          conflict.toJson(),
        );
        expect(reloaded.providerConfigs[custom.id]?.toJson(), updated.toJson());
      },
    );
  }

  group('stored Zen duplicate', () {
    const zen = 'OpenCode Zen';
    late BusinessPreferences prefs;
    late SettingsProvider settings;

    setUp(() async {
      final harness = await createBusinessTestHarness(
        initial: {'request_log_enabled_v1': false},
      );
      // Seed the built-ins first so loading and rollback see the same mismatched JSON.
      final initial = SettingsProvider(harness.preferences);
      addTearDown(initial.dispose);
      await initial.loaded;
      await harness.preferences.setString(
        'provider_configs_v1',
        jsonEncode({
          for (final entry in initial.providerConfigs.entries)
            entry.key: entry.value.toJson(),
          grok.id: grok.toJson(),
          zen: grok.toJson(),
        }),
      );
      prefs = BusinessPreferences(harness.repository);
      settings = SettingsProvider(prefs);
      addTearDown(settings.dispose);
      await settings.loaded;
    });

    test(
      'blocks discovery, chat, refresh and reconnect only for Zen',
      () async {
        final stored = settings.getProviderConfig(zen);
        final service = ProviderOAuthService.instance;
        final blocked = await _captureRequests(() async {
          await expectLater(ProviderManager.listModels(stored), rejected);
          await expectLater(
            ChatApiService.generateText(
              config: stored,
              modelId: 'test-model',
              prompt: 'hello',
            ),
            rejected,
          );
          await expectLater(service.resolve(stored, force: true), rejected);
          await expectLater(
            service.login(
              provider: OAuthProvider.grok,
              providerId: stored.id,
              cancellation: OAuthCancellation(),
              onPrompt: (_) => fail('Zen cannot prompt for OAuth'),
              launcher: (_) async => false,
            ),
            rejected,
          );
        });
        expect(blocked, isEmpty);
        expect(stored.toJson(), grok.copyWith(id: zen).toJson());

        final genuine = settings.getProviderConfig(grok.id);
        final allowed = await _captureRequests(() async {
          final models = await ProviderManager.listModels(genuine);
          expect(models.single.id, 'test-model');
          expect(
            await ChatApiService.generateText(
              config: genuine,
              modelId: models.single.id,
              prompt: 'hello',
            ),
            'ok',
          );
        });
        expect(
          allowed.map((request) => request.path),
          unorderedEquals(['/v1/models-v2', '/v1/models', '/v1/responses']),
        );
        for (final request in allowed) {
          expect(request.headers.value('authorization'), 'Bearer test-access');
        }
        expect(settings.getProviderConfig(grok.id).toJson(), grok.toJson());
      },
    );

    test('saving a copied OAuth row keeps the selected Zen key', () async {
      await settings.setProviderConfig(zen, grok);
      final saved = settings.getProviderConfig(zen);
      await expectLater(ProviderOAuthService.instance.resolve(saved), rejected);
      expect(saved.toJson(), grok.copyWith(id: zen).toJson());
      expect(settings.getProviderConfig(grok.id).toJson(), grok.toJson());
    });

    test('failed save cannot restore the copied account ID', () async {
      final original = prefs.getString('provider_configs_v1')!;
      expect(jsonDecode(original)[zen]['id'], grok.id);
      await prefs.runWithRestoreWriteFence(() async {
        final edit = settings
            .getProviderConfig(zen)
            .copyWith(name: 'Failed edit');
        await expectLater(
          settings.setProviderConfig(zen, edit),
          throwsStateError,
        );
      });
      final restored = settings.getProviderConfig(zen);
      await expectLater(
        ProviderOAuthService.instance.resolve(restored),
        rejected,
      );
      expect(restored.toJson(), grok.copyWith(id: zen).toJson());
      expect(settings.getProviderConfig(grok.id).toJson(), grok.toJson());
      expect(prefs.getString('provider_configs_v1'), original);
    });
  });

  for (final status in [HttpStatus.unauthorized, HttpStatus.forbidden]) {
    test('OpenCode Zen $status does not fall back to OpenCode Free', () async {
      final requests = await _captureRequests(() async {
        await expectLater(
          ChatApiService.generateText(
            config: _zenConfig(),
            modelId: 'zen-model',
            prompt: 'hello',
            conversationId: 'chat-a',
          ),
          throwsA(
            isA<ProviderHttpException>().having(
              (e) => e.statusCode,
              'status',
              status,
            ),
          ),
        );
      }, statusCode: status);

      expect(requests, hasLength(1));
      expect(requests.single.path, '/inference/openai/v1/chat/completions');
    });
  }

  test(
    'merged native session wins and conflicting aliases cannot split it',
    () {
      const native = 'ses_123456789abc0123456789ABCD';
      final supplied = <String, String>{
        'X-OpenCode-Session': native,
        'X-SESSION-ID': 'conflict',
        'X-OpenCode-Request': 'obsolete',
        'X-Unrelated': 'keep',
      };
      final original = Map.of(supplied);
      final headers = providerSessionHeaders(
        ProviderConfig.defaultsFor('OpenCode Free'),
        conversationId: 'chat',
        extraHeaders: supplied,
      )!;
      expect(headers, {
        'x-opencode-session': native,
        'x-opencode-session-id': native,
        'x-session-affinity': native,
        'x-session-id': native,
      });
      expect(supplied, original);
    },
  );

  test('OAuth and OpenRouter header behavior remains unchanged', () {
    final config = _config(baseUrl: 'https://custom.example/v1');
    final extras = {'X-Custom': 'keep'};
    expect(providerSessionHeaders(config, extraHeaders: extras), same(extras));
    for (final oauth in [
      OAuthProvider.chatgpt,
      OAuthProvider.grok,
      OAuthProvider.claude,
    ]) {
      expect(
        providerSessionHeaders(
          config.copyWith(oauthProvider: oauth),
          conversationId: 'chat',
          extraHeaders: extras,
        ),
        {
          if (oauth == OAuthProvider.chatgpt) ...{
            'session-id': 'chat',
            'thread-id': 'chat',
            'x-client-request-id': 'chat',
          },
          if (oauth == OAuthProvider.grok) 'x-grok-conv-id': 'chat',
          if (oauth == OAuthProvider.claude) 'X-Claude-Code-Session-Id': 'chat',
          ...extras,
        },
      );
    }
    expect(providerDefaultHeaders(ProviderConfig.defaultsFor('OpenRouter')), {
      'HTTP-Referer': 'https://github.com/Chevey339/kelivo',
      'X-OpenRouter-Title': 'Kelivo',
      'X-OpenRouter-Categories': 'general-chat',
    });
  });

  test(
    'imported Command Code IDs are stable and fit the header limit',
    () async {
      final config = _config(baseUrl: _commandCode);
      final longest = 'x' * 256;
      final ids = [
        longest,
        '${longest}a',
        '${longest}b',
        '对话',
        '对话',
        'chat\n1',
        'chat-a',
        'chat-a ',
        ' chat-a',
        'chat-a ',
      ];
      final requests = await _captureRequests(() async {
        for (final id in ids) {
          await ChatApiService.generateText(
            config: config,
            modelId: 'test-model',
            prompt: 'hello',
            conversationId: id,
            extraHeaders: {'X-Conversation-Id': id},
          );
        }
      });
      final sessions = requests
          .map((r) => r.headers.value(_commandHeader))
          .toList();
      expect(sessions, everyElement(matches(r'^[ -~]{1,256}$')));
      expect(sessions.first, longest);
      expect(sessions[1], isNot(sessions[2]));
      expect(sessions[3], sessions[4]);
      expect(sessions[6], 'chat-a');
      expect(sessions[7], sessions[9]);
      expect(sessions.toSet(), hasLength(ids.toSet().length));
      expect(requests[3].headers.value('X-Conversation-Id'), sessions[3]);
    },
  );

  test('other hosts and non-text routes get no Command Code session', () async {
    SharedPreferences.setMockInitialValues({});
    final configs = [
      for (final url in [
        'https://api.commandcode.ai.example.com/provider/v1',
        'https://fakeapi.commandcode.ai/provider/v1',
        'https://api.commandcode.ai/v1',
        'http://api.commandcode.ai/provider/v1',
        'https://api.commandcode.ai:8443/provider/v1',
      ])
        _config(baseUrl: url),
      for (final path in [
        '/systemone',
        '/images/generations',
        '/responses/compact',
      ])
        _config(baseUrl: _commandCode).copyWith(chatPath: path),
    ];
    final requests = await _captureRequests(() async {
      for (final config in configs) {
        await ChatApiService.generateText(
          config: config,
          modelId: 'test-model',
          prompt: 'hello',
          conversationId: 'chat-a',
        );
        await ProviderManager.testConnection(config, 'test-model');
      }
      final provider = _config(baseUrl: _commandCode).copyWith(
        modelOverrides: const {
          'embed-model': {'type': 'embedding'},
        },
      );
      await ProviderManager.testConnection(provider, 'embed-model');
      await ProviderManager.listModels(provider);
    });
    expect(requests, hasLength(2 * configs.length + 2));
    expect(
      requests.map((r) => r.headers.value(_commandHeader)),
      everyElement(isNull),
    );
  });

  group('Command Code', () => _testSessions(_commandCode, _commandHeader));
  group('OpenCode Zen', () {
    for (final stream in [true, false]) {
      _testSessionRetries(
        _zenConfig(),
        'x-opencode-session',
        modelId: 'zen-model',
        stream: stream,
      );
    }
  });
}

void _testSessions(String baseUrl, String header) {
  for (final route in [
    (kind: ProviderKind.openai, responses: false, path: 'chat/completions'),
    (kind: ProviderKind.openai, responses: true, path: 'responses'),
    (kind: ProviderKind.claude, responses: false, path: 'messages'),
  ]) {
    test(
      '${route.path} uses stable conversation IDs and separate task IDs',
      () async {
        final config = _config(
          baseUrl: baseUrl,
          kind: route.kind,
          responses: route.responses,
        );
        final requests = await _captureRequests(() async {
          for (final id in ['chat-a', 'chat-a', 'chat-b', null, '  ']) {
            final result = await ChatApiService.generateText(
              config: config,
              modelId: 'test-model',
              prompt: 'hello',
              conversationId: id,
            );
            expect(result, 'ok');
          }
          final manual = config.copyWith(
            customHeaders: [
              {'name': header.toUpperCase(), 'value': 'manual'},
            ],
            modelOverrides: {
              if (baseUrl == _commandCode)
                'test-model': {
                  'headers': [
                    {'name': header.toLowerCase(), 'value': 'model'},
                  ],
                },
            },
          );
          await ChatApiService.generateText(
            config: manual,
            extraHeaders: {header: 'assistant', 'X-Conversation-Id': 'chat-a'},
            modelId: 'test-model',
            prompt: 'hello',
            conversationId: 'chat-a',
          );
          if (baseUrl == _commandCode) {
            await ProviderManager.testConnection(config, 'test-model');
            await ProviderManager.testConnection(manual, 'test-model');
          }
        });
        final headers = requests.map((r) => r.headers.value(header)).toList();
        expect(headers.take(3), ['chat-a', 'chat-a', 'chat-b']);
        expect(requests[5].headers.value('X-Conversation-Id'), 'chat-a');
        expect(headers[5], baseUrl == _commandCode ? 'chat-a' : 'manual');
        final generated = [headers[3], headers[4], ...headers.skip(6)];
        expect(generated, hasLength(baseUrl == _commandCode ? 4 : 2));
        expect(generated, everyElement(matches(_uuid)));
        expect(generated.toSet(), hasLength(generated.length));
        expect(
          requests.map((r) => r.path),
          everyElement('${Uri.parse(baseUrl).path}/${route.path}'),
        );
      },
    );
  }

  _testSessionRetries(_config(baseUrl: baseUrl), header);
}

void _testSessionRetries(
  ProviderConfig config,
  String header, {
  String modelId = 'test-model',
  bool stream = true,
}) {
  for (final conversationId in [
    'chat-a',
    null,
    if (header == 'x-opencode-session') '  ',
  ]) {
    test(
      '${stream ? 'stream' : 'non-stream'} tool follow-up and retry reuse session $conversationId',
      () async {
        final headers = <HttpHeaders>[];
        var toolCalls = 0;
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((request) async {
          headers.add(request.headers);
          await request.drain<void>();
          // Retry both the initial model round and the tool follow-up round.
          if (headers.length == 1 || headers.length == 3) {
            request.response.statusCode = 429;
            request.response.write('retry');
          } else {
            request.response.headers.contentType = stream
                ? ContentType('text', 'event-stream')
                : ContentType.json;
            final toolRound = headers.length == 2;
            final delta = toolRound
                ? {
                    'tool_calls': [
                      {
                        'index': 0,
                        'id': 'call_1',
                        'type': 'function',
                        'function': {'name': 'get_time', 'arguments': '{}'},
                      },
                    ],
                  }
                : {'content': 'ok'};
            final event = {
              'choices': [
                {
                  'index': 0,
                  if (stream)
                    'delta': delta
                  else
                    'message': {'role': 'assistant', ...delta},
                  'finish_reason': toolRound ? 'tool_calls' : 'stop',
                },
              ],
            };
            request.response.write(
              stream
                  ? 'data: ${jsonEncode(event)}\n\ndata: [DONE]\n\n'
                  : jsonEncode(event),
            );
          }
          await request.response.close();
        });
        final chunks = await HttpOverrides.runZoned(
          () => ChatApiService.sendMessageStream(
            config: config,
            modelId: modelId,
            stream: stream,
            extraHeaders: const {'X-Assistant': 'assistant'},
            conversationId: conversationId,
            messages: const [
              {'role': 'user', 'content': 'hello'},
            ],
            tools: const [
              {
                'type': 'function',
                'function': {
                  'name': 'get_time',
                  'parameters': {
                    'type': 'object',
                    'properties': <String, dynamic>{},
                  },
                },
              },
            ],
            onToolCall: (name, args, {toolCallId}) async {
              toolCalls++;
              return '12:34';
            },
            retryOverride: AutoRetryOptions(
              enabled: true,
              maxRetries: 2,
              initialDelayMs: 0,
              multiplier: 1,
              maxDelayMs: 0,
              jitter: false,
              retryOnNetworkError: true,
              retryStatusCodes: {429},
              retryKeywords: const [],
              stopKeywords: const [],
            ),
          ).toList(),
          createHttpClient: _Loopback(server.port).createHttpClient,
        );
        expect(headers, hasLength(4));
        final sessions = headers.map((h) => h.value(header));
        if (conversationId == null || conversationId.trim().isEmpty) {
          expect(sessions.first, matches(_uuid));
        } else {
          expect(sessions.first, conversationId);
        }
        expect(sessions, everyElement(sessions.first));
        if (header == 'x-opencode-session') {
          headers.forEach(_expectCustomHeaders);
        }
        expect(toolCalls, 1);
        expect(chunks.whereType<TextDelta>().map((e) => e.text).join(), 'ok');
      },
    );
  }
}
