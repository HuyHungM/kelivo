import 'package:Kelivo/features/home/widgets/message_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(1280, 800)]) {
    testWidgets('Android uses its timeline input surface contract at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final listController = ListController();
      addTearDown(listController.dispose);
      final processing = ValueNotifier<String?>(null);
      addTearDown(processing.dispose);
      final inputFocus = FocusNode();
      addTearDown(inputFocus.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: MessageListView(
                    scrollController: scrollController,
                    listController: listController,
                    messages: const [],
                    byGroup: const {},
                    versionSelections: const {},
                    reasoning: const {},
                    reasoningSegments: const {},
                    contentSplits: const {},
                    toolParts: const {},
                    translations: const {},
                    selecting: false,
                    selectedItems: const {},
                    dividerPadding: EdgeInsets.zero,
                    processingFilesMessageId: processing,
                    footer: const SizedBox(height: 1200),
                  ),
                ),
                TextField(focusNode: inputFocus),
              ],
            ),
          ),
        ),
      );

      final list = find.byType(SuperListView);
      expect(find.byType(Scrollbar), findsNothing);
      await tester.showKeyboard(find.byType(TextField));
      expect(inputFocus.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.drag(list, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(scrollController.offset, greaterThan(0));
      expect(inputFocus.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
