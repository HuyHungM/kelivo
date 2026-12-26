import 'package:Kelivo/core/models/chat_message.dart';
import 'package:Kelivo/core/models/quote_ref.dart';
import 'package:Kelivo/features/chat/widgets/quote_interaction_scope.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/app_selection_area.dart';
import 'package:Kelivo/shared/widgets/android_text_selection_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/shared/markdown/markdown_with_code_highlight.dart';
import 'package:provider/provider.dart';
import '../../support/business_test_harness.dart';
import '../../support/markdown_render_helpers.dart';
import '../../support/android_selection_menu_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AndroidSelectionMenuMock androidMenu;
  setUp(() => androidMenu = AndroidSelectionMenuMock());
  tearDown(() => androidMenu.dispose());
  for (final source in [
    'Earlier target\n\n```dart\ntarget();\n```',
    'Earlier target\n\n| Column | Other |\n| --- | --- |\n| target | value |',
  ]) {
    testWidgets(
      'streaming Markdown captures original code/table offsets: $source',
      (tester) async {
        final received = <QuoteRef>[];
        final actions = QuoteInteractionController(
          onQuote: (quote) async => received.add(quote),
          onJump: (_) async => true,
          sourceExists: (_) async => true,
        );
        final text = ValueNotifier(source);
        addTearDown(actions.dispose);
        addTearDown(text.dispose);
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => SettingsProvider(createBusinessTestPreferences()),
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: QuoteInteractionScope(
                  controller: actions,
                  child: Padding(
                    padding: const EdgeInsets.all(60),
                    child: ValueListenableBuilder<String>(
                      valueListenable: text,
                      builder: (context, value, _) => AppSelectionArea(
                        message: ChatMessage(
                          id: 'stream',
                          role: 'assistant',
                          conversationId: 'c',
                          content: value,
                          isStreaming: true,
                        ),
                        child: MarkdownWithCodeHighlight(
                          text: value,
                          streaming: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final paragraph = markdownParagraphs(tester).lastWhere(
          (paragraph) => paragraph.text.toPlainText().contains('target'),
        );
        Offset point(int index, bool trailing) {
          final box = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: index, extentOffset: index + 1),
              )
              .single;
          return paragraph.localToGlobal(
            Offset(
              trailing ? box.right - 1 : box.left + 1,
              box.toRect().center.dy,
            ),
          );
        }

        await tester.longPressAt(point(0, false));
        await tester.pumpAndSettle();
        expect(find.byType(AndroidTextSelectionToolbar), findsOneWidget);
        text.value += '\n\nMore generated content';
        await tester.pumpAndSettle();
        await androidMenu.press('Quote');
        await tester.pumpAndSettle();
        expect(received.single.start, source.lastIndexOf('target'));
        expect(received.single.end, source.lastIndexOf('target') + 6);
        // Table projections may include a structural row separator; offsets
        // still identify exactly the selected cell text in the stored source.
        expect(received.single.text.trim(), 'target');
        await tester.pumpWidget(const SizedBox());
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }

  Future<void> mount(
    WidgetTester tester,
    List<QuoteRef> received, {
    double top = 80,
  }) async {
    final actions = QuoteInteractionController(
      onQuote: (quote) async {
        received.add(quote);
      },
      onJump: (_) async => true,
      sourceExists: (_) async => true,
    );
    addTearDown(actions.dispose);
    final message = ChatMessage(
      id: 'm',
      role: 'assistant',
      content: 'alpha beta gamma',
      conversationId: 'c',
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: QuoteInteractionScope(
            controller: actions,
            child: Padding(
              padding: EdgeInsets.only(top: top),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    AppSelectionArea(
                      message: message,
                      child: const Text(
                        'alpha beta gamma',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 1200),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Android message Select all retires stale actions and keeps Copy available',
    (tester) async {
      const source = 'alpha beta gamma';
      String? clipboard;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final received = <QuoteRef>[];
      await mount(tester, received);
      await tester.longPress(find.text(source));
      await tester.pumpAndSettle();
      expect(androidMenu.isShown, isTrue);
      final previousMenu = androidMenu.menu;
      final copyIndex = androidMenu.labels.indexOf('Copy');
      final quoteIndex = androidMenu.labels.indexOf('Quote');
      await androidMenu.press('Select all');
      // These events may already be queued while SelectableRegion replaces its
      // overlay. They must not execute callbacks holding the old partial snapshot.
      await androidMenu.event('action', previousMenu, index: copyIndex);
      await androidMenu.event('action', previousMenu, index: quoteIndex);
      expect(clipboard, isNull);
      expect(received, isEmpty);
      await tester.pumpAndSettle();
      expect(androidMenu.isShown, isTrue);
      await androidMenu.event('action', previousMenu, index: copyIndex);
      expect(clipboard, isNull);
      expect(androidMenu.isShown, isTrue);
      await androidMenu.press('Copy');
      await tester.pumpAndSettle();
      expect(clipboard, source);
      expect(androidMenu.isShown, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'mobile selection preserves system actions and exposes quote with platform translation labels',
    (tester) async {
      const translation = MethodChannel('app.ios_translation');
      const nativeMenu = MethodChannel('app.ios_selection_menu');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        translation,
        (_) async => true,
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        nativeMenu,
        (_) async => false,
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.processText,
        (call) async => call.method == 'ProcessText.queryTextActions'
            ? {for (var i = 0; i < 24; i++) 'external-$i': 'External $i'}
            : null,
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.processText,
          null,
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          translation,
          null,
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          nativeMenu,
          null,
        );
      });
      final received = <QuoteRef>[];
      await mount(tester, received);
      await tester.longPress(find.text('alpha beta gamma'));
      await tester.pumpAndSettle();
      expect(find.byType(AndroidTextSelectionToolbar), findsOneWidget);
      expect(androidMenu.labels.take(5), [
        'Copy',
        'Quote',
        'Translate',
        'Copy as Markdown',
        'Copy rich text',
      ]);
      expect(androidMenu.labels, containsAll(['External 0', 'External 23']));
      expect(
        androidMenu.items.take(5).every((item) => item['overflow'] == false),
        isTrue,
      );
      expect(
        androidMenu.items.skip(5).every((item) => item['overflow'] == true),
        isTrue,
      );
      await androidMenu.press('Quote');
      await tester.pumpAndSettle();
      expect(received, hasLength(1));
      expect(received.single.text, isNotEmpty);
      await tester.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
