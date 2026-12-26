import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/database/business_settings_router.dart';
import 'package:Kelivo/core/models/chat_message.dart';
import 'package:Kelivo/core/models/conversation.dart';
import 'package:Kelivo/core/models/message_part.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/core/services/model_spec/model_list_metadata_cache.dart';
import '../../support/conversation_search_probe.dart';

import '../../support/business_preferences_test_harness.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;

  @override
  Future<String?> getApplicationSupportPath() async => path;

  @override
  Future<String?> getApplicationCachePath() async => '$path/cache';

  @override
  Future<String?> getTemporaryPath() async => '$path/tmp';
}

Future<AssistantProvider> _createLoadedAssistantProvider({
  required BusinessPreferencesTestSession session,
  required ChatService chatService,
  List<Map<String, Object?>> assistants = const [
    {'id': 'assistant-delete', 'name': 'Delete Me'},
    {'id': 'assistant-keep', 'name': 'Keep Me'},
  ],
  String currentAssistantId = 'assistant-delete',
}) async {
  await session.preferences.setString('assistants_v1', jsonEncode(assistants));
  await session.preferences.setString(
    'current_assistant_id_v1',
    currentAssistantId,
  );

  final provider = AssistantProvider(
    preferences: session.preferences,
    chatService: chatService,
  );
  for (var i = 0; i < 25; i++) {
    if (provider.assistants.length == assistants.length) return provider;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  return provider;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late BusinessPreferencesTestHarness harness;
  late BusinessPreferencesTestSession session;
  final services = <ChatService>[];

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'kelivo_assistant_cascade_test_',
    );
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
    harness = await BusinessPreferencesTestHarness.create();
    session = await harness.open();
  });

  tearDown(() async {
    for (final service in services) {
      await service.close();
    }
    services.clear();
    await Hive.close();
    await harness.dispose();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  ChatService createService() {
    final service = ChatService();
    services.add(service);
    return service;
  }

  for (final hasConfig in [true, false]) {
    test(
      'retired provider selections clear ${hasConfig ? 'with' : 'without'} a saved config',
      () async {
        SharedPreferences.setMockInitialValues({
          'flutter_log_enabled_v1': false,
        });
        final chatService = createService();
        await chatService.init();
        final assistants = await _createLoadedAssistantProvider(
          session: session,
          chatService: chatService,
          assistants: const [
            {
              'id': 'assistant-delete',
              'name': 'Retired model',
              'chatModelProvider': 'KelivoIN',
              'chatModelId': 'mistral',
            },
            {
              'id': 'assistant-keep',
              'name': 'Keep model',
              'chatModelProvider': 'OpenAI Custom',
              'chatModelId': 'gpt-4o',
            },
          ],
        );
        final retiredChat = await chatService.createConversation(
          title: 'Retired',
        );
        await chatService.setConversationModel(
          retiredChat.id,
          providerKey: 'KelivoIN',
          modelId: 'qwen-coder',
        );
        final keptChat = await chatService.createConversation(title: 'Keep');
        await chatService.setConversationModel(
          keptChat.id,
          providerKey: 'OpenAI Custom',
          modelId: 'gpt-4o',
        );
        final draft = await chatService.createDraftConversation(
          title: 'Unsent',
        );
        await chatService.setConversationModel(
          draft.id,
          providerKey: 'KelivoIN',
          modelId: 'qwen-coder',
        );
        final image = await File(
          '${tempDir.path}/kept.png',
        ).writeAsBytes([1, 2, 3]);
        final document = await File(
          '${tempDir.path}/kept.txt',
        ).writeAsString('保留 attachment');
        final reply = await chatService.addMessage(
          conversationId: retiredChat.id,
          role: 'assistant',
          providerId: 'KelivoIN',
          modelId: 'qwen-coder',
          parts: [
            const TextPart('Keep this reply'),
            ImagePart(uri: image.path),
            FilePart(uri: document.path, name: 'kept.txt'),
          ],
        );
        final keptReply = await chatService.addMessage(
          conversationId: keptChat.id,
          role: 'assistant',
          content: 'Custom provider reply',
        );
        final repository = chatService.chatRepositoryOrNull!;
        final unopened = Conversation(
          id: 'unopened',
          title: 'Durable only',
          chatModelProvider: 'KelivoIN',
          chatModelId: 'mistral',
          messageIds: ['unopened-reply'],
        );
        await repository.putMigrationBatch(
          conversations: [unopened],
          messages: [
            (
              message: ChatMessage(
                id: 'unopened-reply',
                role: 'assistant',
                content: 'Unopened history',
                timestamp: DateTime.utc(2026, 12, 21),
                conversationId: unopened.id,
              ),
              messageOrder: 0,
            ),
          ],
          toolEventsByMessageId: const {},
          geminiSignaturesByMessageId: const {},
        );
        expect(chatService.getConversation(unopened.id), isNull);
        await repository.favorites.add(reply.id);
        await repository.favorites.add('unopened-reply');
        final messageIds = [reply.id, keptReply.id, 'unopened-reply'];
        Future<Map<String, Object>> contentSnapshot(ChatService service) async {
          final repo = service.chatRepositoryOrNull!;
          final messages = await repo.getMessagesByIds(messageIds);
          return {
            'conversations': await repo.getConversationCount(),
            'messages': await repo.getTotalMessageCount(),
            'attachments': messages
                .expand((m) => m.parts)
                .where((part) => part is ImagePart || part is FilePart)
                .length,
            'parts': [
              for (final message in messages)
                [
                  message.id,
                  message.role,
                  message.providerId,
                  message.modelId,
                  for (final part in message.parts)
                    [part.kind, part.encodePayload()],
                ],
            ],
            'favorites': [
              for (final favorite in await repo.favorites.page())
                [favorite.messageId, favorite.conversationId],
            ],
            'image': await image.readAsBytes(),
            'document': await document.readAsBytes(),
          };
        }

        final before = await contentSnapshot(chatService);
        expect(before['conversations'], 3);
        expect(before['messages'], 3);
        expect(before['attachments'], 2);
        expect(before['favorites'], hasLength(2));

        final retired = ProviderConfig.defaultsFor('KelivoIN').copyWith(
          id: 'retired-config-id',
          baseUrl: 'https://retired.example/v1',
          apiKey: 'retired-key',
          models: ['mistral', 'qwen-coder'],
        );
        final metadataConfigs = [
          ProviderConfig.defaultsFor('KelivoIN'),
          ProviderConfig.defaultsFor('DeepSeek'),
          ProviderConfig.defaultsFor('OpenAI Custom'),
          if (hasConfig) retired,
        ];
        final cache = ModelListMetadataCache.instance;
        for (final config in metadataConfigs) {
          await cache.clearProvider(config.id);
          final replace = await cache.startRefresh(config);
          await replace([
            (id: 'cached', json: {'context_length': 4096}),
          ]);
          expect(cache.lookup(config, 'cached')?.contextWindow, 4096);
        }
        if (hasConfig) {
          await session.preferences.setString(
            'provider_configs_v1',
            jsonEncode({'KelivoIN': retired.toJson()}),
          );
        }
        final settings = SettingsProvider(
          session.preferences,
          onProviderModelsRetired: assistants.clearModelSelectionsForProvider,
        );
        var activeSettings = settings;
        var activeAssistants = assistants;
        var activeSession = session;
        var activeChat = chatService;
        addTearDown(() {
          activeSettings.dispose();
          activeAssistants.dispose();
        });
        await settings.loaded;

        expect(assistants.assistants[0].chatModelProvider, isNull);
        expect(assistants.assistants[0].chatModelId, isNull);
        expect(assistants.assistants[1].chatModelId, 'gpt-4o');
        expect(
          chatService.getConversation(retiredChat.id)!.chatModelId,
          isNull,
        );
        expect(chatService.getConversation(keptChat.id)!.chatModelId, 'gpt-4o');
        expect(chatService.getConversation(draft.id), same(draft));
        expect(draft.chatModelProvider, isNull);
        expect(draft.chatModelId, isNull);
        expect(draft.title, 'Unsent');
        expect(
          (await repository.getConversation(unopened.id))!.chatModelId,
          isNull,
        );
        expect(settings.providerConfigs, isNot(contains('KelivoIN')));
        expect(await contentSnapshot(chatService), before);
        for (var reload = 0; reload < 2; reload++) {
          activeSettings.dispose();
          activeAssistants.dispose();
          await activeChat.close();
          services.remove(activeChat);
          await activeSession.close();
          activeSession = await harness.open();
          activeChat = createService();
          await activeChat.init();
          activeAssistants = AssistantProvider(
            preferences: activeSession.preferences,
            chatService: activeChat,
          );
          await activeAssistants.loaded;
          activeSettings = SettingsProvider(
            activeSession.preferences,
            onProviderModelsRetired:
                activeAssistants.clearModelSelectionsForProvider,
          );
          await activeSettings.loaded;
          expect(activeAssistants.assistants, hasLength(2));
          expect(activeAssistants.assistants[0].chatModelProvider, isNull);
          expect(activeAssistants.assistants[0].chatModelId, isNull);
          expect(
            activeAssistants.assistants[1].chatModelProvider,
            'OpenAI Custom',
          );
          expect(activeAssistants.assistants[1].chatModelId, 'gpt-4o');
          expect(
            activeChat.getConversation(retiredChat.id)!.chatModelId,
            isNull,
          );
          expect(activeChat.getConversation(unopened.id)!.chatModelId, isNull);
          expect(
            activeChat.getConversation(keptChat.id)!.chatModelId,
            'gpt-4o',
          );
          expect(await contentSnapshot(activeChat), before);
          for (final config in metadataConfigs) {
            expect(
              cache.lookup(config, 'cached')?.contextWindow,
              config.id == 'OpenAI Custom' ? 4096 : isNull,
              reason: config.id,
            );
          }
          final persisted = await SharedPreferences.getInstance();
          final savedMetadata =
              jsonDecode(
                    persisted.getString(
                      BusinessKeyRegistry.modelListMetadataCacheKey,
                    )!,
                  )
                  as Map;
          expect(savedMetadata.keys.toSet(), {'OpenAI Custom'});
          final coldCache = ModelListMetadataCache();
          await coldCache.ensureLoaded();
          for (final config in metadataConfigs) {
            expect(
              coldCache.lookup(config, 'cached')?.contextWindow,
              config.id == 'OpenAI Custom' ? 4096 : isNull,
              reason: config.id,
            );
          }
          coldCache.dispose();
        }
      },
    );
  }

  test(
    'disabling one model clears only its assistant and conversation bindings',
    () async {
      final chat = createService();
      await chat.init();
      final assistants = await _createLoadedAssistantProvider(
        session: session,
        chatService: chat,
        assistants: const [
          {
            'id': 'assistant-delete',
            'name': 'Disabled model',
            'chatModelProvider': 'p',
            'chatModelId': 'hide',
          },
          {
            'id': 'assistant-keep',
            'name': 'Enabled model',
            'chatModelProvider': 'p',
            'chatModelId': 'keep',
          },
          {
            'id': 'assistant-other',
            'name': 'Other provider',
            'chatModelProvider': 'other',
            'chatModelId': 'hide',
          },
        ],
      );
      final conversations = <String>[];
      for (final (provider, model) in [
        ('p', 'hide'),
        ('p', 'keep'),
        ('other', 'hide'),
      ]) {
        final conversation = await chat.createConversation(title: model);
        await chat.setConversationModel(
          conversation.id,
          providerKey: provider,
          modelId: model,
        );
        conversations.add(conversation.id);
      }
      await assistants.clearModelSelectionsForProvider('p', modelId: 'hide');
      expect(assistants.getById('assistant-delete')!.chatModelId, isNull);
      expect(assistants.getById('assistant-keep')!.chatModelId, 'keep');
      expect(assistants.getById('assistant-other')!.chatModelId, 'hide');
      expect(chat.getConversation(conversations[0])!.chatModelId, isNull);
      expect(chat.getConversation(conversations[1])!.chatModelId, 'keep');
      expect(chat.getConversation(conversations[2])!.chatModelId, 'hide');
      final reloaded = createService();
      await reloaded.init();
      expect(reloaded.getConversation(conversations[0])!.chatModelId, isNull);
      expect(reloaded.getConversation(conversations[1])!.chatModelId, 'keep');
    },
  );

  group('AssistantProvider cascade delete', () {
    test(
      'deletes conversations and messages owned by the deleted assistant',
      () async {
        final chatService = createService();
        await chatService.init();
        final provider = await _createLoadedAssistantProvider(
          session: session,
          chatService: chatService,
        );

        final deletedConversation = await chatService.createConversation(
          title: 'Deleted assistant chat',
          assistantId: 'assistant-delete',
        );
        await chatService.addMessage(
          conversationId: deletedConversation.id,
          role: 'user',
          content: 'unique-test-keyword-123',
        );

        final keptConversation = await chatService.createConversation(
          title: 'Kept assistant chat',
          assistantId: 'assistant-keep',
        );
        await chatService.addMessage(
          conversationId: keptConversation.id,
          role: 'user',
          content: 'keep-assistant-keyword-456',
        );

        expect(
          await probeConversationSearch(chatService, 'unique-test-keyword-123'),
          hasLength(1),
        );

        expect(await provider.deleteAssistant('assistant-delete'), isTrue);

        expect(chatService.getConversation(deletedConversation.id), isNull);
        expect(chatService.getMessages(deletedConversation.id), isEmpty);
        expect(
          await probeConversationSearch(chatService, 'unique-test-keyword-123'),
          isEmpty,
        );
        expect(
          await probeConversationSearch(
            chatService,
            'keep-assistant-keyword-456',
          ),
          hasLength(1),
        );
      },
    );

    test(
      'deletes draft conversations owned by the deleted assistant',
      () async {
        final chatService = createService();
        await chatService.init();
        final provider = await _createLoadedAssistantProvider(
          session: session,
          chatService: chatService,
        );

        final draft = await chatService.createDraftConversation(
          title: 'Draft assistant chat',
          assistantId: 'assistant-delete',
        );
        final keptDraft = await chatService.createDraftConversation(
          title: 'Kept draft chat',
          assistantId: 'assistant-keep',
        );

        expect(chatService.getConversation(draft.id), isNotNull);

        expect(await provider.deleteAssistant('assistant-delete'), isTrue);

        expect(chatService.getConversation(draft.id), isNull);
        expect(chatService.getConversation(keptDraft.id), isNotNull);
      },
    );

    test(
      'notifies once when deleting multiple assistant conversations',
      () async {
        final chatService = createService();
        await chatService.init();

        final first = await chatService.createConversation(
          title: 'First deleted chat',
          assistantId: 'assistant-delete',
        );
        await chatService.addMessage(
          conversationId: first.id,
          role: 'user',
          content: 'first-delete-keyword',
        );
        final second = await chatService.createConversation(
          title: 'Second deleted chat',
          assistantId: 'assistant-delete',
        );
        await chatService.addMessage(
          conversationId: second.id,
          role: 'user',
          content: 'second-delete-keyword',
        );
        final kept = await chatService.createConversation(
          title: 'Kept chat',
          assistantId: 'assistant-keep',
        );

        var notifications = 0;
        chatService.addListener(() {
          notifications++;
        });

        await chatService.deleteConversationsForAssistant('assistant-delete');

        expect(notifications, 1);
        expect(chatService.getConversation(first.id), isNull);
        expect(chatService.getConversation(second.id), isNull);
        expect(chatService.getConversation(kept.id), isNotNull);
      },
    );

    test(
      'keeps conversations when deleting the last assistant is rejected',
      () async {
        final chatService = createService();
        await chatService.init();
        final provider = await _createLoadedAssistantProvider(
          session: session,
          chatService: chatService,
          assistants: const [
            {'id': 'only-assistant', 'name': 'Only Assistant'},
          ],
          currentAssistantId: 'only-assistant',
        );

        final conversation = await chatService.createConversation(
          title: 'Only assistant chat',
          assistantId: 'only-assistant',
        );
        await chatService.addMessage(
          conversationId: conversation.id,
          role: 'user',
          content: 'last-assistant-keyword-789',
        );

        expect(await provider.deleteAssistant('only-assistant'), isFalse);

        expect(chatService.getConversation(conversation.id), isNotNull);
        expect(
          await probeConversationSearch(
            chatService,
            'last-assistant-keyword-789',
          ),
          hasLength(1),
        );
      },
    );
  });
}
