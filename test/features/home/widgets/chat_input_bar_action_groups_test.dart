import 'package:Kelivo/core/models/chat_input_data.dart';
import 'package:Kelivo/core/models/conversation.dart';
import 'package:Kelivo/core/models/tool_permission_mode.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/features/chat/widgets/tools_sheet_row.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/custom_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/business_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpBar(
    WidgetTester tester,
    Map<String, int> calls, {
    bool conditionalActions = true,
    bool fullAccess = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    void call(String name) =>
        calls.update(name, (n) => n + 1, ifAbsent: () => 1);
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    final chat = fullAccess ? _FullAccessChatService() : null;
    addTearDown(() => chat?.dispose());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          if (chat != null)
            ChangeNotifierProvider<ChatService>.value(value: chat),
          ChangeNotifierProvider(
            create: (_) => SettingsProvider(createBusinessTestPreferences()),
          ),
          ChangeNotifierProvider(
            create: (_) =>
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
                conversationId: fullAccess ? 'full-access-chat' : null,
                onSend: (_) async => ChatInputSubmissionResult.rejected,
                onSelectModel: () => call('model'),
                onOpenSearch: () => call('search'),
                onConfigureReasoning: () => call('reasoning'),
                supportsReasoning: conditionalActions,
                reasoningActive: true,
                showWorkspaceButton: conditionalActions,
                workspaceActive: true,
                onOpenWorkspace: () => call('workspace'),
                onOpenSkills: () => call('skills'),
                skillsActive: true,
                showToolsButton: conditionalActions,
                toolsActive: true,
                onOpenTools: () => call('tools'),
                onLongPressTools: () => call('tools-long'),
                showQuickPhraseButton: true,
                onQuickPhrase: () => call('quick'),
                onLongPressQuickPhrase: () => call('quick-long'),
                onPickCamera: conditionalActions ? () => call('camera') : null,
                onPickPhotos: conditionalActions ? () => call('photos') : null,
                onUploadFiles: conditionalActions ? () => call('upload') : null,
                onOpenBrowser: () => call('browser'),
                onToggleLearningMode: () => call('learning'),
                learningModeActive: true,
                onLongPressLearning: () => call('learning-long'),
                onOpenWorldBook: () => call('world-book'),
                worldBookActive: true,
                onClearContext: () => call('clear-context'),
                showMiniMapButton: true,
                onOpenMiniMap: () => call('minimap'),
                showOcrButton: conditionalActions,
                ocrActive: true,
                onToggleOcr: () => call('ocr'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester, String tooltip) async {
    await tester.tap(find.byTooltip(tooltip));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(CustomBottomSheet.dragHandleKey),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapRow(
    WidgetTester tester,
    String label, {
    bool longPress = false,
  }) async {
    final row = find.byWidgetPredicate(
      (widget) => widget is ToolsSheetRow && widget.label == label,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    if (longPress) {
      await tester.longPress(row);
    } else {
      await tester.tap(row);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('mobile groups attachments and secondary actions without loss', (
    tester,
  ) async {
    final calls = <String, int>{};
    await pumpBar(tester, calls);

    expect(find.byTooltip('Select Model'), findsOneWidget);
    expect(find.byTooltip('Online Search'), findsOneWidget);
    expect(find.byTooltip('Attach'), findsOneWidget);
    expect(find.byTooltip('More'), findsOneWidget);
    expect(find.byTooltip('Camera'), findsNothing);
    expect(find.byTooltip('Open browser'), findsNothing);

    for (final (label, name) in [
      ('Camera', 'camera'),
      ('Photos', 'photos'),
      ('Upload', 'upload'),
    ]) {
      await openSheet(tester, 'Attach');
      await tapRow(tester, label);
      expect(calls[name], 1, reason: label);
    }

    for (final (label, name) in [
      ('Reasoning Strength', 'reasoning'),
      ('Workspace', 'workspace'),
      ('Skills', 'skills'),
      ('Tools', 'tools'),
      ('Quick Phrase', 'quick'),
      ('Open browser', 'browser'),
      ('Instruction Injection', 'learning'),
      ('World Book', 'world-book'),
      ('Minimap', 'minimap'),
      ('Image OCR', 'ocr'),
    ]) {
      await openSheet(tester, 'More');
      await tapRow(tester, label);
      expect(calls[name], 1, reason: label);
    }

    await openSheet(tester, 'More');
    await tapRow(tester, 'Quick Phrase', longPress: true);
    expect(calls['quick-long'], 1);
    expect(calls['quick'], 1);

    await openSheet(tester, 'More');
    await tapRow(tester, 'Context Management');
    await tester.tap(find.text('Clear Context'));
    await tester.pumpAndSettle();
    expect(calls['clear-context'], 1);

    await openSheet(tester, 'More');
    final reasoning = find.byWidgetPredicate(
      (widget) =>
          widget is ToolsSheetRow && widget.label == 'Reasoning Strength',
    );
    expect(tester.widget<ToolsSheetRow>(reasoning).selected, isTrue);
    expect(tester.getSemantics(reasoning), isSemantics(isSelected: true));
    final skills = find.byWidgetPredicate(
      (widget) => widget is ToolsSheetRow && widget.label == 'Skills',
    );
    await tester.ensureVisible(skills);
    await tester.pumpAndSettle();
    expect(tester.widget<ToolsSheetRow>(skills).selected, isTrue);
    final rows = tester.widgetList<ToolsSheetRow>(find.byType(ToolsSheetRow));
    for (final row in rows) {
      expect(
        tester.getSize(find.byWidget(row)).height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('mobile group entry points keep 48 dp touch targets', (
    tester,
  ) async {
    await pumpBar(tester, <String, int>{});

    for (final tooltip in ['Select Model', 'Online Search', 'Attach', 'More']) {
      final size = tester.getSize(find.byTooltip(tooltip));
      expect(size.width, greaterThanOrEqualTo(48), reason: tooltip);
      expect(size.height, greaterThanOrEqualTo(48), reason: tooltip);
    }
  });

  testWidgets('grouped actions support keyboard focus and activation', (
    tester,
  ) async {
    final calls = <String, int>{};
    await pumpBar(tester, calls);
    await openSheet(tester, 'More');

    final row = find.byWidgetPredicate(
      (widget) => widget is ToolsSheetRow && widget.label == 'Skills',
    );
    final focusable = find.descendant(
      of: row,
      matching: find.byType(FocusableActionDetector),
    );
    expect(focusable, findsOneWidget);
    String? focusedLabel() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<ToolsSheetRow>()
        ?.label;
    for (var i = 0; i < 12 && focusedLabel() != 'Skills'; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(focusedLabel(), 'Skills');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(calls['skills'], 1);
  });

  testWidgets('mobile More preserves the full-access tool warning', (
    tester,
  ) async {
    await pumpBar(tester, <String, int>{}, fullAccess: true);

    expect(find.byKey(const ValueKey('tool-permission-dot')), findsOneWidget);
  });

  testWidgets('unsupported capabilities stay absent from mobile groups', (
    tester,
  ) async {
    final calls = <String, int>{};
    await pumpBar(tester, calls, conditionalActions: false);

    expect(find.byTooltip('Select Model'), findsOneWidget);
    expect(find.byTooltip('Online Search'), findsOneWidget);
    expect(find.byTooltip('Attach'), findsNothing);
    expect(find.byTooltip('More'), findsOneWidget);
    expect(find.byTooltip('Camera'), findsNothing);

    await openSheet(tester, 'More');
    for (final label in [
      'Reasoning Strength',
      'Workspace',
      'Tools',
      'Image OCR',
    ]) {
      expect(
        find.byWidgetPredicate(
          (widget) => widget is ToolsSheetRow && widget.label == label,
        ),
        findsNothing,
      );
    }
    expect(calls, isEmpty);
  });
}

class _FullAccessChatService extends ChatService {
  static final _conversation = Conversation(
    id: 'full-access-chat',
    title: 'Full access',
    extras: ToolPermissionMode.fullAccess.applyTo(const {}),
  );

  @override
  Conversation? getConversation(String id) =>
      id == _conversation.id ? _conversation : null;
}
