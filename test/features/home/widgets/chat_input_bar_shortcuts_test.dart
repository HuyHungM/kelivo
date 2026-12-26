import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:re_editor/re_editor.dart';

import 'package:Kelivo/core/models/assistant.dart';
import 'package:Kelivo/core/models/chat_input_data.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/text_input/message_editing_controller.dart';
import 'package:Kelivo/shared/widgets/long_message_editor.dart';

import '../../../support/business_test_harness.dart';

void main() {
  Future<SettingsProvider> pumpBar(
    WidgetTester tester,
    TextEditingController controller,
    List<ChatInputData> submissions, {
    bool enterToSend = false,
    bool hasQueuedInput = false,
    ChatInputBarController? mediaController,
    AssistantProvider? assistants,
  }) async {
    final preferences = createBusinessTestPreferences();
    await preferences.load();
    await preferences.setString('desktop_send_shortcut_v1', 'ctrlEnter');
    final settings = SettingsProvider(preferences);
    await settings.loaded;
    await settings.setEnterToSendOnMobile(enterToSend);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(
            value:
                assistants ??
                AssistantProvider(preferences: createBusinessTestPreferences()),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ChatInputBar(
                controller: controller,
                focusNode: focus,
                hasQueuedInput: hasQueuedInput,
                showToolsButton: assistants != null,
                mediaController: mediaController,
                onSend: (input) async {
                  submissions.add(input);
                  // Retain the draft to detect accidental newlines or a
                  // second submission from the same key press.
                  return ChatInputSubmissionResult.rejected;
                },
              ),
            ),
          ),
        ),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    return settings;
  }

  Future<void> pressEnter(
    WidgetTester tester, {
    LogicalKeyboardKey key = LogicalKeyboardKey.enter,
    LogicalKeyboardKey? modifier,
  }) async {
    if (modifier != null) {
      await tester.sendKeyDownEvent(modifier);
    }
    await tester.sendKeyEvent(key);
    if (modifier != null) {
      await tester.sendKeyUpEvent(modifier);
    }
    await tester.pumpAndSettle();
  }

  for (final restoring in [false, true]) {
    for (final action in ['Enter', 'picker tap', 'keyboard image']) {
      testWidgets(
        'locked mention draft rejects $action (restoring: $restoring)',
        (tester) async {
          final storage = await createBusinessTestHarness(
            initial: {
              'assistants_v1': Assistant.encodeList(const [
                Assistant(
                  id: 'parent',
                  name: 'Parent',
                  delegationEnabled: true,
                  generalSubagentEnabled: true,
                ),
              ]),
              'current_assistant_id_v1': 'parent',
            },
          );
          final assistants = AssistantProvider(
            preferences: storage.preferences,
          );
          await assistants.loaded;
          addTearDown(assistants.dispose);
          const value = TextEditingValue(
            text: 'ask @',
            selection: TextSelection.collapsed(offset: 5),
          );
          final text = TextEditingController.fromValue(value);
          addTearDown(text.dispose);
          final media = ChatInputBarController();
          final sent = <ChatInputData>[];
          Future<void> lock(bool locked) async {
            media.restoringDraft = locked && restoring;
            await pumpBar(
              tester,
              text,
              sent,
              enterToSend: true,
              assistants: assistants,
              hasQueuedInput: locked && !restoring,
              mediaController: media,
            );
            expect(
              tester.widget<EditableText>(find.byType(EditableText)).readOnly,
              locked,
            );
          }

          await lock(false);
          final picker = find.text('General subagent');
          expect(picker.hitTestable(), findsOneWidget);
          final bar = tester.state(find.byType(ChatInputBar));
          await lock(true);
          expect(tester.state(find.byType(ChatInputBar)), same(bar));
          final before = media.snapshotDraft(text.text);
          final identity = media.draftMediaIdentity;
          switch (action) {
            case 'Enter':
              await pressEnter(tester);
            case 'picker tap':
              await tester.tap(picker.hitTestable());
            case 'keyboard image':
              tester
                  .state<EditableTextState>(find.byType(EditableText))
                  .insertContent(
                    KeyboardInsertedContent(
                      mimeType: 'image/png',
                      uri: 'content://keyboard/text.png',
                      data: Uint8List.fromList([1, 2, 3]),
                    ),
                  );
              expect(media.hasUnreadyImages, isFalse);
          }
          await tester.pumpAndSettle();
          expect(text.value, value);
          expect(media.snapshotDraft(text.text).sameValue(before), isTrue);
          expect(media.draftMediaIdentity, identity);
          expect(sent, isEmpty);
          await lock(false);
          await tester.tap(picker.hitTestable());
          await tester.pumpAndSettle();
          expect(text.text, 'ask @general ');
          expect(sent, isEmpty);
          await tester.pumpWidget(const SizedBox.shrink());
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );
    }
  }

  for (final longDraft in [false, true]) {
    final draftLabel = longDraft ? 'long' : 'short';
    final source = longDraft ? 'draft text\n' * 500 : 'draft text';

    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      testWidgets(
        'Android ${modifier.keyLabel}+Enter inserts a newline across rotation ($draftLabel draft)',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(1200, 800);
          addTearDown(tester.view.reset);
          final controller = TextEditingController(text: source);
          addTearDown(controller.dispose);
          final submissions = <ChatInputData>[];
          await pumpBar(tester, controller, submissions, enterToSend: true);
          expect(
            find.byType(CodeEditor),
            longDraft ? findsOneWidget : findsNothing,
          );
          for (final width in [1200.0, 600.0, 899.0, 900.0, 1200.0]) {
            tester.view.physicalSize = Size(width, 800);
            await tester.pumpAndSettle();
            for (final key in [
              LogicalKeyboardKey.enter,
              LogicalKeyboardKey.numpadEnter,
            ]) {
              controller.value = TextEditingValue(
                text: source,
                selection: TextSelection.collapsed(offset: source.length),
              );
              final focus = tester
                  .widget<LongMessageEditor>(find.byType(LongMessageEditor))
                  .focusNode!;
              focus.requestFocus();
              await tester.pump();
              submissions.clear();
              await pressEnter(tester, key: key);
              expect(submissions, hasLength(1), reason: 'width=$width');
              expect(submissions.single.text, source.trim());
              expect(controller.text, source);

              // The alternate Enter chord must still insert exactly one
              // newline at the caret, without sending the message.
              controller.selection = const TextSelection.collapsed(offset: 5);
              focus.requestFocus();
              await tester.pump();
              submissions.clear();
              await pressEnter(tester, key: key, modifier: modifier);
              expect(submissions, isEmpty);
              expect(controller.text, source.replaceRange(5, 5, '\n'));

              controller.value = TextEditingValue(
                text: source,
                selection: const TextSelection(baseOffset: 0, extentOffset: 5),
              );
              await tester.pump();
              await pressEnter(
                tester,
                key: key,
                modifier: LogicalKeyboardKey.shiftLeft,
              );
              expect(submissions, isEmpty);
              expect(controller.text, source.replaceRange(0, 5, '\n'));
            }
          }
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );
    }

    for (final restoring in [false, true]) {
      for (final enabled in [false, true]) {
        testWidgets(
          'Android Enter to send $enabled keeps ${restoring ? 'restoring' : 'queued'} '
          'draft read-only ($draftLabel draft)',
          (tester) async {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = const Size(600, 800);
            addTearDown(tester.view.reset);
            final value = TextEditingValue(
              text: source,
              selection: const TextSelection(baseOffset: 0, extentOffset: 5),
            );
            final controller = TextEditingController.fromValue(value);
            addTearDown(controller.dispose);
            final submissions = <ChatInputData>[];
            await pumpBar(
              tester,
              controller,
              submissions,
              enterToSend: enabled,
              hasQueuedInput: !restoring,
              mediaController: ChatInputBarController()
                ..restoringDraft = restoring,
            );
            expect(
              tester
                  .widget<LongMessageEditor>(find.byType(LongMessageEditor))
                  .readOnly,
              isTrue,
            );
            for (final width in [600.0, 1200.0]) {
              tester.view.physicalSize = Size(width, 800);
              await tester.pumpAndSettle();
              for (final key in [
                LogicalKeyboardKey.enter,
                LogicalKeyboardKey.numpadEnter,
              ]) {
                for (final modifier in [
                  null,
                  LogicalKeyboardKey.shiftLeft,
                  LogicalKeyboardKey.controlLeft,
                  LogicalKeyboardKey.metaLeft,
                ]) {
                  await pressEnter(tester, key: key, modifier: modifier);
                  expect(controller.text, value.text);
                  expect(controller.selection, value.selection);
                  expect(submissions, isEmpty);
                }
              }
            }
            await tester.pumpWidget(const SizedBox.shrink());
          },
          variant: TargetPlatformVariant.only(TargetPlatform.android),
        );
      }
    }

    testWidgets(
      'Android leaves composing Enter to the IME ($draftLabel draft)',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(600, 800);
        addTearDown(tester.view.reset);
        final controller = TextEditingController(text: source);
        addTearDown(controller.dispose);
        final submissions = <ChatInputData>[];
        await pumpBar(tester, controller, submissions, enterToSend: true);
        final composing = TextEditingValue(
          text: 'ni$source',
          selection: const TextSelection.collapsed(offset: 2),
          composing: const TextRange(start: 0, end: 2),
        );
        // The line editor exposes only a local text window to the IME. Set
        // the document value so both renderers start with the same composing
        // range, regardless of the current native window.
        controller.value = composing;
        await tester.pump();
        for (final key in [
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.numpadEnter,
        ]) {
          await pressEnter(tester, key: key);
          expect(submissions, isEmpty);
          expect(controller.text, composing.text);
          expect(controller.selection, composing.selection);
          expect(controller.value.composing, composing.composing);
        }

        // Once the IME commits the candidate, Enter can send again.
        controller.value = TextEditingValue(
          text: '你$source',
          selection: const TextSelection.collapsed(offset: 1),
        );
        await tester.pump();
        await pressEnter(tester);
        expect(submissions, hasLength(1));
        expect(submissions.single.text, '你$source'.trim());
        await tester.pumpWidget(const SizedBox.shrink());
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }

  for (final longDraft in [false, true]) {
    testWidgets(
      'mobile Enter follows its setting across the tablet breakpoint '
      '(${longDraft ? 'long' : 'short'} draft)',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(400, 800);
        addTearDown(tester.view.reset);
        final source = longDraft ? 'draft line\n' * 300 : 'draft line';
        final controller = TextEditingController(text: source);
        addTearDown(controller.dispose);
        final submissions = <ChatInputData>[];
        final settings = await pumpBar(tester, controller, submissions);
        expect(
          find.byType(CodeEditor),
          longDraft ? findsOneWidget : findsNothing,
        );

        for (final enabled in [false, true]) {
          // The saved desktop Ctrl+Enter preference must not affect Android.
          await settings.setEnterToSendOnMobile(enabled);
          for (final width in [400.0, 899.0, 900.0, 1200.0, 899.0]) {
            tester.view.physicalSize = Size(width, 800);
            controller.value = TextEditingValue(
              text: source,
              selection: const TextSelection.collapsed(offset: 5),
            );
            final editor = tester.widget<LongMessageEditor>(
              find.byType(LongMessageEditor),
            );
            editor.focusNode!.requestFocus();
            await tester.pumpAndSettle();
            final action = longDraft
                ? tester
                      .widget<CodeEditor>(find.byType(CodeEditor))
                      .textInputAction
                : tester
                      .widget<TextField>(find.byType(TextField))
                      .textInputAction;
            expect(
              action,
              enabled ? TextInputAction.send : TextInputAction.newline,
            );
            submissions.clear();
            final handled = await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            if (!enabled && !longDraft) {
              // The ordinary field lets the IME deliver the editing value.
              expect(handled, isFalse, reason: 'width=$width');
              tester.testTextInput.updateEditingValue(
                controller.value.replaced(controller.selection, '\n'),
              );
            }
            await tester.pumpAndSettle();
            expect(
              submissions.map((e) => e.text),
              enabled ? [source.trim()] : isEmpty,
            );
            expect(
              controller.text,
              enabled ? source : source.replaceRange(5, 5, '\n'),
            );
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  }

  testWidgets(
    'mobile chat keeps sentence capitalization when switching editors',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpBar(tester, controller, []);

      void expectSentenceKeyboard() {
        expect(tester.testTextInput.hasAnyClients, isTrue);
        expect(
          tester.testTextInput.setClientArgs?['textCapitalization'],
          TextCapitalization.sentences.toString(),
        );
      }

      expectSentenceKeyboard();
      tester.testTextInput.enterText('lowercase. still lowercase');
      await tester.pumpAndSettle();
      expect(controller.text, 'lowercase. still lowercase');

      final draft = 'draft line\n' * 300;
      controller.value = TextEditingValue(
        text: draft,
        selection: TextSelection.collapsed(offset: draft.length),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CodeEditor), findsOneWidget);
      expectSentenceKeyboard();

      controller.clear();
      await tester.pumpAndSettle();
      // Check the keyboard requested by the new field on the next tap.
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expectSentenceKeyboard();
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'Android native long editor keeps capitalization when updating the IME action',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(899, 800);
      addTearDown(tester.view.reset);
      final document = MessageEditingController(
        text: 'draft line\n' * 300,
        nativeInputEnabled: true,
      );
      Map<Object?, Object?>? nativeConfig;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        document.inputChannel,
        (call) async {
          if (call.method == 'open' || call.method == 'configure') {
            nativeConfig = call.arguments['configuration'] as Map;
          }
          if (call.method == 'close' || call.method == 'flush') {
            return {'revision': 0};
          }
          return null;
        },
      );
      final settings = await pumpBar(tester, document, []);
      expect(
        nativeConfig?['textCapitalization'],
        TextCapitalization.sentences.toString(),
      );
      for (final width in [899.0, 900.0, 1200.0, 899.0]) {
        tester.view.physicalSize = Size(width, 800);
        await tester.pumpAndSettle();
        for (final enabled in [true, false]) {
          await settings.setEnterToSendOnMobile(enabled);
          await tester.pumpAndSettle();
          expect(document.hasNativeInput, isTrue);
          expect(
            nativeConfig?['inputAction'],
            (enabled ? TextInputAction.send : TextInputAction.newline)
                .toString(),
          );
          expect(
            nativeConfig?['textCapitalization'],
            TextCapitalization.sentences.toString(),
          );
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await document.disposeAfterInput();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        document.inputChannel,
        null,
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}
