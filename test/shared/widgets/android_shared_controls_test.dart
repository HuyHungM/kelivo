import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:Kelivo/features/home/widgets/conversation_system_prompt_editor.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/action_sheet.dart';
import 'package:Kelivo/shared/widgets/adaptive_form.dart';
import 'package:Kelivo/shared/widgets/form_sheet.dart';
import 'package:Kelivo/shared/widgets/ios_date_picker.dart';
import 'package:Kelivo/shared/widgets/ios_time_picker.dart';
import 'package:Kelivo/shared/widgets/option_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> setSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> open(
    WidgetTester tester,
    Future<void> Function(BuildContext) action,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => action(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('wide Android action and option menus stay mobile sheets', (
    tester,
  ) async {
    await setSize(tester, const Size(1280, 800));
    await open(
      tester,
      (context) => showMobileActionSheet(
        context,
        items: [ActionSheetItem(label: 'Choice', onTap: () {})],
      ),
    );
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Choice'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await showOptionSheet<String>(
                  context,
                  title: 'Options',
                  items: const [
                    OptionSheetItem(value: 'a', label: 'Alpha'),
                    OptionSheetItem(value: 'b', label: 'Beta'),
                  ],
                );
              },
              child: const Text('options'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('options'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(selected, 'b');
  }, variant: TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('wide Android adaptive forms use the mobile form sheet', (
    tester,
  ) async {
    await setSize(tester, const Size(1280, 800));
    await open(tester, (context) async {
      await showAdaptiveForm<void>(
        context,
        builder: (_) =>
            const AdaptiveForm(title: 'Mobile form', children: [Text('Body')]),
      );
    });
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(FormSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant({TargetPlatform.android}));

  for (final size in [const Size(390, 844), const Size(1280, 800)]) {
    testWidgets('Android date picker uses a sheet at $size', (tester) async {
      await setSize(tester, size);
      DateTime? selected;
      await open(tester, (context) async {
        selected = await showIosDatePicker(
          context,
          firstDate: DateTime(2026, 1, 1),
          lastDate: DateTime(2026, 12, 31),
          initialDate: DateTime(2026, 5, 20),
          title: 'Date',
        );
      });
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      await tester.tap(find.text('21'));
      await tester.pumpAndSettle();
      expect(selected, DateTime(2026, 5, 21));
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant({TargetPlatform.android}));
  }

  for (final size in [const Size(390, 844), const Size(1280, 800)]) {
    testWidgets('Android time picker uses the mobile sheet at $size', (
      tester,
    ) async {
      await setSize(tester, size);
      int? selected;
      await open(tester, (context) async {
        selected = await showIosTimePicker(
          context,
          initialMinutes: 9 * 60 + 41,
          title: 'Time',
        );
      });
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(
        find.byKey(const ValueKey('ios-time-picker-mobile-sheet')),
        findsOneWidget,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(selected, 9 * 60 + 41);
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant({TargetPlatform.android}));
  }

  for (final size in [const Size(390, 844), const Size(1280, 800)]) {
    testWidgets('Android system prompt editor uses a form sheet at $size', (
      tester,
    ) async {
      await setSize(tester, size);
      String? result;
      await open(tester, (context) async {
        result = await showConversationSystemPromptEditor(
          context,
          initial: 'Original',
        );
      });
      expect(find.byType(FormSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('conversation-system-prompt-input')),
        'Updated',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(result, 'Updated');
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant({TargetPlatform.android}));
  }

  testWidgets('landscape Android time picker scrolls to its actions', (
    tester,
  ) async {
    await setSize(tester, const Size(844, 320));
    int? selected;
    await open(tester, (context) async {
      selected = await showIosTimePicker(
        context,
        initialMinutes: 9 * 60 + 41,
        title: 'Landscape time',
      );
    });
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(selected, 9 * 60 + 41);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('landscape Android calendar scrolls within large bounds', (
    tester,
  ) async {
    await setSize(tester, const Size(844, 320));
    await open(tester, (context) async {
      await showIosDatePicker(
        context,
        firstDate: DateTime(2020, 1, 1),
        lastDate: DateTime(2030, 12, 31),
        initialDate: DateTime(2026, 5, 20),
        title: 'Landscape date',
      );
    });
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('ios-date-picker-title')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('ios-date-picker-months')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('ios-date-picker-month-6')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('21'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('21'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant({TargetPlatform.android}));
}
