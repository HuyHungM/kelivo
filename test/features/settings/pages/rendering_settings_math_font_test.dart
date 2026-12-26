import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/features/settings/pages/display_settings_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/business_test_harness.dart';

void main() {
  test('chat math font survives a restart and provider copies', () async {
    final harness = await createBusinessTestHarness();
    final settings = SettingsProvider(harness.preferences);
    addTearDown(settings.dispose);
    await settings.loaded;
    expect(settings.chatMathFont, ChatMathFont.standard);
    for (final font in [ChatMathFont.stixTwo, ChatMathFont.standard]) {
      await settings.setChatMathFont(font);
      final copy = settings.copyWith();
      expect(copy.chatMathFont, font);
      copy.dispose();
      final reloaded = SettingsProvider(
        BusinessPreferences(harness.repository),
      );
      await reloaded.loaded;
      expect(reloaded.chatMathFont, font);
      reloaded.dispose();
    }
  });

  for (final width in [390.0, 1400.0]) {
    testWidgets(
      'the rendering settings picker saves the chat math font at width $width',
      (tester) async {
        tester.view.physicalSize = Size(width, width < 1200 ? 844 : 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final settings = (await tester.runAsync(() async {
          final settings = SettingsProvider(createBusinessTestPreferences());
          await settings.loaded;
          return settings;
        }))!;
        addTearDown(settings.dispose);
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: settings,
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const RenderingSettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final label = find.text('Math font');
        await tester.scrollUntilVisible(
          label,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final trigger = label;
        expect(settings.chatMathFont, ChatMathFont.standard);
        for (final font in [ChatMathFont.stixTwo, ChatMathFont.standard]) {
          await tester.tap(trigger);
          await tester.pumpAndSettle();
          final option = font == ChatMathFont.stixTwo
              ? 'STIX Two Math'
              : 'Default';
          await tester.tap(find.text(option).last);
          await tester.pumpAndSettle();
          expect(settings.chatMathFont, font);
        }
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
