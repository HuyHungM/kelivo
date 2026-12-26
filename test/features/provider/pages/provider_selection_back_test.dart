import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/core/database/chat_database_repository.dart';
import 'package:Kelivo/core/models/conversation.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/features/provider/pages/provider_detail_page.dart';
import 'package:Kelivo/features/provider/pages/providers_page.dart';
import 'package:Kelivo/icons/lucide_adapter.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/ios_checkbox.dart';
import 'package:Kelivo/shared/widgets/snackbar.dart';

import '../../../support/business_test_harness.dart';

// Exercise persisted pins without starting filesystem maintenance in a widget test.
class _SelectionChat extends ChatService {
  _SelectionChat(this.repository);
  final ChatDatabaseRepository repository;

  @override
  Future<void> clearConversationModelOverrides({
    required String providerKey,
    String? modelId,
  }) async {
    await repository.clearConversationModelOverrides(
      providerKey: providerKey,
      modelId: modelId,
    );
  }
}

Future<void> _openSelection(
  WidgetTester tester, {
  required bool models,
  BusinessPreferences? preferences,
  ChatService? chat,
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final settings = SettingsProvider(
    preferences ?? createBusinessTestPreferences(),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await settings.setProviderConfig(
    'TestProvider',
    ProviderConfig(
      id: 'TestProvider',
      enabled: true,
      name: 'Test Provider',
      apiKey: 'test-key',
      baseUrl: 'https://example.test',
      providerType: ProviderKind.openai,
      models: const ['model-a', 'model-b'],
    ),
  );
  addTearDown(settings.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider<ChatService>(
          create: (_) => chat ?? ChatService(),
        ),
        ChangeNotifierProvider(
          create: (_) => AssistantProvider(
            preferences: preferences ?? createBusinessTestPreferences(),
          ),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => models
                      ? const ProviderDetailPage(
                          keyName: 'TestProvider',
                          displayName: 'Test Provider',
                        )
                      : const ProvidersPage(),
                ),
              ),
              child: const Text('Parent page'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Parent page'));
  await tester.pumpAndSettle();
  if (models) {
    await tester.tap(find.text('Models'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byTooltip('Multi-select'));
  await tester.pumpAndSettle();
  expect(find.byTooltip(models ? 'Cancel' : 'Done'), findsOneWidget);
}

void main() {
  for (final selectAll in [true, false]) {
    testWidgets(
      'Android bulk delete preserves Zen after ${selectAll ? 'Select All' : 'mixed selection'}',
      (tester) async {
        const zen = 'OpenCode Zen';
        final config = ProviderConfig.defaultsFor(
          zen,
        ).copyWith(enabled: true, apiKey: 'test-key', models: ['zen-model']);
        final harness = await createBusinessTestHarness(
          initial: {
            'provider_configs_v1': jsonEncode({zen: config.toJson()}),
            'provider_groups_v1': jsonEncode([
              {'id': 'work', 'name': 'Work', 'createdAt': 1},
            ]),
            'provider_group_map_v1': jsonEncode({zen: 'work'}),
            'selected_model_v1': '$zen::zen-model',
            'assistants_v1': jsonEncode([
              {
                'id': 'a',
                'name': 'Assistant',
                'chatModelProvider': zen,
                'chatModelId': 'zen-model',
              },
            ]),
          },
        );
        final repository = ChatDatabaseRepository(harness.database);
        for (final key in [zen, 'TestProvider']) {
          await repository.putConversation(
            Conversation(
              id: key,
              title: key,
              chatModelProvider: key,
              chatModelId: key == zen ? 'zen-model' : 'model-a',
            ),
          );
        }
        await _openSelection(
          tester,
          models: false,
          preferences: harness.preferences,
          chat: _SelectionChat(repository),
        );
        if (selectAll) {
          await tester.tap(find.byIcon(Lucide.checkCheck));
        } else {
          await tester.tap(find.text(zen));
          await tester.tap(find.text('Test Provider'));
        }
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<IosCheckbox>(find.byType(IosCheckbox))
              .where((box) => box.value),
          hasLength(selectAll ? 1 : 2),
        );
        await tester.tap(find.byIcon(Lucide.Trash2));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Delete'),
          ),
        );
        await tester.pumpAndSettle();
        await harness.preferences.flushPendingWrites();
        AppSnackBarManager().dismissAll();
        await tester.pumpAndSettle();

        final prefs = BusinessPreferences(harness.repository);
        final reloaded = SettingsProvider(prefs);
        final assistants = AssistantProvider(preferences: prefs);
        addTearDown(reloaded.dispose);
        addTearDown(assistants.dispose);
        await Future.wait([reloaded.loaded, assistants.loaded]);
        expect(reloaded.providerConfigs, isNot(contains('TestProvider')));
        expect(reloaded.providerConfigs[zen]?.toJson(), config.toJson());
        expect(reloaded.groupIdForProvider(zen), 'work');
        expect(reloaded.currentModelKey, '$zen::zen-model');
        expect(assistants.currentAssistant?.chatModelProvider, zen);
        expect(assistants.currentAssistant?.chatModelId, 'zen-model');
        final kept = await repository.getConversation(zen);
        expect(kept?.chatModelProvider, zen);
        expect(kept?.chatModelId, 'zen-model');
        expect(
          (await repository.getConversation('TestProvider'))!.chatModelProvider,
          isNull,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }

  testWidgets(
    'landscape provider search leaves room for results with the keyboard open',
    (tester) async {
      await _openSelection(tester, models: false);
      await tester.tap(find.byTooltip('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Automatic balance refresh'), findsNothing);
      expect(find.text('Timed refresh'), findsNothing);

      tester.view.physicalSize = const Size(780, 390);
      await tester.pumpAndSettle();
      final search = find.byType(TextField);
      await tester.showKeyboard(search);
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(search, 'Test Provider');
      await tester.pumpAndSettle();
      final results = find.byType(ReorderableListView);
      expect(
        find.descendant(of: results, matching: find.text('Test Provider')),
        findsOneWidget,
      );
      expect(tester.getSize(results).height, greaterThan(0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'deleting a provider from the config footer confirms and dismisses the page',
    (tester) async {
      await _openSelection(tester, models: true);
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Config'));
      await tester.pumpAndSettle();
      final delete = find.text('Delete Provider');
      await tester.ensureVisible(delete);
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      for (
        var i = 0;
        i < 100 && find.byType(ProviderDetailPage).evaluate().isNotEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      AppSnackBarManager().dismissAll();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Parent page'), findsOneWidget);
      expect(find.byType(ProviderDetailPage), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  for (final models in [false, true]) {
    final name = models ? 'models' : 'providers';

    testWidgets('Android back exits $name selection before leaving the page', (
      tester,
    ) async {
      await _openSelection(tester, models: models);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byTooltip('Multi-select'), findsOneWidget);
      expect(find.text('Parent page'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Parent page'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('iOS edge swipe returns from $name selection', (tester) async {
      await _openSelection(tester, models: models);
      final page = find.byType(models ? ProviderDetailPage : ProvidersPage);
      final route = ModalRoute.of(tester.element(page))!;
      expect(route.popGestureEnabled, isTrue);

      await tester.dragFrom(const Offset(1, 300), const Offset(350, 0));
      await tester.pumpAndSettle();
      expect(find.text('Parent page'), findsOneWidget);
      expect(page, findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
