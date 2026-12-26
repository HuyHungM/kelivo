import 'package:Kelivo/features/home/pages/home_page.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/features/home/widgets/chat_selection_app_bar.dart';
import 'package:Kelivo/features/home/widgets/message_list_view.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/interactive_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/home_page_test_app.dart';

void main() {
  for (final size in [
    const Size(360, 640),
    const Size(390, 844),
    const Size(800, 1100),
    const Size(1280, 800),
  ]) {
    testWidgets(
      'selection survives cancelled exports and deletion at $size, then exits on back',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final saveExtensions = <String>[];
        const fileSaveChannel = MethodChannel('app.file_save');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          fileSaveChannel,
          (call) async {
            expect(call.method, 'saveFileFromPath');
            final fileName = call.arguments['fileName'] as String;
            saveExtensions.add(fileName.split('.').last);
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            fileSaveChannel,
            null,
          ),
        );
        final platformCalls = <MethodCall>[];
        final windowCalls = <String>[];
        const windowChannel = MethodChannel('window_manager');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          windowChannel,
          (call) async {
            windowCalls.add(call.method);
            if (call.method == 'isMaximized') return false;
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            windowChannel,
            null,
          ),
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => platformCalls.add(call),
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        await pumpHomePage(
          tester,
          home: const HomePage(),
          seed: (chat, assistantId) async {
            final conversation = await chat.createConversation(
              title: 'Selection test',
              assistantId: assistantId,
            );
            await chat.addMessage(
              conversationId: conversation.id,
              role: 'user',
              content: 'Select this message',
            );
          },
        );
        final list = tester.widget<MessageListView>(
          find.byType(MessageListView),
        );
        expect(list.messages, hasLength(1));
        list.onSelectMessages!(0, list.messages);
        await tester.pumpAndSettle();
        expect(find.byType(ChatSelectionAppBar), findsOneWidget);

        Set<String> selectedIds() => Set.of(
          tester
              .widget<MessageListView>(find.byType(MessageListView))
              .selectedItems,
        );
        final selected = selectedIds();
        expect(selected, {list.messages.single.id});
        expect(find.text('Share'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        Future<void> openExport() async {
          await tester.tap(find.text('Share'));
          await pumpHomeUntil(
            tester,
            () => find.text('Export Format').evaluate().isNotEmpty,
          );
        }

        await openExport();
        expect(find.byType(BottomSheet), findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(selectedIds(), selected);
        expect(find.byType(ChatSelectionAppBar), findsOneWidget);

        for (final format in ['Markdown', 'Plain Text']) {
          await openExport();
          final priorSaves = saveExtensions.length;
          await tester.tap(find.text(format));
          await pumpHomeUntil(tester, () => saveExtensions.length > priorSaves);
          expect(selectedIds(), selected);
          expect(find.byType(ChatSelectionAppBar), findsOneWidget);
        }
        expect(saveExtensions, ['md', 'txt']);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
        await tester.pumpAndSettle();
        expect(selectedIds(), selected);
        expect(find.byType(ChatSelectionAppBar), findsOneWidget);
        expect(tester.takeException(), isNull);

        final pageState = tester.state(find.byType(HomePage));
        final drawer = tester
            .widget<InteractiveDrawer>(find.byType(InteractiveDrawer))
            .controller!;
        await drawer.open();
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(HomePage)),
        )!;
        await tester.tap(find.text(l10n.conversationSearchHint));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final keyboard = tester.testTextInput;
        expect(keyboard.isVisible, isTrue);
        final afterOpen = keyboard.log.length;
        await tester.pumpAndSettle();
        final field = tester.widget<EditableText>(find.byType(EditableText));
        expect(field.focusNode.hasPrimaryFocus, isTrue);
        expect(keyboard.isVisible, isTrue);
        expect(
          keyboard.log.skip(afterOpen).map((call) => call.method),
          isNot(contains('TextInput.hide')),
        );
        await tester.tap(find.text(l10n.conversationSearchCancel));
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(drawer.isClosed, isTrue);
        expect(find.byType(ChatSelectionAppBar), findsOneWidget);
        await drawer.open();
        await tester.pumpAndSettle();
        tester.view.physicalSize = const Size(1600, 1000);
        await tester.pumpAndSettle();
        expect(drawer.isOpen, isTrue);
        expect(tester.state(find.byType(HomePage)), same(pageState));
        expect(find.byType(InteractiveDrawer), findsOneWidget);
        expect(windowCalls, isEmpty);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(drawer.isClosed, isTrue);
        expect(selectedIds(), selected);
        expect(find.byType(ChatSelectionAppBar), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ChatSelectionAppBar), findsNothing);
        expect(find.byType(ChatInputBar), findsOneWidget);
        expect(
          tester
              .widget<MessageListView>(find.byType(MessageListView))
              .selecting,
          isFalse,
        );
        expect(
          platformCalls.where((c) => c.method == 'SystemNavigator.pop'),
          isEmpty,
        );
        await tester.binding.handlePopRoute();
        expect(
          platformCalls.where((c) => c.method == 'SystemNavigator.pop'),
          hasLength(1),
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
