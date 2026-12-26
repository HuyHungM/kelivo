import 'dart:io';

import 'package:Kelivo/core/models/assistant.dart';
import 'package:Kelivo/core/models/conversation.dart';
import 'package:Kelivo/core/providers/asr_provider.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/instruction_injection_provider.dart';
import 'package:Kelivo/core/providers/mcp_provider.dart';
import 'package:Kelivo/core/providers/quick_phrase_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/providers/world_book_provider.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/core/services/skills/skills_service.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/features/home/widgets/chat_input_section.dart';
import 'package:Kelivo/features/workspace/widgets/skills/conversation_skills_sheet.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/business_test_harness.dart';
import '../../workspace/skills/skills_test_fakes.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('desktop_skills_input_');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  Future<FakeChatService> pumpComposer(
    WidgetTester tester, {
    double width = 800,
    bool empty = false,
    VoidCallback? onOpenSkills,
  }) async {
    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences = createBusinessTestPreferences();
    await preferences.setString(
      'assistants_v1',
      Assistant.encodeList([Assistant(id: 'a1', name: 'Assistant')]),
    );
    await preferences.setString('current_assistant_id_v1', 'a1');
    final assistants = AssistantProvider(preferences: preferences);
    await tester.runAsync(() => assistants.loaded);
    final skills = FakeSkillsService(
      skillsDirectory: tempDir,
      skills: empty
          ? []
          : [
              createTempSkill(
                id: 'alpha',
                name: 'Alpha',
                description: 'First',
                parent: tempDir,
              ),
            ],
    );
    final chat = FakeChatService(
      conversation: Conversation(id: 'c1', title: 'Chat'),
    );
    final controller = TextEditingController();
    final focus = FocusNode();
    final inputBarKey = GlobalKey();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(preferences)),
          ChangeNotifierProvider.value(value: assistants),
          ChangeNotifierProvider(create: (_) => AsrProvider()),
          ChangeNotifierProvider(
            create: (_) => McpProvider(preferences: preferences),
          ),
          ChangeNotifierProvider(
            create: (_) => QuickPhraseProvider(preferences: preferences),
          ),
          ChangeNotifierProvider(
            create: (_) => WorldBookProvider(preferences: preferences),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                InstructionInjectionProvider(preferences: preferences),
          ),
          ChangeNotifierProvider<SkillsService>.value(value: skills),
          ChangeNotifierProvider<ChatService>.value(value: chat),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: Builder(
                  builder: (context) => ChatInputSection(
                    inputBarKey: inputBarKey,
                    inputFocus: focus,
                    inputController: controller,
                    mediaController: ChatInputBarController(),
                    isLoading: false,
                    isToolModel: (_, _) => true,
                    isReasoningModel: (_, _) => false,
                    isReasoningEnabled: (_) => false,
                    conversationId: 'c1',
                    onOpenWorkspace: () {},
                    onOpenSkills:
                        onOpenSkills ??
                        () => showConversationSkillsSheet(
                          context,
                          conversationId: 'c1',
                          assistant: assistants.currentAssistant,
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
    return chat;
  }

  testWidgets(
    'mobile composer keeps the existing skills entry in the more panel',
    (tester) async {
      var opens = 0;
      await pumpComposer(tester, width: 390, onOpenSkills: () => opens++);
      expect(find.byTooltip('Skills'), findsNothing);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(ChatInputBar)),
      )!;
      await tester.tap(find.byTooltip(l10n.chatInputBarActionsMoreTooltip));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.workspaceEntrySessionSkills));
      await tester.pumpAndSettle();
      expect(opens, 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  for (final overflow in [false, true]) {
    testWidgets(
      'tablet skills action opens from the ${overflow ? 'overflow menu' : 'toolbar'}',
      (tester) async {
        const haptics = MethodChannel('haptic_feedback');
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(haptics, (_) async => null);
        addTearDown(() => messenger.setMockMethodCallHandler(haptics, null));
        var opens = 0;
        await pumpComposer(
          tester,
          width: overflow ? 160 : 800,
          onOpenSkills: () => opens++,
        );
        final bar = find.byType(ChatInputBar);
        final l10n = AppLocalizations.of(tester.element(bar))!;
        expect(tester.widget<ChatInputBar>(bar).skillsActive, isTrue);
        final skills = find.byTooltip(l10n.workspaceEntrySessionSkills);
        expect(skills, findsNothing);
        await tester.tap(find.byTooltip(l10n.chatInputBarActionsMoreTooltip));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.workspaceEntrySessionSkills));
        await tester.pumpAndSettle();
        expect(opens, 1);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
