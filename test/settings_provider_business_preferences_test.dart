import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show ApplyInterceptor;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:Kelivo/core/database/app_database.dart';
import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/core/database/business_repository.dart';
import 'package:Kelivo/core/database/business_restore_service.dart';
import 'package:Kelivo/core/database/business_settings_router.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/asr/asr_service_options.dart';
import 'package:Kelivo/core/services/logging/context_logger.dart';
import 'package:Kelivo/core/services/logging/flutter_logger.dart';
import 'package:Kelivo/core/services/network/request_logger.dart';
import 'package:Kelivo/core/services/search/search_service.dart';

import 'support/commit_gate.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late BusinessRepository repository;
  late CommitGate gate;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'display_chat_font_scale_v1': 1.2,
      'flutter_log_enabled_v1': false,
      // A business value in prefs must no longer win over SQLite.
      'theme_mode_v1': 'light',
    });
    gate = CommitGate();
    database = AppDatabase(
      NativeDatabase.memory(
        setup: AppDatabase.installSearchFunctions,
      ).interceptWith(gate),
    );
    repository = BusinessRepository(database);
    await repository.replaceSnapshot(
      BusinessSettingsRouter.normalizeAndRoute({
        'theme_mode_v1': 'dark',
        'theme_palette_v1': 'ocean',
        'app_launch_count_v1': 4,
        'learning_mode_enabled_v1': true,
        'learning_mode_prompt_v1': 'Learn from the database',
      }),
    );
  });

  tearDown(() async {
    await database.close();
  });

  for (final seeded in [true, false]) {
    test(
      'mobile settings leave desktop preferences inert (seeded: $seeded)',
      () async {
        const tray = 'display_desktop_show_tray_v1';
        const minimize = 'display_desktop_minimize_to_tray_on_close_v1';
        const local = {
          'desktop_autostart_hidden_v1': true,
          'window_maximized_v1': true,
          'window_width_v1': 1490.0,
        };
        SharedPreferences.setMockInitialValues(seeded ? local : {});
        final custom = ProviderConfig.defaultsFor(
          'OpenAI Custom',
        ).copyWith(models: ['saved-model']);
        await repository.replaceSnapshot(
          BusinessSettingsRouter.normalizeAndRoute({
            if (seeded) tray: false,
            if (seeded) minimize: true,
            'provider_configs_v1': jsonEncode({custom.id: custom.toJson()}),
            'providers_order_v1': [custom.id],
          }),
        );
        final calls = <String>[];
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        for (final name in ['app.desktop_startup', 'window_manager']) {
          final channel = MethodChannel(name);
          messenger.setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return null;
          });
          addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        }
        final settings = SettingsProvider(BusinessPreferences(repository));
        await settings.loaded;
        await settings.setThemeMode(ThemeMode.dark);
        settings.dispose();
        final prefs = BusinessPreferences(repository);
        final reloaded = SettingsProvider(prefs);
        addTearDown(reloaded.dispose);
        await reloaded.loaded;
        expect(reloaded.themeMode, ThemeMode.dark);
        expect(reloaded.getProviderConfig(custom.id).toJson(), custom.toJson());
        expect(calls, isEmpty);
        final device = await SharedPreferences.getInstance();
        for (final entry in local.entries) {
          expect(
            BusinessKeyRegistry.classify(entry.key),
            BusinessKeyDisposition.localOnly,
          );
          expect(device.get(entry.key), seeded ? entry.value : null);
        }
        expect([
          prefs.getBool(tray),
          prefs.getBool(minimize),
        ], seeded ? [false, true] : [null, null]);
      },
    );
  }

  test('mobile background default yields to the saved preference', () async {
    final settings = SettingsProvider(BusinessPreferences(repository));
    addTearDown(settings.dispose);
    await settings.loaded;
    expect(settings.usePureBackground, isFalse);
    await settings.setUsePureBackground(true);
    final reloaded = SettingsProvider(BusinessPreferences(repository));
    addTearDown(reloaded.dispose);
    await reloaded.loaded;
    expect(reloaded.usePureBackground, isTrue);
  });

  test(
    'disposing during initial preference load still completes loaded',
    () async {
      final settings = SettingsProvider(BusinessPreferences(repository));
      settings.dispose();
      await settings.loaded;
    },
  );

  test('an accepted launch count write survives root disposal', () async {
    final settings = SettingsProvider(BusinessPreferences(repository));
    await settings.loaded;
    final pending = settings.incrementAppLaunchCount();
    settings.dispose();
    await pending;
    final prefs = BusinessPreferences(repository);
    await prefs.load();
    expect(prefs.getInt('app_launch_count_v1'), 5);
  });

  test('a late reply cannot start a balance observer after disposal', () async {
    final settings = SettingsProvider(BusinessPreferences(repository));
    await settings.loaded;
    await settings.setProviderConfig(
      'Demo',
      ProviderConfig.defaultsFor('Demo').copyWith(
        enabled: true,
        balanceEnabled: true,
        balanceRefreshOnReply: true,
      ),
    );
    settings.dispose();
    settings.refreshBalanceAfterReply('Demo');
  });

  test(
    'queued logging choices persist without changing loggers after disposal',
    () async {
      final settings = SettingsProvider(BusinessPreferences(repository));
      await settings.loaded;
      await settings.setRequestLogEnabled(false);
      await settings.setContextLogEnabled(false);
      expect(
        [RequestLogger.enabled, ContextLogger.enabled, FlutterLogger.enabled],
        [false, false, false],
      );
      final pending = [
        settings.setRequestLogEnabled(true),
        settings.setContextLogEnabled(true),
        settings.setFlutterLogEnabled(true),
      ];
      settings.dispose();
      await Future.wait(pending);
      final saved = BusinessPreferences(repository);
      await saved.load();
      expect(saved.getBool('request_log_enabled_v1'), isTrue);
      expect(saved.getBool('context_log_enabled_v1'), isTrue);
      expect(
        (await SharedPreferences.getInstance()).getBool(
          'flutter_log_enabled_v1',
        ),
        isTrue,
      );
      expect(
        [RequestLogger.enabled, ContextLogger.enabled, FlutterLogger.enabled],
        [false, false, false],
      );
    },
  );

  test(
    'a suspended load cannot override the next root’s saved logging choices',
    () async {
      final oldPrefs = BusinessPreferences(repository);
      await oldPrefs.load();
      final settings = SettingsProvider(BusinessPreferences(repository));
      await settings.loaded;
      await settings.setRequestLogEnabled(false);
      await settings.setContextLogEnabled(false);
      settings.dispose();
      final currentPrefs = BusinessPreferences(repository);
      await currentPrefs.load();
      gate.afterCommit = true;
      final writing = Completer<void>(), resume = Completer<void>();
      gate.onNextCommit = () async {
        writing.complete();
        await resume.future;
      };
      final old = SettingsProvider(oldPrefs);
      await writing.future.timeout(const Duration(seconds: 5));
      old.dispose();
      final current = SettingsProvider(currentPrefs);
      addTearDown(current.dispose);
      try {
        await current.loaded.timeout(const Duration(seconds: 5));
        expect([RequestLogger.enabled, ContextLogger.enabled], [false, false]);
      } finally {
        resume.complete();
      }
      try {
        await old.loaded;
      } finally {
        expect([RequestLogger.enabled, ContextLogger.enabled], [false, false]);
      }
    },
  );

  for (final seedProviders in [false, true]) {
    test(
      'new grouping wins across a disposed startup: seeded=$seedProviders',
      () async {
        final prefs = BusinessPreferences(repository);
        await prefs.load();
        if (seedProviders) {
          final seed = SettingsProvider(prefs);
          await seed.loaded;
          seed.dispose();
        }
        await prefs.setMany({
          'provider_groups_v1': jsonEncode([
            {'id': 'group', 'name': 'Saved', 'createdAt': 1},
          ]),
          'provider_group_map_v1': jsonEncode({'OpenRouter': 'obsolete'}),
          'provider_group_collapsed_v1': jsonEncode({'group': false}),
        });
        final writing = Completer<void>(), resume = Completer<void>();
        final old = SettingsProvider(
          prefs,
          onProviderModelsRetired: (_) async {
            // The first provider commit follows retirement of the old presets.
            gate.onNextCommit = () async {
              writing.complete();
              await resume.future;
            };
          },
        );
        await writing.future.timeout(const Duration(seconds: 5));
        old.dispose();
        final newer = prefs.setMany({
          'provider_group_map_v1': jsonEncode({'OpenRouter': 'group'}),
          'provider_group_collapsed_v1': jsonEncode({'group': true}),
        });
        resume.complete();
        await Future.wait([old.loaded, newer]);
        final saved = BusinessPreferences(repository);
        await saved.load();
        expect(
          jsonDecode(saved.getString('provider_configs_v1')!),
          contains('OpenRouter'),
        );
        expect(jsonDecode(saved.getString('provider_group_map_v1')!), {
          'OpenRouter': 'group',
        });
        expect(jsonDecode(saved.getString('provider_group_collapsed_v1')!), {
          'group': true,
        });
      },
    );
  }

  test(
    'loads business values from SQLite and local-only values from prefs',
    () async {
      final preferences = BusinessPreferences(repository);
      final settings = SettingsProvider(preferences);

      await settings.loaded;

      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.themePaletteId, 'ocean');
      expect(settings.appLaunchCount, 4);
      expect(settings.learningModeEnabled, isTrue);
      expect(settings.learningModePrompt, 'Learn from the database');
      expect(settings.chatFontScale, 1.2);
    },
  );

  test(
    'fresh search settings offer keyless services with Bing selected',
    () async {
      final settings = SettingsProvider(BusinessPreferences(repository));
      addTearDown(settings.dispose);
      await settings.loaded;

      final services = settings.searchServices;
      expect(services, [
        isA<BingLocalOptions>(),
        isA<ExaMcpOptions>(),
        isA<DuckDuckGoOptions>(),
        isA<FirecrawlOptions>(),
        isA<AnySearchOptions>(),
        isA<KeenableOptions>(),
      ]);
      expect(services.first.id, 'default');
      expect(services.map((s) => s.id).toSet(), hasLength(services.length));
      expect(services.map((s) => s.primaryApiKey), everyElement(isEmpty));
      expect(settings.searchServiceSelected, 0);
      expect(settings.searchEnabled, isFalse);
    },
  );

  for (final pinReader in [false, true]) {
    test(
      'a preset ${pinReader ? 'page reader' : 'search selection'} survives a backup merge',
      () async {
        final settings = SettingsProvider(BusinessPreferences(repository));
        addTearDown(settings.dispose);
        await settings.loaded;
        final exa = settings.searchServices.whereType<ExaMcpOptions>().single;
        if (pinReader) {
          await settings.setWebFetchMode(exa.id);
        } else {
          await settings.setSearchServiceSelected(
            settings.searchServices.indexOf(exa),
          );
        }

        await BusinessRestoreService(repository).merge({
          'search_services_v1': jsonEncode([
            SearchServiceOptions.defaultOption.toJson(),
            TavilyOptions(id: 'imported', apiKey: 'key').toJson(),
          ]),
          'search_selected_v1': 0,
        });
        final reloaded = SettingsProvider(BusinessPreferences(repository));
        addTearDown(reloaded.dispose);
        await reloaded.loaded;
        final ids = reloaded.searchServices.map((s) => s.id);
        expect(ids, contains('imported'));
        if (pinReader) {
          expect(ids, contains(reloaded.webFetchMode));
          expect(reloaded.webFetchMode, exa.id);
        } else {
          expect(
            reloaded.searchServices[reloaded.searchServiceSelected].id,
            exa.id,
          );
        }
      },
    );
  }

  test('a saved Bing-only list stays unchanged after reload', () async {
    final settings = SettingsProvider(BusinessPreferences(repository));
    addTearDown(settings.dispose);
    await settings.loaded;
    await settings.setSearchServices([SearchServiceOptions.defaultOption]);

    final reloaded = SettingsProvider(BusinessPreferences(repository));
    addTearDown(reloaded.dispose);
    await reloaded.loaded;
    expect(reloaded.searchServices, [isA<BingLocalOptions>()]);
  });

  test('model selector folds survive reload and follow provider IDs', () async {
    const id = 'favorites'; // A provider may have the same name as the section.
    final settings = SettingsProvider(BusinessPreferences(repository));
    addTearDown(settings.dispose);
    await settings.loaded;
    await settings.setProviderConfig(id, ProviderConfig.defaultsFor(id));
    expect(settings.collapsedModelSelectorGroups, isEmpty);

    var notifications = 0;
    settings.addListener(() => notifications++);
    await Future.wait([
      settings.setModelSelectorGroupsCollapsed([id, null], collapsed: true),
      settings.setModelSelectorGroupsCollapsed([id], collapsed: false),
      settings.setModelSelectorGroupsCollapsed(['OpenRouter'], collapsed: true),
    ]);
    expect(notifications, 0);
    final reloaded = SettingsProvider(BusinessPreferences(repository));
    addTearDown(reloaded.dispose);
    await reloaded.loaded;
    expect(reloaded.collapsedModelSelectorGroups, {null, 'OpenRouter'});

    await reloaded.setModelSelectorGroupsCollapsed([id], collapsed: true);
    await reloaded.setProviderConfig(
      id,
      reloaded.getProviderConfig(id).copyWith(name: 'Renamed', enabled: false),
    );
    expect(reloaded.collapsedModelSelectorGroups, contains(id));
    await reloaded.removeProviderConfig(id);
    await reloaded.setProviderConfig(id, ProviderConfig.defaultsFor(id));
    final fresh = SettingsProvider(BusinessPreferences(repository));
    addTearDown(fresh.dispose);
    await fresh.loaded;
    expect(fresh.collapsedModelSelectorGroups, {null, 'OpenRouter'});
  });

  test(
    'stale fold IDs cannot attach to a provider created after restore',
    () async {
      const key = BusinessKeyRegistry.modelSelectorCollapsedGroupsKey;
      const id = 'missing-provider';
      final prefs = BusinessPreferences(repository);
      await prefs.setStringList(key, [id, 'OpenAI', '']);
      final settings = SettingsProvider(prefs);
      addTearDown(settings.dispose);
      await settings.loaded;
      expect(await repository.getPreference(key), ['']);
      await settings.setProviderConfig(id, ProviderConfig.defaultsFor(id));
      final fresh = SettingsProvider(BusinessPreferences(repository));
      addTearDown(fresh.dispose);
      await fresh.loaded;
      expect(fresh.collapsedModelSelectorGroups, {null});
    },
  );

  test('a repeated explicit fold retries an interrupted save', () async {
    const key = BusinessKeyRegistry.modelSelectorCollapsedGroupsKey;
    final prefs = BusinessPreferences(repository);
    final settings = SettingsProvider(prefs);
    addTearDown(settings.dispose);
    await settings.loaded;
    await expectLater(
      prefs.runWithRestoreWriteFence(() async {
        await settings.setModelSelectorGroupsCollapsed([
          'OpenRouter',
        ], collapsed: true);
        expect(await repository.getPreference(key), isNull);
        throw StateError('cancel test restore');
      }),
      throwsStateError,
    );
    await settings.setModelSelectorGroupsCollapsed([
      'OpenRouter',
    ], collapsed: true);
    expect(await repository.getPreference(key), ['OpenRouter']);
  });

  test('rebuilt providers survive cold reload', () async {
    final settings = SettingsProvider(BusinessPreferences(repository));
    addTearDown(settings.dispose);
    await settings.loaded;

    expect(settings.providersOrder.take(2), <String>[
      'OpenRouter',
      'OpenCode Free',
    ]);
    await settings.setProvidersOrder(<String>['OpenCode Free', 'OpenRouter']);
    expect(settings.providersOrder.take(2), <String>[
      'OpenCode Free',
      'OpenRouter',
    ]);

    final reloaded = SettingsProvider(BusinessPreferences(repository));
    addTearDown(reloaded.dispose);
    await reloaded.loaded;

    expect(reloaded.providersOrder.take(2), <String>[
      'OpenCode Free',
      'OpenRouter',
    ]);
  });

  test(
    'OpenRouter, both OpenCode providers and Nous Research are seeded',
    () async {
      final settings = SettingsProvider(BusinessPreferences(repository));
      addTearDown(settings.dispose);
      await settings.loaded;

      expect(settings.currentModelKey, isNull);
      expect(SettingsProvider.isBuiltInProvider('OpenRouter'), isTrue);
      expect(SettingsProvider.isBuiltInProvider('OpenCode Free'), isTrue);
      expect(SettingsProvider.isBuiltInProvider('OpenCode Zen'), isTrue);
      expect(SettingsProvider.isBuiltInProvider('Nous Research'), isTrue);
      for (final key in [
        'OpenAI',
        'Gemini',
        'Claude',
        'Grok',
        'fal',
        'Sean AI',
      ]) {
        expect(SettingsProvider.isBuiltInProvider(key), isFalse, reason: key);
        expect(settings.providerConfigs, isNot(contains(key)), reason: key);
      }
      expect(settings.providerConfigs['OpenCode Free']?.enabled, isTrue);
      expect(settings.providerConfigs['OpenCode Free']?.apiKey, 'public');
      expect(settings.providerConfigs['OpenCode Zen']?.enabled, isFalse);
      expect(settings.providerConfigs['OpenCode Zen']?.apiKey, isEmpty);
      expect(settings.providerConfigs['Nous Research']?.enabled, isFalse);
      expect(settings.providersOrder, [
        'OpenRouter',
        'OpenCode Free',
        'OpenCode Zen',
        'Nous Research',
      ]);

      final reloaded = SettingsProvider(BusinessPreferences(repository));
      addTearDown(reloaded.dispose);
      await reloaded.loaded;

      expect(reloaded.providersOrder, [
        'OpenRouter',
        'OpenCode Free',
        'OpenCode Zen',
        'Nous Research',
      ]);
      expect(
        reloaded.providerConfigs['Nous Research']?.oauthProvider?.name,
        'nous',
      );
    },
  );

  test(
    'loading adds Zen and Nous without changing saved order or groups',
    () async {
      final custom = ProviderConfig.defaultsFor(
        'OpenAI Custom',
      ).copyWith(apiKey: 'custom-key', models: ['saved-model']);
      const savedOrder = ['OpenAI Custom', 'OpenCode Free', 'OpenRouter'];
      await repository.replaceSnapshot(
        BusinessSettingsRouter.normalizeAndRoute({
          'provider_configs_v1': jsonEncode({'OpenAI Custom': custom.toJson()}),
          'providers_order_v1': savedOrder,
          'provider_groups_v1': jsonEncode([
            {'id': 'group-a', 'name': 'Custom', 'createdAt': 1},
          ]),
          'provider_group_map_v1': jsonEncode({
            'OpenAI Custom': 'group-a',
            'OpenCode Free': 'group-a',
          }),
          'provider_group_collapsed_v1': jsonEncode({'group-a': true}),
          'provider_ungrouped_position_v1': 1,
        }),
      );

      for (var reload = 0; reload < 2; reload++) {
        final settings = SettingsProvider(BusinessPreferences(repository));
        addTearDown(settings.dispose);
        await settings.loaded;

        expect(settings.providersOrder, [
          ...savedOrder,
          'OpenCode Zen',
          'Nous Research',
        ]);
        expect(
          settings.getProviderConfig('OpenAI Custom').toJson(),
          custom.toJson(),
        );
        expect(settings.providerGroups.map((group) => group.id), ['group-a']);
        expect(settings.groupIdForProvider('OpenAI Custom'), 'group-a');
        expect(settings.groupIdForProvider('OpenCode Free'), 'group-a');
        expect(settings.groupIdForProvider('OpenCode Zen'), isNull);
        expect(settings.groupIdForProvider('Nous Research'), isNull);
        expect(settings.isGroupCollapsed('group-a'), isTrue);
        expect(settings.providerUngroupedDisplayIndex, 1);
      }
    },
  );

  test(
    'saved retained and prefixed custom configurations survive reload',
    () async {
      final configs = {
        'Nous Research': ProviderConfig.defaultsFor('Nous Research'),
        for (final key in [
          'OpenRouter',
          'OpenCode Free',
          'OpenCode Zen',
          'OpenAI Custom',
          'OpenAI KelivoIN',
        ])
          key: ProviderConfig.defaultsFor(key).copyWith(
            apiKey: 'saved-$key',
            enabled: false,
            models: ['saved-model'],
            modelOverrides: const {
              'saved-model': {'type': 'chat'},
            },
          ),
      };
      final order = [
        'OpenAI KelivoIN',
        'OpenCode Free',
        'OpenAI Custom',
        'OpenRouter',
        'OpenCode Zen',
        'Nous Research',
      ];
      await repository.replaceSnapshot(
        BusinessSettingsRouter.normalizeAndRoute({
          'provider_configs_v1': jsonEncode({
            for (final entry in configs.entries)
              entry.key: entry.value.toJson(),
          }),
          'providers_order_v1': order,
        }),
      );
      for (var reload = 0; reload < 2; reload++) {
        final settings = SettingsProvider(BusinessPreferences(repository));
        addTearDown(settings.dispose);
        await settings.loaded;
        expect(settings.providersOrder, order);
        expect(settings.providerConfigs.keys.toSet(), configs.keys.toSet());
        for (final entry in configs.entries) {
          expect(
            settings.getProviderConfig(entry.key).toJson(),
            entry.value.toJson(),
          );
        }
      }
    },
  );

  test(
    'drops retired built-in configs on load and keeps custom providers',
    () async {
      final retired = ProviderConfig.defaultsFor(
        'OpenAI',
      ).copyWith(apiKey: 'user-key', models: ['gpt-4o']);
      final seeded = ProviderConfig.defaultsFor('KelivoIN');
      final custom = ProviderConfig.defaultsFor(
        'OpenAI Custom',
      ).copyWith(apiKey: 'custom-key', models: ['my-model']);
      await repository.replaceSnapshot(
        BusinessSettingsRouter.normalizeAndRoute({
          'provider_configs_v1': jsonEncode({
            'OpenAI': retired.toJson(),
            'KelivoIN': seeded.toJson(),
            'OpenAI Custom': custom.toJson(),
          }),
          'providers_order_v1': ['OpenAI', 'KelivoIN', 'OpenAI Custom'],
          'selected_model_v1': 'OpenAI::gpt-4o',
          'title_model_v1': 'OpenAI::gpt-4o',
          'translate_model_v1': 'OpenAI::gpt-4o',
          'pinned_models_v1': ['OpenAI::gpt-4o', 'OpenAI Custom::my-model'],
          'reasoning_choice_by_model_v1': jsonEncode({
            'OpenAI::gpt-4o': {'level': 'high'},
            'OpenAI Custom::my-model': {'level': 'off'},
          }),
          BusinessKeyRegistry.subagentModelsKey: jsonEncode([
            ['OpenAI', 'gpt-4o'],
            ['OpenAI Custom', 'my-model'],
          ]),
        }),
      );

      final settings = SettingsProvider(BusinessPreferences(repository));
      addTearDown(settings.dispose);
      await settings.loaded;

      expect(settings.providerConfigs, isNot(contains('OpenAI')));
      expect(settings.providerConfigs, isNot(contains('KelivoIN')));
      expect(
        settings.getProviderConfig('OpenAI Custom').toJson(),
        custom.toJson(),
      );
      expect(settings.providersOrder, [
        'OpenAI Custom',
        'OpenRouter',
        'OpenCode Free',
        'OpenCode Zen',
        'Nous Research',
      ]);
      expect(settings.currentModelKey, isNull);
      expect(settings.titleModelKey, isNull);
      expect(settings.translateModelKey, isNull);
      expect(settings.pinnedModels, {'OpenAI Custom::my-model'});
      expect(settings.reasoningChoiceFor('OpenAI', 'gpt-4o'), isNull);
      expect(
        settings.reasoningChoiceFor('OpenAI Custom', 'my-model'),
        isNotNull,
      );
      expect(settings.subagentModels, [
        (providerKey: 'OpenAI Custom', modelId: 'my-model'),
      ]);

      final saved = BusinessPreferences(repository);
      await saved.load();
      final configs =
          jsonDecode(saved.getString('provider_configs_v1')!) as Map;
      expect(configs, isNot(contains('OpenAI')));
      expect(configs, contains('OpenAI Custom'));
      expect(configs, contains('OpenRouter'));
      expect(configs, contains('OpenCode Free'));
      expect(configs, contains('OpenCode Zen'));
      expect(configs, contains('Nous Research'));
      expect(saved.getString('selected_model_v1'), isNull);
      expect(saved.getString('title_model_v1'), isNull);
      expect(saved.getString('translate_model_v1'), isNull);
    },
  );

  test(
    'retirement visits every exact key even with no saved retired settings',
    () async {
      const retiredKeys = {
        'OpenAI',
        'Gemini',
        'STA1N API',
        'KelivoIN',
        '10dian-API',
        'Sean AI',
        'DeepSeek',
        'SiliconFlow',
        'AIhubmix',
        'LAYSO AI',
        'x6.ai',
        '随想AI中转站',
        'Mumu API',
        '芯云',
        'MaruCode',
        '砂糖酒馆',
        'Vercel',
        'Aliyun',
        'Zhipu AI',
        'Claude',
        'Grok',
        'ByteDance',
        'fal',
        'Replicate',
        'ModelScope',
        'BytePlus',
        'Tensdaq',
      };
      final custom = ProviderConfig.defaultsFor(
        'OpenAI KelivoIN',
      ).copyWith(apiKey: 'custom-key', models: ['saved']);
      await repository.replaceSnapshot(
        BusinessSettingsRouter.normalizeAndRoute({
          'provider_configs_v1': jsonEncode({
            'OpenAI KelivoIN': custom.toJson(),
          }),
          'selected_model_v1': 'OpenAI KelivoIN::saved',
        }),
      );
      for (var reload = 0; reload < 2; reload++) {
        final visited = <String>[];
        final settings = SettingsProvider(
          BusinessPreferences(repository),
          onProviderModelsRetired: (key) async {
            visited.add(key);
          },
        );
        addTearDown(settings.dispose);
        await settings.loaded;
        expect(visited, unorderedEquals(retiredKeys));
        expect(settings.currentModelKey, 'OpenAI KelivoIN::saved');
        expect(
          settings.getProviderConfig('OpenAI KelivoIN').toJson(),
          custom.toJson(),
        );
      }
    },
  );

  test(
    'persists representative settings and restores them on cold reload',
    () async {
      final settings = SettingsProvider(BusinessPreferences(repository));
      await settings.loaded;

      await settings.setThemeMode(ThemeMode.light);
      await settings.setThemePalette('forest');
      await settings.incrementAppLaunchCount();
      await settings.setLearningModeEnabled(false);
      await settings.setLearningModePrompt('Updated prompt');
      await settings.setChatFontScale(1.35);

      final reloaded = SettingsProvider(BusinessPreferences(repository));
      await reloaded.loaded;

      expect(reloaded.themeMode, ThemeMode.light);
      expect(reloaded.themePaletteId, 'forest');
      expect(reloaded.appLaunchCount, 5);
      expect(reloaded.learningModeEnabled, isFalse);
      expect(reloaded.learningModePrompt, 'Updated prompt');
      expect(reloaded.chatFontScale, 1.35);

      final localPreferences = await SharedPreferences.getInstance();
      expect(localPreferences.getDouble('display_chat_font_scale_v1'), 1.35);
      expect(localPreferences.getString('theme_mode_v1'), 'light');
    },
  );

  test(
    'fractional chat scale and optional code size round-trip locally',
    () async {
      final settings = SettingsProvider(BusinessPreferences(repository));
      await settings.loaded;
      expect(settings.codeFontSize, isNull);
      await settings.setChatFontScale(.9375);
      await settings.setCodeFontSize(13.6);
      final copy = settings.copyWith();
      expect(copy.codeFontSize, 13.6);
      final reloaded = SettingsProvider(BusinessPreferences(repository));
      await reloaded.loaded;
      expect(reloaded.chatFontScale, .9375);
      expect(reloaded.codeFontSize, 13.6);
      final local = await SharedPreferences.getInstance();
      expect(local.getDouble(BusinessKeyRegistry.codeFontSizeKey), 13.6);
      await reloaded.setCodeFontSize(999);
      expect(reloaded.codeFontSize, SettingsProvider.maxCodeFontSize);
      await reloaded.setCodeFontSize(0);
      expect(reloaded.codeFontSize, SettingsProvider.minCodeFontSize);
      await reloaded.setCodeFontSize(null);
      expect(local.containsKey(BusinessKeyRegistry.codeFontSizeKey), isFalse);
      expect(reloaded.chatFontScale, .9375);
    },
  );

  test(
    'copyWith keeps the in-memory snapshot without starting another load',
    () async {
      final preferences = BusinessPreferences(repository);
      final settings = SettingsProvider(preferences);
      await settings.loaded;

      await settings.setAsrServices(<AsrServiceOptions>[
        SystemAsrOptions(id: 'copy-system'),
      ]);

      await repository.setPreference('search_enabled_v1', true);
      final copy = settings.copyWith(searchAutoTestOnLaunch: true);
      await copy.loaded;

      expect(copy.searchEnabled, settings.searchEnabled);
      expect(copy.searchAutoTestOnLaunch, isTrue);
      expect(copy.selectedAsrServiceId, 'copy-system');
    },
  );

  test('ASR is opt-in and persists services with a stable selection', () async {
    final settings = SettingsProvider(BusinessPreferences(repository));
    await settings.loaded;

    expect(settings.asrServices, isEmpty);
    expect(settings.selectedAsrService, isNull);

    final system = SystemAsrOptions(id: 'system-asr', localeId: 'zh_CN');
    final openAi = OpenAiRealtimeAsrOptions(
      id: 'openai-asr',
      apiKey: 'test-key',
    );
    await settings.setAsrServices(<AsrServiceOptions>[system, openAi]);
    expect(settings.selectedAsrServiceId, system.id);
    await settings.setSelectedAsrServiceId(openAi.id);

    final reloaded = SettingsProvider(BusinessPreferences(repository));
    await reloaded.loaded;

    expect(reloaded.asrServices, hasLength(2));
    expect(reloaded.selectedAsrServiceId, openAi.id);
    expect(reloaded.selectedAsrService, isA<OpenAiRealtimeAsrOptions>());
    expect(
      (reloaded.selectedAsrService! as OpenAiRealtimeAsrOptions).apiKey,
      'test-key',
    );
  });

  test(
    'removing the selected ASR falls back to the first remaining service',
    () async {
      final settings = SettingsProvider(BusinessPreferences(repository));
      await settings.loaded;
      final first = SystemAsrOptions(id: 'first');
      final second = MimoAsrOptions(id: 'second', apiKey: 'test-key');
      await settings.setAsrServices(<AsrServiceOptions>[first, second]);
      await settings.setSelectedAsrServiceId(second.id);

      await settings.setAsrServices(<AsrServiceOptions>[first]);
      expect(settings.selectedAsrServiceId, first.id);
      await settings.setAsrServices(const <AsrServiceOptions>[]);
      expect(settings.selectedAsrServiceId, isNull);
    },
  );
}
