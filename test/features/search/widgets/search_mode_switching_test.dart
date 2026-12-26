import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:Kelivo/core/models/avatar_config.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/search/search_service.dart';
import 'package:Kelivo/core/services/api/builtin_tools.dart';
import 'package:Kelivo/features/search/widgets/search_service_avatar.dart';
import 'package:Kelivo/features/search/widgets/search_settings_sheet.dart';
import 'package:Kelivo/l10n/app_localizations.dart';

import '../../../support/business_test_harness.dart';

const _providerKey = 'Gemini';
const _modelId = 'gemini-test';
const _searchIcon = AvatarConfig(
  type: AvatarType.icon,
  value: 'assets/icons/brave-color.svg',
);

class _Fixture {
  const _Fixture({required this.settings, required this.assistants});

  final SettingsProvider settings;
  final AssistantProvider assistants;
}

Future<_Fixture> _createFixture() async {
  final harness = await createBusinessTestHarness();
  final settings = SettingsProvider(harness.preferences);
  final assistants = AssistantProvider(preferences: harness.preferences);
  await Future.wait([settings.loaded, assistants.loaded]);
  await settings.updateSearchService(
    SearchServiceOptions.defaultOption,
    avatar: _searchIcon,
  );

  await settings.setProviderConfig(
    _providerKey,
    ProviderConfig(
      id: _providerKey,
      enabled: true,
      name: _providerKey,
      apiKey: '',
      baseUrl: '',
      providerType: ProviderKind.google,
      models: const [_modelId],
      modelOverrides: const {
        _modelId: {
          'builtInTools': [BuiltInToolNames.search],
        },
      },
    ),
  );
  await settings.setCurrentModel(_providerKey, _modelId);
  final assistantId = await assistants.addAssistant(name: 'Test');
  await assistants.setCurrentAssistant(assistantId);

  return _Fixture(settings: settings, assistants: assistants);
}

Widget _app({required _Fixture fixture, required Widget home}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SettingsProvider>.value(value: fixture.settings),
      ChangeNotifierProvider<AssistantProvider>.value(
        value: fixture.assistants,
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    ),
  );
}

void _expectExaSearchEnabled(_Fixture fixture) {
  expect(fixture.assistants.currentSearchEnabled, isTrue);
  final settings = fixture.settings;
  expect(
    settings.searchServices[settings.searchServiceSelected],
    isA<ExaMcpOptions>(),
  );
  expect(
    BuiltInToolsHelper.isBuiltInSearchEnabled(
      cfg: fixture.settings.getProviderConfig(_providerKey),
      modelId: _modelId,
    ),
    isFalse,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'mobile sheet keeps external providers visible at ${width.toInt()}px',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final fixture = await _createFixture();

        await tester.pumpWidget(
          _app(
            fixture: fixture,
            home: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showSearchSettingsSheet(
                    context,
                    chatModelProviderKey: _providerKey,
                    chatModelId: _modelId,
                  ),
                  child: const Text('Open mobile search'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open mobile search'));
        await tester.pumpAndSettle();

        expect(find.text('Built-in Search'), findsOneWidget);
        expect(find.text('Web Search'), findsOneWidget);
        expect(find.text('Bing (Local)'), findsOneWidget);
        expect(
          tester
              .widget<SearchServiceAvatar>(
                find.byType(SearchServiceAvatar).first,
              )
              .avatar,
          _searchIcon,
        );

        await tester.tap(find.text('Exa MCP'));
        await tester.pumpAndSettle();

        _expectExaSearchEnabled(fixture);
      },
    );
  }
}
