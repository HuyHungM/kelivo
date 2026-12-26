import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/settings/pages/display_settings_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/form_sheet.dart';
import 'package:Kelivo/shared/widgets/text_input_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/business_test_harness.dart';

void main() {
  for (final wide in [false, true]) {
    testWidgets(
      'saves the text attachment limit in ${wide ? 'wide' : 'phone'} settings',
      (tester) async {
        final prefs = createBusinessTestPreferences();
        final settings = SettingsProvider(prefs);
        addTearDown(settings.dispose);
        await settings.loaded;
        tester.view.physicalSize = Size(wide ? 1400 : 400, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: settings,
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const BehaviorStartupSettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final label = find.text('Text attachment read limit (MiB)');
        final scroll = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(label, 400, scrollable: scroll);
        await tester.pumpAndSettle();
        await tester.tap(label);
        await tester.pumpAndSettle();
        final field = find.descendant(
          of: find.byType(TextInputDialog),
          matching: find.byType(TextField),
        );
        final actions = find.widgetWithText(FormSheetActions, 'OK');
        expect(tester.widget<TextField>(field).controller!.text, '32');
        await tester.enterText(field, '0');
        await tester.pump();
        expect(tester.widget<FormSheetActions>(actions).onConfirm, isNull);
        await tester.enterText(field, '64');
        await tester.pump();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(settings.textAttachmentLimitMiB, 64);
        final reopened = SettingsProvider(prefs);
        addTearDown(reopened.dispose);
        await reopened.loaded;
        expect(reopened.textAttachmentLimitMiB, 64);
      },
    );
  }
}
