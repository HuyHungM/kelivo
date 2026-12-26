import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/settings/pages/display_settings_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/ios_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/business_test_harness.dart';

void main() {
  for (final width in [390.0, 1400.0]) {
    testWidgets(
      'rendering settings opt in to legacy inline code at width $width',
      (tester) async {
        tester.view.physicalSize = Size(width, width < 1200 ? 844 : 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final preferences = createBusinessTestPreferences();
        final settings = SettingsProvider(preferences);
        addTearDown(settings.dispose);
        await settings.loaded;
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
        final label = find.text('Legacy inline code style');
        await tester.scrollUntilVisible(
          label,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final toggle = find.descendant(
          of: find.ancestor(
            of: label,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Row &&
                  widget.children.any((child) => child is IosSwitch),
            ),
          ),
          matching: find.byType(IosSwitch),
        );
        expect(tester.widget<IosSwitch>(toggle).value, isFalse);
        for (final enabled in [true, false]) {
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(settings.useLegacyInlineCodeStyle, enabled);
          expect(tester.widget<IosSwitch>(toggle).value, enabled);
          expect(
            preferences.getBool('display_use_legacy_inline_code_style_v1'),
            enabled,
          );
        }
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
