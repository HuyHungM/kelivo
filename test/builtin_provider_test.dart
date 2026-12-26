import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:Kelivo/core/models/api_keys.dart';
import 'package:Kelivo/core/models/model_spec.dart';
import 'package:Kelivo/core/models/provider_oauth.dart';
import 'package:Kelivo/core/models/reasoning_request.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/api/chat_api_helpers.dart';
import 'package:Kelivo/core/services/api/chat_api_service.dart';
import 'package:Kelivo/core/services/api/opencode_free.dart';
import 'package:Kelivo/core/services/media/fal_model_catalog.dart';
import 'package:Kelivo/core/services/media/modelscope_models.dart';
import 'package:Kelivo/core/services/media/replicate_models.dart';
import 'package:Kelivo/utils/brand_assets.dart';

void main() {
  test('OpenAI custom provider names keep the generic endpoint', () {
    for (final key in [
      'OpenAI - MaxAI',
      'OpenAI - ngrok',
      'OpenAI - abcx.ai',
    ]) {
      expect(
        ProviderConfig.defaultsFor(key).baseUrl,
        'https://api.openai.com/v1',
        reason: key,
      );
    }
  });

  test('OpenCode Free is built in and seeded', () {
    expect(SettingsProvider.isBuiltInProvider('OpenRouter'), isTrue);
    expect(SettingsProvider.isBuiltInProvider('OpenCode Free'), isTrue);
    for (final key in [
      'OpenAI',
      'Gemini',
      'Claude',
      'Grok',
      'fal',
      'OpenAI Custom',
    ]) {
      expect(SettingsProvider.isBuiltInProvider(key), isFalse, reason: key);
    }
    final config = ProviderConfig.defaultsFor('OpenCode Free');
    expect(config.enabled, isTrue);
    expect(config.providerType, ProviderKind.openai);
    expect(config.baseUrl, 'https://opencode.ai/inference/v1');
    expect(config.chatPath, '/chat/completions');
    expect(config.useResponseApi, isFalse);
    expect(config.models, isEmpty);
    expect(config.apiKey, 'public');
    expect(config.modelOverrides, isEmpty);
  });

  test('OpenCode Zen is a disabled API-key Chat Completions built-in', () {
    expect(SettingsProvider.isBuiltInProvider('OpenCode Zen'), isTrue);
    final config = ProviderConfig.defaultsFor('OpenCode Zen');
    expect(config.enabled, isFalse);
    expect(config.apiKey, isEmpty);
    expect(config.isOAuth, isFalse);
    expect(config.providerType, ProviderKind.openai);
    expect(config.baseUrl, 'https://opencode.ai/inference/openai/v1');
    expect(config.chatPath, '/chat/completions');
    expect(config.useResponseApi, isFalse);
    expect(isOpenCodeFreeProvider(config), isFalse);
  });

  test('Nous Research is a disabled OAuth Chat Completions built-in', () {
    expect(SettingsProvider.isBuiltInProvider('Nous Research'), isTrue);
    final config = ProviderConfig.defaultsFor('Nous Research');
    expect(config.id, OAuthProvider.nous.displayName);
    expect(config.name, 'Nous Research');
    expect(config.enabled, isFalse);
    expect(config.apiKey, isEmpty);
    expect(config.oauthProvider, OAuthProvider.nous);
    expect(config.oauthCredentials, isNull);
    expect(config.providerType, ProviderKind.openai);
    expect(config.baseUrl, 'https://inference-api.nousresearch.com/v1');
    expect(config.chatPath, '/chat/completions');
    expect(config.useResponseApi, isFalse);
    expect(OAuthProvider.nous.usesResponsesApi, isFalse);
    expect(config.avatarType, 'icon');
    expect(config.avatar?.value, 'assets/icons/nous.svg');
    expect(
      BrandAssets.selectableAssetOrNull(OAuthProvider.nous.icon),
      config.avatar?.value,
    );
    expect(BrandAssets.assetNeedsDarkInvert(OAuthProvider.nous.icon), isTrue);
    expect(File(OAuthProvider.nous.icon).existsSync(), isTrue);
    expect(ProviderConfig.defaultsFor('OpenAI Nous Research').isOAuth, isFalse);
  });

  test('retired media presets retain callable catalog and URL defaults', () {
    final fal = ProviderConfig.defaultsFor('fal');
    expect(fal.models, falModels.keys.toList());
    expect(fal.models, contains('fal-ai/flux-2-pro'));
    expect(fal.baseUrl, 'https://queue.fal.run');
    expect(fal.autoVersionDisabled, isTrue);
    expect(fal.avatar?.value, 'assets/icons/fal-color.svg');
    final modelScope = ProviderConfig.defaultsFor('ModelScope');
    expect(modelScope.baseUrl, 'https://api-inference.modelscope.cn/v1');
    expect(modelScope.models, ModelScopeRegion.china.creationModels);
    final replicate = ProviderConfig.defaultsFor('Replicate');
    expect(replicate.baseUrl, 'https://api.replicate.com/v1');
    expect(replicate.models, [
      for (final model in ReplicateMediaModel.values) model.id,
    ]);
    final bytePlus = ProviderConfig.defaultsFor('BytePlus');
    expect(bytePlus.baseUrl, 'https://ark.ap-southeast.bytepluses.com/api/v3');
    expect(bytePlus.models, isEmpty);
    for (final config in [fal, modelScope, replicate, bytePlus]) {
      expect(SettingsProvider.isBuiltInProvider(config.id), isFalse);
      expect(config.enabled, isFalse);
      expect(config.apiKey, isEmpty);
      expect(config.modelOverrides, isEmpty);
    }
  });

  test('explicit keys and multi-key selection take precedence', () {
    final config = ProviderConfig.defaultsFor(
      'OpenAI',
    ).copyWith(apiKey: 'user-key');
    expect(effectiveApiKey(config), 'user-key');
    final multiKey = config.copyWith(
      multiKeyEnabled: true,
      apiKeys: [
        ApiKeyConfig(id: 'first', key: 'first-key', createdAt: 1, updatedAt: 1),
        ApiKeyConfig(id: 'next', key: 'next-key', createdAt: 1, updatedAt: 1),
      ],
    );
    expect(effectiveApiKey(multiKey), 'first-key');
    expect(effectiveApiKey(multiKey), 'next-key');
  });

  test(
    'a configured auto model sends tools and OpenAI reasoning controls',
    () async {
      final requests = <Map<String, dynamic>>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        expect(request.uri.path, '/v1/chat/completions');
        expect(request.headers.value('authorization'), 'Bearer user-key');
        requests.add(
          jsonDecode(await utf8.decoder.bind(request).join())
              as Map<String, dynamic>,
        );
        request.response.headers.contentType = ContentType(
          'text',
          'event-stream',
        );
        request.response.write(
          'data: ${jsonEncode({
            'choices': [
              {
                'index': 0,
                'delta': {'content': 'OK'},
                'finish_reason': 'stop',
              },
            ],
          })}\n\ndata: [DONE]\n\n',
        );
        await request.response.close();
      });
      final config = ProviderConfig.defaultsFor('OpenAI').copyWith(
        apiKey: 'user-key',
        baseUrl: 'http://${server.address.address}:${server.port}/v1',
        modelOverrides: const {
          'auto': {
            'abilities': ['tool', 'reasoning'],
          },
        },
      );
      const tools = [
        {
          'type': 'function',
          'function': {
            'name': 'echo',
            'description': 'Echo the input',
            'parameters': {'type': 'object', 'properties': <String, dynamic>{}},
          },
        },
      ];
      for (final level in [ReasoningLevel.high, ReasoningLevel.off]) {
        await ChatApiService.sendMessageStream(
          config: config,
          modelId: 'auto',
          messages: const [
            {'role': 'user', 'content': 'Hello'},
          ],
          tools: tools,
          reasoning: ReasoningRequest(level),
        ).toList();
      }
      expect(requests, hasLength(2));
      expect(requests[0]['reasoning_effort'], 'high');
      expect(requests[1]['reasoning_effort'], 'none');
      for (final request in requests) {
        expect(request['model'], 'auto');
        expect(request['tools'], tools);
        expect(request['stream'], isTrue);
      }
    },
  );
}
