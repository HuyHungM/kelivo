import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:Kelivo/core/models/chat_input_data.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/l10n/app_localizations.dart';

import '../../../support/business_test_harness.dart';

void main() {
  const androidPlatform = TargetPlatformVariant({TargetPlatform.android});

  TestWidgetsFlutterBinding.ensureInitialized();
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory appData;

  setUpAll(() async {
    appData = await Directory.systemTemp.createTemp('chat_input_bar_focus_');
    messenger.setMockMethodCallHandler(pathProvider, (_) async => appData.path);
  });

  tearDownAll(() async {
    messenger.setMockMethodCallHandler(pathProvider, null);
    await appData.delete(recursive: true);
  });

  Future<SettingsProvider> pumpBar(
    WidgetTester tester,
    TextEditingController controller,
    FocusNode focusNode, {
    FocusNode? otherFocusNode,
    Future<ChatInputSubmissionResult> Function(ChatInputData)? onSend,
  }) async {
    final settings = (await tester.runAsync(() async {
      final provider = SettingsProvider(createBusinessTestPreferences());
      await provider.loaded;
      if (onSend != null) await provider.setEnterToSendOnMobile(true);
      return provider;
    }))!;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(
            value: AssistantProvider(
              preferences: createBusinessTestPreferences(),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                if (otherFocusNode != null)
                  TextField(focusNode: otherFocusNode),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ChatInputBar(
                      controller: controller,
                      focusNode: focusNode,
                      onSend: onSend,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return settings;
  }

  Future<void> switchAwayAndBack(
    WidgetTester tester, {
    required bool minimized,
  }) async {
    final states = [
      AppLifecycleState.inactive,
      if (minimized) ...[AppLifecycleState.hidden, AppLifecycleState.inactive],
      AppLifecycleState.resumed,
    ];
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 350));
  }

  for (final longDraft in [false, true]) {
    for (final minimized in [false, true]) {
      testWidgets('desktop restores focus and selection after '
          '${minimized ? 'minimizing' : 'Alt+Tab'} '
          '(${longDraft ? 'long' : 'short'} draft)', (tester) async {
        final source = longDraft ? 'draft text\n' * 500 : 'draft text';
        final controller = TextEditingController(text: source);
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        await pumpBar(tester, controller, focusNode);

        focusNode.requestFocus();
        await tester.pumpAndSettle();
        const selection = TextSelection(baseOffset: 1, extentOffset: 4);
        controller.selection = selection;
        await tester.pump();
        expect(focusNode.hasPrimaryFocus, isTrue);

        // Repeat to catch restoration that only works on the first switch.
        for (var i = 0; i < 2; i++) {
          await switchAwayAndBack(tester, minimized: minimized);
          expect(focusNode.hasPrimaryFocus, isTrue);
          expect(controller.text, source);
          expect(controller.selection, selection);
        }

        // A real key event must edit the existing selection without a tap
        // or WidgetTester.enterText (which would focus the editor for us).
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pump();
        expect(controller.text, source.replaceRange(1, 4, ''));
        expect(controller.selection, const TextSelection.collapsed(offset: 1));
        await tester.pumpWidget(const SizedBox.shrink());
      }, variant: androidPlatform);
    }
  }

  testWidgets('desktop send completion respects a change of focus', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'draft');
    final focus = FocusNode();
    final otherFocus = FocusNode();
    final send = Completer<ChatInputSubmissionResult>();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    addTearDown(otherFocus.dispose);
    await pumpBar(
      tester,
      controller,
      focus,
      otherFocusNode: otherFocus,
      onSend: (_) => send.future,
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    otherFocus.requestFocus();
    await tester.pump();
    send.complete(ChatInputSubmissionResult.sent);
    await tester.pumpAndSettle();

    expect(otherFocus.hasPrimaryFocus, isTrue);
    tester.testTextInput.enterText('search');
    await tester.pump();
    expect(find.text('search'), findsOneWidget);
    expect(controller.text, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: androidPlatform);

  testWidgets('desktop resume keeps focus on the other field', (tester) async {
    final controller = TextEditingController(text: 'draft');
    final focusNode = FocusNode();
    final otherFocusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    addTearDown(otherFocusNode.dispose);
    await pumpBar(
      tester,
      controller,
      focusNode,
      otherFocusNode: otherFocusNode,
    );
    otherFocusNode.requestFocus();
    await tester.pumpAndSettle();

    await switchAwayAndBack(tester, minimized: false);

    expect(otherFocusNode.hasPrimaryFocus, isTrue);
    expect(focusNode.hasFocus, isFalse);
    tester.testTextInput.enterText('search');
    await tester.pump();
    expect(find.text('search'), findsOneWidget);
    expect(controller.text, 'draft');
    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: androidPlatform);
}
