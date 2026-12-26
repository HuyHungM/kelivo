import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/core/providers/model_provider.dart';
import 'package:Kelivo/core/models/media_creation.dart';
import 'package:Kelivo/core/services/media/media_models.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/model_catalog/catalog_entry.dart';
import 'package:Kelivo/core/services/model_catalog/model_catalog_service.dart';
import 'package:Kelivo/core/services/model_spec/model_list_metadata_cache.dart';
import 'package:Kelivo/core/services/model_spec/model_spec_resolver.dart';
import 'package:Kelivo/core/database/business_settings_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/opencode_native_loopback.dart';

class _OfficialLoopback extends HttpOverrides {
  _OfficialLoopback(this.port) {
    mockOpenCodeNativeLoopback(port);
  }

  final int port;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _OfficialClient(
    super.createHttpClient(context)..findProxy = (_) => 'DIRECT',
    port,
  );
}

class _OfficialClient implements HttpClient {
  _OfficialClient(this.inner, this.port);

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
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    SharedPreferences.setMockInitialValues({});
    ModelCatalogService.instance.debugSetData(
      ModelCatalogData(
        schemaVersion: kModelCatalogSchemaVersion,
        generatedAt: DateTime.utc(2026),
        providers: const {},
      ),
    );
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test(
    'OpenCode discovery filters rows and persisted metadata identically',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var discoveryAttempts = 0;
      var discoveryBody = '';
      late String method;
      late String path;
      late Map<String, String> headers;
      server.listen((request) async {
        discoveryAttempts++;
        method = request.method;
        path = request.uri.path;
        headers = {};
        request.headers.forEach((name, values) {
          headers[name.toLowerCase()] = values.join(',');
        });
        discoveryBody = await utf8.decoder.bind(request).join();
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode({
            'data': [
              {'id': 'big-pickle', 'context_length': 1234},
              {'id': 'sample-free'},
              {'id': 'big-pickle', 'context_length': 1234},
              {'id': 'sample-free'},
              {'id': ''},
              {'id': 'BIG-PICKLE'},
              {'id': 'SAMPLE-FREE'},
              {'id': 'sample-free-extra'},
              {'id': 'almostfree'},
              {'id': 'deepseek-v4-flash-free'},
            ],
          }),
        );
        await request.response.close();
      });
      final cfg = ProviderConfig.defaultsFor('opencode free');
      await ModelListMetadataCache.instance.clearProvider(cfg.id);

      final models = await HttpOverrides.runZoned(
        () => ProviderManager.listModels(cfg),
        createHttpClient: _OfficialLoopback(server.port).createHttpClient,
      );

      final ids = models.map((model) => model.id).toList();
      expect(ids, ['big-pickle', 'sample-free']);
      expect(ids, isNot(contains('deepseek-v4-flash-free')));
      expect(discoveryBody, isEmpty);
      expect(discoveryAttempts, 1);
      expect(method, 'GET');
      expect(path, '/inference/v1/models');
      expect(headers['content-type'], contains('application/json'));
      expect(headers['authorization'], 'Bearer public');
      expect(headers['x-opencode-session'], isNotEmpty);
      expect(headers['x-opencode-session-id'], headers['x-opencode-session']);
      expect(headers['x-session-affinity'], headers['x-opencode-session']);
      expect(headers['x-session-id'], headers['x-opencode-session']);
      expect(
        ModelListMetadataCache.instance.lookup(cfg, 'deepseek-v4-flash-free'),
        isNull,
      );
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(
        BusinessKeyRegistry.modelListMetadataCacheKey,
      );
      expect(raw, isNotNull, reason: 'stored keys: ${prefs.getKeys()}');
      final stored = jsonDecode(raw!) as Map;
      final provider = stored[cfg.id] as Map;
      final persisted = provider['models'] as Map;
      expect(persisted.keys.toList(), ids);
      expect((persisted['big-pickle'] as Map)['context_window'], 1234);
    },
  );

  test(
    'malformed and overloaded OpenCode discovery does not retry or seed',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var attempts = 0;
      var malformed = true;
      server.listen((request) async {
        attempts++;
        expect(await utf8.decoder.bind(request).join(), isEmpty);
        request.response.headers.contentType = ContentType.json;
        if (malformed) {
          request.response.write(jsonEncode({'data': 'not-a-list'}));
        } else {
          request.response.statusCode = HttpStatus.tooManyRequests;
          request.response.write('overloaded');
        }
        await request.response.close();
      });
      final cfg = ProviderConfig.defaultsFor('OPENCODE FREE');
      await ModelListMetadataCache.instance.clearProvider(cfg.id);

      await HttpOverrides.runZoned(() async {
        await expectLater(
          ProviderManager.listModels(cfg),
          throwsFormatException,
        );
        malformed = false;
        await expectLater(
          ProviderManager.listModels(cfg),
          throwsA(
            isA<HttpException>().having(
              (error) => error.message,
              'message',
              contains('HTTP 429'),
            ),
          ),
        );
      }, createHttpClient: _OfficialLoopback(server.port).createHttpClient);

      expect(attempts, 2);
      expect(ModelListMetadataCache.instance.lookup(cfg, 'big-pickle'), isNull);
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(
        BusinessKeyRegistry.modelListMetadataCacheKey,
      );
      final stored = raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map;
      expect(stored[cfg.id], isNull);
    },
  );

  test('OpenRouter discovery preserves its previous header behavior', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    late Map<String, String> headers;
    server.listen((request) async {
      if (request.uri.path == '/api/v1/models') {
        headers = {};
        request.headers.forEach((name, values) {
          headers[name.toLowerCase()] = values.join(',');
        });
      }
      expect(await utf8.decoder.bind(request).join(), isEmpty);
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode({'data': []}));
      await request.response.close();
    });
    final cfg = ProviderConfig(
      id: 'OpenRouter',
      name: 'OpenRouter',
      enabled: true,
      apiKey: 'router-key',
      baseUrl: 'https://openrouter.ai/api/v1',
      providerType: ProviderKind.openai,
      customHeaders: const [
        {'name': 'X-Custom', 'value': 'kept'},
      ],
    );

    await HttpOverrides.runZoned(
      () => ProviderManager.listModels(cfg),
      createHttpClient: _OfficialLoopback(server.port).createHttpClient,
    );

    expect(headers['authorization'], 'Bearer router-key');
    expect(headers['x-custom'], 'kept');
    expect(headers['http-referer'], isNull);
    expect(headers['x-openrouter-title'], isNull);
    expect(headers['x-openrouter-categories'], isNull);
    expect(headers['x-opencode-session'], isNull);
  });

  test('a custom provider at the OpenCode URL remains unfiltered', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    late Map<String, String> headers;
    server.listen((request) async {
      headers = {};
      request.headers.forEach((name, values) {
        headers[name.toLowerCase()] = values.join(',');
      });
      expect(await utf8.decoder.bind(request).join(), isEmpty);
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'data': [
            {'id': 'deepseek-v4-flash-free'},
            {'id': 'BIG-PICKLE'},
            {'id': 'sample-free-extra'},
            {'id': 'ordinary'},
          ],
        }),
      );
      await request.response.close();
    });
    final cfg = ProviderConfig(
      id: 'OpenCode Free custom',
      name: 'Custom',
      enabled: true,
      apiKey: 'custom-key',
      baseUrl: 'https://opencode.ai/inference/v1',
      providerType: ProviderKind.openai,
    );

    final models = await HttpOverrides.runZoned(
      () => ProviderManager.listModels(cfg),
      createHttpClient: _OfficialLoopback(server.port).createHttpClient,
    );

    expect(models.map((model) => model.id), [
      'deepseek-v4-flash-free',
      'BIG-PICKLE',
      'sample-free-extra',
      'ordinary',
    ]);
    expect(headers['authorization'], 'Bearer custom-key');
    expect(headers['x-opencode-session'], isNull);
  });

  test(
    'Vertex publisher pages retain model names, limits, and media-only entries',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var pages = 0;
      server.listen((request) async {
        pages++;
        expect(request.uri.path, '/proxy/v1beta1/publishers/google/models');
        expect(request.headers.value('authorization'), 'Bearer test-key');
        request.response.headers.contentType = ContentType.json;
        if (request.uri.queryParameters['pageToken'] == null) {
          request.response.write(
            jsonEncode({
              'publisherModels': [
                {
                  'name': 'publishers/google/models/gemini-3-pro',
                  'displayName': 'Gemini Pro',
                  'inputTokenLimit': 123456,
                },
              ],
              'nextPageToken': 'page+2',
            }),
          );
        } else {
          expect(request.uri.queryParameters['pageToken'], 'page+2');
          request.response.write(
            jsonEncode({
              'publisherModels': [
                {
                  'name': 'publishers/google/models/veo-3.1-generate-001',
                  'supportedGenerationMethods': ['predictLongRunning'],
                },
              ],
            }),
          );
        }
        await request.response.close();
      });
      final cfg = ProviderConfig(
        id: 'vertex',
        enabled: true,
        name: 'Vertex',
        apiKey: 'test-key',
        providerType: ProviderKind.google,
        vertexAI: true,
        location: 'global',
        projectId: 'project',
        baseUrl: 'http://127.0.0.1:${server.port}/proxy',
      );
      final listed = await ProviderManager.listModels(cfg);
      expect(pages, 2);
      expect(
        listed.map((m) => m.id),
        containsAll(['gemini-3-pro', 'veo-3.1-generate-001']),
      );
      expect(
        listed.firstWhere((m) => m.id == 'gemini-3-pro').contextWindow,
        123456,
      );
    },
  );

  test(
    'partial Google discovery returns the available page while retaining cached capabilities',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var incomplete = false;
      server.listen((request) async {
        request.response.headers.contentType = ContentType.json;
        if (request.uri.queryParameters['pageToken'] != null) {
          request.response.statusCode = 503;
        } else {
          request.response.write(
            jsonEncode({
              'models': [
                {
                  'name': incomplete ? 'models/page-one' : 'models/cached',
                  'inputTokenLimit': 51234,
                },
              ],
              if (incomplete) 'nextPageToken': 'two',
            }),
          );
        }
        await request.response.close();
      });
      final cfg = ProviderConfig(
        id: 'google-pages',
        enabled: true,
        name: 'Google',
        apiKey: 'test-key',
        providerType: ProviderKind.google,
        baseUrl: 'http://127.0.0.1:${server.port}/v1beta',
      );
      await ProviderManager.listModels(cfg);
      incomplete = true;
      expect((await ProviderManager.listModels(cfg)).map((m) => m.id), [
        'page-one',
      ]);
      expect(
        ModelSpecResolver.instance.spec(cfg, 'cached').contextWindow,
        51234,
      );
    },
  );

  group('video and decision discovery', () {
    late HttpServer proxy;
    late Map<String, Object> payload;
    final requests = <Uri>[];
    setUp(() async {
      payload = {};
      requests.clear();
      // A local proxy preserves the real host, paths and query parameters for discovery.
      proxy = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => proxy.close(force: true));
      proxy.listen((request) async {
        requests.add(request.uri);
        final body = switch (request.uri.path) {
          '/api/v1/videos/models' => {
            'data': [
              {
                'id': 'studio/movie',
                'supported_durations': [4],
              },
            ],
          },
          '/api/v1/images/models' => {'data': []},
          _ => payload,
        };
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(body));
        await request.response.close();
      });
    });
    final cache = ModelListMetadataCache.instance;
    late ProviderConfig cfg;
    Future<Map<String, ModelSpec>> fetch(
      String base,
      Map<String, Object> data, {
      ProviderKind kind = ProviderKind.openai,
    }) async {
      cfg = ProviderConfig(
        id: base,
        name: 'Catalog',
        enabled: true,
        apiKey: '',
        baseUrl: 'http://$base',
        providerType: kind,
        proxyEnabled: true,
        proxyType: 'http',
        proxyHost: '127.0.0.1',
        proxyPort: proxy.port.toString(),
      );
      payload = data;
      return {for (final m in await ProviderManager.listModels(cfg)) m.id: m};
    }

    test(
      'OpenRouter merges video catalogs and keeps decisions separate from chat',
      () async {
        const decisionRow = {
          'architecture': {
            'output_modalities': ['decisions'],
          },
          'id': 'liquid/d1',
        };
        final router = await fetch('openrouter.ai/api/v1', {
          'data': [
            decisionRow,
            {
              'id': 'opaque/search',
              'architecture': {
                'output_modalities': ['embeddings'],
              },
            },
            {
              'id': 'opaque/art',
              'architecture': {
                'output_modalities': ['text', 'image'],
              },
            },
            {
              'id': 'typesafe/jev-router',
              'architecture': {
                'output_modalities': ['text'],
              },
            },
            {
              'id': 'studio/movie',
              'architecture': {
                'output_modalities': ['video'],
              },
            },
            {
              'id': 'studio/catalog-only',
              'architecture': {
                'output_modalities': ['video'],
              },
            },
          ],
        });
        expect(
          requests
              .singleWhere((u) => u.path == '/api/v1/models')
              .queryParameters['output_modalities'],
          'text,video,decisions,embeddings',
        );
        expect(router['liquid/d1']?.type, ModelType.decision);
        expect(router['typesafe/jev-router']?.type, ModelType.chat);
        expect(router['studio/movie']?.type, ModelType.video);
        expect(cache.lookup(cfg, 'studio/movie')?.openRouterMedia, isNotNull);
        expect(router['studio/catalog-only']?.type, ModelType.video);
        expect(router['opaque/search']?.type, ModelType.embedding);
        expect(router['opaque/art']?.type, ModelType.chat);
        expect(
          router['opaque/art']?.output,
          containsAll([Modality.text, Modality.image]),
        );
      },
    );

    test(
      'ModelScope discovery supplements the model IDs hosted in each region',
      () async {
        const response = {
          'data': [
            {'id': 'community/chat'},
          ],
        };
        final china = await fetch('api-inference.modelscope.cn/v1', response);
        final global = await fetch('api-inference.modelscope.ai/v1', response);
        for (final models in [china, global]) {
          expect(models['community/chat']?.type, ModelType.chat);
          expect(models['MiniMax/MiniMax-H3']?.type, ModelType.video);
          expect(models['MiniMax/MiniMax-H3-Image']?.type, ModelType.image);
        }
        for (final (cn, international) in [
          ('krea/Krea-2-Turbo', 'krea-community/Krea-2-Turbo'),
          (
            'black-forest-labs/FLUX.2-klein-4B',
            'flux-community/FLUX.2-klein-4B',
          ),
          (
            'black-forest-labs/FLUX.2-klein-9B',
            'flux-community/FLUX.2-klein-9B',
          ),
        ]) {
          expect(china[cn]?.type, ModelType.image);
          expect(global[international]?.type, ModelType.image);
          expect(china.containsKey(international), isFalse);
          expect(global.containsKey(cn), isFalse);
        }
        expect(china['Lightricks/LTX-2.3']?.type, ModelType.video);
        expect(global.containsKey('Lightricks/LTX-2.3'), isFalse);
      },
    );

    test('Vercel evaluation models and mixed video outputs', () async {
      final vercel = await fetch('ai-gateway.vercel.sh/v1', {
        'data': [
          {
            'id': 'baseten/bison-1',
            'type': 'evaluation',
            'modalities': {
              'output': ['text'],
            },
          },
          {'id': 'studio/clip', 'type': 'video'},
          {
            'id': 'google/gemini-omni-1.2-flash',
            'type': 'language',
            'modalities': {
              'output': ['text', 'video'],
            },
          },
          {
            'id': 'vision-chat',
            'type': 'language',
            'modalities': {
              'input': ['video'],
              'output': ['text'],
            },
          },
        ],
      });
      expect(vercel['baseten/bison-1']?.type, ModelType.decision);
      expect(vercel['studio/clip']?.type, ModelType.video);
      const omni = 'google/gemini-omni-1.2-flash';
      expect(vercel[omni]?.type, ModelType.chat);
      expect(cache.lookup(cfg, omni)?.catalogOutputs?.video, isTrue);
      // Vercel returns Omni videos through its language API.
      expect(
        resolveMediaModel(cfg.copyWith(models: [omni]), omni, MediaMode.video),
        isNull,
      );
      final videoRelay = cfg.copyWith(
        models: [omni],
        modelOverrides: {
          omni: {
            'media': {'protocol': 'openAiVideo'},
          },
        },
      );
      expect(resolveMediaModel(videoRelay, omni, MediaMode.video), isNotNull);
      expect(cache.lookup(cfg, 'vision-chat')?.catalogOutputs, isNull);
      expect(requests.single.queryParameters, isEmpty);
    });

    test(
      'System One names and aliases on direct and compatible endpoints',
      () async {
        final native = await fetch('api.typesafe.ai/v1', {
          'models': [
            {
              'name': 'jev-preview',
              'description': 'System One model.',
              'release_date': '2026-10-14',
            },
            {
              'name': 'future-alias',
              'description': 'System One model.',
              'release_date': '2026-10-14',
            },
          ],
        });
        expect(native.keys, ['jev-preview', 'future-alias']);
        expect(
          native.values.map((m) => m.type),
          everyElement(ModelType.decision),
        );
        final compatible = await fetch('custom-relay.example/v1', {
          'models': [
            {
              'name': 'clef',
              'displayName': '决策模型',
              'capabilities': {
                'questions': ['choice', 'noul'],
              },
            },
            {'name': 'jev-preview'},
          ],
        });
        expect(compatible['clef']?.displayName, '决策模型');
        expect(
          compatible.values.map((m) => m.type),
          everyElement(ModelType.decision),
        );
      },
    );

    test(
      'OpenAI distinguishes shared Decisions support from video generation',
      () async {
        final openai = await fetch('api.openai.com/v1', {
          'data': [
            {'id': 'gpt-6-luna'},
            {'id': 'sora-2'},
            {'id': 'gpt-6-sol'},
          ],
        });
        expect(openai['gpt-6-luna']?.type, ModelType.chat);
        expect(
          cache.lookup(cfg, 'gpt-6-luna')?.catalogOutputs?.decision,
          isTrue,
        );
        expect(cache.lookup(cfg, 'gpt-6-sol')?.catalogOutputs, isNull);
        expect(openai['sora-2']?.type, ModelType.video);
      },
    );

    test('xAI video model IDs', () async {
      final xai = await fetch('api.x.ai/v1', {
        'data': [
          {'id': 'grok-imagine-video-1.5'},
          {'id': 'grok-4.7'},
        ],
      });
      expect(xai['grok-imagine-video-1.5']?.type, ModelType.video);
      expect(xai['grok-4.7']?.type, ModelType.chat);
    });

    test('Gemini video discovery', () async {
      final google = await fetch('generativelanguage.googleapis.com/v1beta', {
        'models': [
          {
            'name': 'models/gemini-omni-1.2-flash',
            'supportedGenerationMethods': ['generateVideo'],
          },
          {
            'name': 'models/gemini-4',
            'supportedGenerationMethods': ['generateContent'],
          },
        ],
      }, kind: ProviderKind.google);
      expect(google['gemini-omni-1.2-flash']?.type, ModelType.video);
      expect(google['gemini-4']?.type, ModelType.chat);
    });
  });

  for (final kind in ProviderKind.values) {
    test(
      '$kind list caches numeric fields before resolving and retains them on failure',
      () async {
        const model = 'relay/[times] ExampleModel';
        const displayName = 'Example model';
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        var status = 200;
        var missingList = false;
        final List<Map<String, Object>> rows = [
          if (kind == ProviderKind.google)
            {
              'name': 'models/$model',
              'displayName': displayName,
              'inputTokenLimit': 262144,
              'outputTokenLimit': '16384',
            }
          else
            {
              'id': model,
              (kind == ProviderKind.openai ? 'name' : 'display_name'):
                  displayName,
              'context_length': '262144',
              'max_completion_tokens': 16384,
              'pricing': {'completion': '0.0000025'},
            },
        ];
        server.listen((request) async {
          if (request.uri.path == '/api/tags') {
            request.response.statusCode = HttpStatus.notFound;
            await request.response.close();
            return;
          }
          expect(request.uri.path, '/v1/models');
          request.response.statusCode = status;
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              if (!missingList)
                (kind == ProviderKind.google ? 'models' : 'data'): rows,
            }),
          );
          await request.response.close();
        });
        final cfg = ProviderConfig(
          id: 'list-${kind.name}',
          enabled: true,
          name: 'Test relay',
          apiKey: 'test-key',
          baseUrl: 'http://${server.address.address}:${server.port}/v1',
          providerType: kind,
        );
        final listed = (await ProviderManager.listModels(cfg)).single;
        expect(listed.id, model);
        expect(listed.displayName, displayName);
        expect(listed.contextWindow, 262144);
        expect(listed.maxOutput, 16384);
        expect(
          listed.pricing?.output,
          kind == ProviderKind.google ? null : 2.5,
        );

        final resolver = ModelSpecResolver.instance;
        expect(
          resolver.resolve(cfg, model).sources[ModelSpecField.contextWindow],
          SpecSource.vendor,
        );
        expect(
          resolver.spec(cfg, '[times] ExampleModel').contextWindow,
          isNull,
        );
        expect(cfg.modelOverrides, isEmpty);
        rows.clear();
        status = 503;
        await expectLater(
          ProviderManager.listModels(cfg),
          throwsA(
            isA<HttpException>().having(
              (e) => e.message,
              'diagnostic',
              contains('HTTP 503'),
            ),
          ),
        );
        expect(resolver.spec(cfg, model).contextWindow, 262144);

        status = 200;
        missingList = true;
        await expectLater(
          ProviderManager.listModels(cfg),
          throwsFormatException,
        );
        expect(resolver.spec(cfg, model).contextWindow, 262144);

        missingList = false;
        expect(await ProviderManager.listModels(cfg), isEmpty);
        expect(resolver.spec(cfg, model).contextWindow, isNull);
      },
    );
  }
}
