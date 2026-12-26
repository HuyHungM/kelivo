import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/chat/widgets/token_display_widget.dart';
import 'package:Kelivo/features/settings/pages/display_settings_page.dart';
import 'package:Kelivo/features/settings/pages/token_usage_display_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/ios_checkbox.dart';
import 'package:Kelivo/shared/widgets/ios_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/business_test_harness.dart';

void main() {
  for (final width in [402.0, 1280.0]) {
    testWidgets(
      'footer choices update the preview and survive reload at width $width',
      (tester) async {
        final prefs = createBusinessTestPreferences();
        final settings = SettingsProvider(prefs);
        await settings.loaded;
        addTearDown(settings.dispose);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, width < 1200 ? 874 : 900);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: settings,
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ChatItemDisplaySettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final entry = find.text('Token usage display');
        await tester.scrollUntilVisible(
          entry,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(entry);
        await tester.pumpAndSettle();
        expect(find.byType(TokenUsageDisplayPage), findsOneWidget);
        final preview = find.byType(TokenFooterLabel);
        Finder previewText(String text) =>
            find.descendant(of: preview, matching: find.textContaining(text));
        expect(previewText('14.3k tokens'), findsOneWidget);
        expect(previewText('tok/s'), findsNothing);
        final choices = find.byType(IosCheckbox);
        final total = choices.at(TokenFooterItem.total.index);
        final speed = choices.at(TokenFooterItem.speed.index);
        expect(choices, findsNWidgets(TokenFooterItem.values.length));
        expect(tester.widget<IosCheckbox>(total).onChanged, isNull);
        await tester.tap(total);
        await tester.pumpAndSettle();
        expect(settings.tokenFooterItems, {TokenFooterItem.total});
        await tester.tap(speed);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Request count'));
        await tester.pumpAndSettle();
        expect(previewText('86.2 tok/s'), findsOneWidget);
        expect(previewText('3 requests'), findsOneWidget);
        await tester.tap(find.text('Total tokens'));
        await tester.pumpAndSettle();
        expect(previewText('tokens'), findsNothing);
        await tester.tap(find.text('Below actions').last);
        await tester.pumpAndSettle();
        final turn = find.byWidgetPredicate(
          (w) => w is IosSwitch && w.semanticLabel!.contains('whole-turn'),
        );
        await tester.ensureVisible(turn);
        await tester.pumpAndSettle();
        expect(settings.showTotalTokens, isFalse);
        await tester.tap(find.text('Show whole-turn totals'));
        await tester.pumpAndSettle();
        expect(settings.showTotalTokens, isTrue);
        await tester.tap(turn);
        await tester.pumpAndSettle();
        expect(settings.showTotalTokens, isFalse);
        await tester.tap(turn);
        await tester.pumpAndSettle();
        expect(settings.tokenFooterPlacement, TokenFooterPlacement.below);
        expect(settings.showTotalTokens, isTrue);
        final conversationCost = find.byWidgetPredicate(
          (w) =>
              w is IosSwitch &&
              w.semanticLabel == 'Show conversation cost in usage details',
        );
        await tester.ensureVisible(conversationCost);
        expect(settings.showConversationCost, isFalse);
        await tester.tap(conversationCost);
        await tester.pumpAndSettle();
        expect(settings.showConversationCost, isTrue);
        final conversationTokens = find.byWidgetPredicate(
          (w) =>
              w is IosSwitch &&
              w.semanticLabel == 'Show conversation tokens in usage details',
        );
        await tester.ensureVisible(conversationTokens);
        expect(settings.showConversationTokens, isFalse);
        await tester.tap(conversationTokens);
        await tester.pumpAndSettle();
        expect(settings.showConversationTokens, isTrue);
        expect(settings.showConversationCost, isTrue);

        tester.platformDispatcher.localesTestValue = const [Locale('zh')];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await tester.pumpAndSettle();
        expect(settings.useEnglishTokenFooter, isFalse);
        expect(previewText('3 次请求'), findsOneWidget);
        final englishFooter = find.byWidgetPredicate(
          (w) => w is IosSwitch && w.semanticLabel == '用量行使用英文',
        );
        await tester.ensureVisible(englishFooter);
        await tester.tap(englishFooter);
        await tester.pumpAndSettle();
        expect(previewText('3 requests'), findsOneWidget);
        expect(find.text('请求次数'), findsOneWidget);
        expect(find.text('3 requests'), findsOneWidget);
        expect(find.text('Cache 73.8%'), findsOneWidget);

        final loaded = SettingsProvider(prefs);
        await loaded.loaded;
        addTearDown(loaded.dispose);
        expect(loaded.tokenFooterItems, {
          TokenFooterItem.speed,
          TokenFooterItem.requests,
        });
        expect(loaded.tokenFooterPlacement, TokenFooterPlacement.below);
        expect(loaded.showTotalTokens, isTrue);
        expect(loaded.showConversationTokens, isTrue);
        expect(loaded.showConversationCost, isTrue);
        expect(loaded.useEnglishTokenFooter, isTrue);
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
