import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/settings/pages/display_settings_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/ios_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/business_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const hapticsChannel = MethodChannel('haptic_feedback');
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(hapticsChannel, (_) async => null);
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(hapticsChannel, null);
  });
  for (final width in [390.0, 1400.0]) {
    testWidgets(
      'rendering settings persist both block styles at width $width',
      (tester) async {
        tester.view.physicalSize = Size(width, width < 1200 ? 844 : 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final harness = (await tester.runAsync(() async {
          final preferences = createBusinessTestPreferences();
          final settings = SettingsProvider(preferences);
          await settings.loaded;
          return (preferences: preferences, settings: settings);
        }))!;
        final preferences = harness.preferences;
        final settings = harness.settings;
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
        final scrollable = find.byType(Scrollable).first;
        for (final (labelText, key, read, defaultValue) in [
          (
            'Legacy code block style',
            'display_use_legacy_code_block_style_v1',
            () => settings.useLegacyCodeBlockStyle,
            true,
          ),
          (
            'Legacy collapsible block style',
            'display_use_legacy_details_block_style_v1',
            () => settings.useLegacyDetailsBlockStyle,
            false,
          ),
        ]) {
          final label = find.text(labelText);
          await tester.scrollUntilVisible(label, 300, scrollable: scrollable);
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
          expect(tester.widget<IosSwitch>(toggle).value, defaultValue);
          for (final enabled in [!defaultValue, defaultValue]) {
            await tester.runAsync(() async {
              await tester.tap(toggle);
              await preferences.flushPendingWrites();
            });
            await tester.pumpAndSettle();
            expect(read(), enabled);
            expect(settings.useLegacyInlineCodeStyle, isFalse);
            expect(tester.widget<IosSwitch>(toggle).value, enabled);
            expect(preferences.getBool(key), enabled);
          }
        }
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
