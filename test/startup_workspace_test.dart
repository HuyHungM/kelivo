import 'dart:async';
import 'dart:io';

import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/core/database/chat_database_gateway.dart';
import 'package:Kelivo/core/database/composer_draft_store.dart';
import 'package:Kelivo/core/models/composer_draft.dart';
import 'package:Kelivo/core/models/quote_ref.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/providers/workspace_provider.dart';
import 'package:Kelivo/core/services/browser/browser_workspace_resources.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/core/services/media/media_file_store.dart';
import 'package:Kelivo/core/services/media/media_generation_runner.dart';
import 'package:Kelivo/core/services/mobile_background.dart';
import 'package:Kelivo/core/services/sandbox/environment_dependencies.dart';
import 'package:Kelivo/core/services/skills/skills_service.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'package:Kelivo/features/chat/controllers/quote_editing_controller.dart';
import 'package:Kelivo/features/home/pages/home_page.dart';
import 'package:Kelivo/features/home/pages/home_mobile_layout.dart';
import 'package:Kelivo/features/chat/widgets/bottom_tools_sheet.dart';
import 'package:Kelivo/features/chat/widgets/context_management_sheet.dart';
import 'package:Kelivo/features/chat/widgets/tools_sheet_row.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/features/home/widgets/message_list_view.dart';
import 'package:Kelivo/features/safe_launch/safe_launch.dart';
import 'package:Kelivo/features/safe_launch/safe_launch_page.dart';
import 'package:Kelivo/features/workspace/workspace_navigation.dart';
import 'package:Kelivo/features/workspace/widgets/skills/conversation_skills_sheet.dart';
import 'package:Kelivo/main.dart' show MyApp;
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/sandbox/sandbox_channel_harness.dart';
import 'support/home_page_test_app.dart';

class _AppPaths extends PathProviderPlatform {
  _AppPaths(this.root);
  final String root;
  Completer<void>? pauseDocuments;

  @override
  Future<String> getApplicationDocumentsPath() async {
    await pauseDocuments?.future;
    return root;
  }

  @override
  Future<String> getApplicationSupportPath() async => root;
  @override
  Future<String> getApplicationCachePath() async => '$root/cache';
  @override
  Future<String> getTemporaryPath() async => '$root/tmp';
}

void main() {
  for (final (suspended, replace, heldPaste) in const [
    (false, false, false),
    (true, false, false),
    (false, true, false),
    (true, true, false),
    (false, true, true),
  ]) {
    testWidgets(
      heldPaste
          ? 'Direct root replacement waits for accepted input on the shared draft'
          : '${replace ? 'Direct root replacement' : 'Android root owns Workspace hooks and stack'} (startup suspended: $suspended)',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = suspended
            ? const Size(390, 844)
            : const Size(1280, 800);
        addTearDown(tester.view.reset);
        final sandbox = SandboxChannelHarness()..install();
        addTearDown(sandbox.dispose);
        PackageInfo.setMockInitialValues(
          appName: 'Kelivo',
          packageName: 'kelivo',
          version: '1.3.10',
          buildNumber: '95',
          buildSignature: '',
        );
        final messenger = tester.binding.defaultBinaryMessenger;
        const shortcut = MethodChannel('app.safe_launch');
        messenger.setMockMethodCallHandler(
          shortcut,
          (call) async => call.method == 'takeInitial' ? false : null,
        );
        await finishHomeIo(tester, SafeLaunchShortcut.install());
        addTearDown(() {
          SafeLaunchShortcut.listen(null);
          SafeLaunchShortcut.takePending();
          messenger.setMockMethodCallHandler(shortcut, null);
          shortcut.setMethodCallHandler(null);
        });
        for (final name in [
          'flutter_tts',
          'xyz.luan/audioplayers.global',
          'xyz.luan/audioplayers.global/events',
          'xyz.luan/audioplayers',
          'app.mobile_background',
        ]) {
          messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
            if (name == 'flutter_tts' && call.method == 'getLanguages') {
              return <String>['en-US'];
            }
            if (call.method == 'create') {
              final id = (call.arguments as Map)['playerId'];
              messenger.setMockMethodCallHandler(
                MethodChannel('xyz.luan/audioplayers/events/$id'),
                (_) async => null,
              );
            }
            return null;
          });
        }
        final previous = PathProviderPlatform.instance;
        final root = Directory.systemTemp.createTempSync('kelivo-startup-');
        final paths = _AppPaths(root.path);
        PathProviderPlatform.instance = paths;
        addTearDown(() async {
          PathProviderPlatform.instance = previous;
          await root.delete(recursive: true);
        });
        late ChatDatabaseLease lease;
        late BusinessPreferences prefs;
        late ChatService chat;
        ChatService? replacementChat;
        late MediaGenerationRunner media;
        late String conversationId;
        await tester.runAsync(() async {
          // An existing installation can have both bundled skills removed.
          final skills = await Directory('${root.path}/skills').create();
          for (final id in ['skill-creator', 'visualize']) {
            await File(
              '${skills.path}/$bundledSkillStoragePrefix$id',
            ).writeAsString('1');
          }
          lease = await ChatDatabaseGateway().acquire(
            File('${root.path}/app.sqlite'),
          );
          addTearDown(lease.release);
          await lease.chatRepository.timelineReader.ensureReady();
          prefs = BusinessPreferences(lease.businessRepository);
          await prefs.load();
          await prefs.setBool('display_show_app_updates_v1', false);
          await prefs.setBool('display_new_chat_on_launch_v1', false);
          chat = ChatService(existingRepository: lease.chatRepository);
          conversationId = (await chat.createConversation(title: 'Fixture')).id;
          await chat.addMessage(
            conversationId: conversationId,
            role: 'user',
            content: 'Fixture',
          );
          media = MediaGenerationRunner(
            repository: lease.mediaRepository,
            files: const MediaFileStore(),
          );
          await media.initialized;
        });
        final gate = suspended ? Completer<void>() : null;
        paths.pauseDocuments = gate;
        addTearDown(() async {
          if (gate != null && !gate.isCompleted) gate.complete();
          await tester.pumpWidget(const SizedBox.shrink());
          if (replacementChat case final next?) {
            await finishHomeIo(tester, next.close());
          }
          await finishHomeIo(
            tester,
            lease.chatRepository.composerDrafts.flush(),
          );
          await finishHomeIo(tester, chat.close());
          media.dispose();
          await finishHomeIo(tester, prefs.close());
        });

        final resources = BrowserWorkspaceResources.instance;
        List<Object?> hooks([ChatService? owner]) => [
          resources.rootForSession,
          resources.sessionRootForSession,
          resources.bindingForSession,
          resources.authorizeData,
          WorkspaceNavigation.onOpenTerminal,
          WorkspaceNavigation.onOpenWorkspaceFiles,
          WorkspaceNavigation.onOpenEnvironmentPage,
          (owner ?? chat).newConversationExtras,
        ];
        expect(hooks(), everyElement(isNull));
        MyApp app(ChatService service) => MyApp(
          databaseLease: lease,
          chatService: service,
          mediaRunner: media,
          businessPreferences: prefs,
          appDataDirectory: root,
        );
        await tester.pumpWidget(app(chat));
        final context = tester.element(find.byType(HomePage));
        final home = tester.widget<HomeMobileScaffold>(
          find.byType(HomeMobileScaffold),
        );
        final runtime = context.read<WorkspaceRuntimeProvider>();
        final env = context.read<EnvironmentProvider>();
        final initialization = runtime.initialization!;
        // Keep bootstrap waiting, but allow subsequent Home file reads.
        paths.pauseDocuments = null;
        var initialized = false;
        initialization.then((_) => initialized = true);
        final skills = context.read<SkillsService>().loaded;
        final settings = context.read<SettingsProvider>();
        await finishHomeIo(tester, settings.loaded);
        await finishHomeIo(tester, context.read<WorkspaceProvider>().loaded);
        await finishHomeIo(tester, prefs.flushPendingWrites());
        if (!suspended) {
          await finishHomeIo(tester, initialization);
          await finishHomeIo(tester, skills);
        }
        await pumpHomeUntil(tester, () {
          final list = tester.widget<MessageListView>(
            find.byType(MessageListView),
          );
          return list.messages.isNotEmpty && !list.isLoadingWindow;
        });
        final dependencies = context.read<EnvironmentDependencies?>();
        expect(dependencies, suspended ? isNull : isNotNull);
        final safeHost = find.byType(SafeLaunchHost).evaluate().length;
        expect(hooks(), everyElement(isNotNull));
        final binding = resources.bindingForSession!;
        expect(binding(conversationId), isNotNull);
        await finishHomeIo(tester, settings.setThemeMode(ThemeMode.dark));
        await tester.pumpAndSettle();
        expect(resources.bindingForSession, same(binding));
        expect(initialized, !suspended);
        void nextTerminal(BuildContext context, {String? command}) {}
        var nextShortcutCalls = 0;
        if (replace) {
          final bar = find.byType(ChatInputBar);
          final field = find.descendant(
            of: bar,
            matching: find.byType(EditableText),
          );
          final oldNavigation = rootNavigatorKey.currentState!;
          await tester.enterText(field, 'First draft');
          await finishHomeIo(tester, chat.composerDrafts!.flush());
          final next = replacementChat = ChatService(
            existingRepository: lease.chatRepository,
          );
          late String id;
          await finishHomeIo(
            tester,
            (() async {
              id = (await next.createConversation(title: 'Second')).id;
              await next.addMessage(
                conversationId: id,
                role: 'user',
                content: 'Second chat',
              );
              final drafts = next.composerDrafts!;
              await drafts.load(id);
              drafts.setInput(
                id,
                const ComposerDraftInput(text: 'Second draft'),
              );
              await drafts.flush();
            })(),
          );
          expect(id, isNot(conversationId));
          final clipboard = Completer<Map<String, String>>();
          final oldDocument =
              tester.widget<ChatInputBar>(bar).controller!
                  as QuoteEditingController;
          late Future<void> pasting;
          if (heldPaste) {
            oldDocument.insertQuote(
              QuoteRef(
                id: 'quoted',
                messageId: 'fixture',
                start: 0,
                end: 1,
                text: 'F',
                model: null,
                createdAt: DateTime.utc(2026),
              ),
            );
            oldDocument.selection = TextSelection(
              baseOffset: 'First draft'.length,
              extentOffset: oldDocument.text.length,
            );
            expect(oldDocument.quotes, hasLength(1));
            final requested = Completer<void>();
            messenger.setMockMethodCallHandler(SystemChannels.platform, (
              call,
            ) async {
              if (call.method != 'Clipboard.getData') return null;
              requested.complete();
              return clipboard.future;
            });
            addTearDown(() {
              if (!clipboard.isCompleted) clipboard.complete({'text': 'PASTE'});
              messenger.setMockMethodCallHandler(SystemChannels.platform, null);
            });
            pasting = oldDocument.performCommand('paste');
            await finishHomeIo(tester, requested.future);
            expect(oldDocument.needsInputDrain, isTrue);
          }
          await tester.pumpWidget(app(next));
          final replacement = tester.element(find.byType(HomePage));
          final newHooks = hooks(next);
          final nextRuntime = replacement.read<WorkspaceRuntimeProvider>();
          await finishHomeIo(tester, nextRuntime.initialization!);
          await finishHomeIo(tester, replacement.read<SkillsService>().loaded);
          await finishHomeIo(
            tester,
            replacement.read<SettingsProvider>().loaded,
          );
          await finishHomeIo(
            tester,
            replacement.read<WorkspaceProvider>().loaded,
          );
          await pumpHomeUntil(
            tester,
            () => !tester
                .widget<MessageListView>(find.byType(MessageListView))
                .isLoadingWindow,
          );
          expect(initialized, !suspended);
          gate?.complete();
          await finishHomeIo(tester, initialization);
          await finishHomeIo(tester, skills);
          await tester.pumpAndSettle();
          expect(tester.widget<ChatInputBar>(bar).conversationId, id);
          expect(
            tester.widget<EditableText>(field).controller.text,
            'Second draft',
          );
          expect(
            tester
                .widget<MessageListView>(find.byType(MessageListView))
                .messages
                .single
                .content,
            'Second chat',
          );
          expect(context.mounted, isFalse);
          expect(oldNavigation.mounted, isFalse);
          expect(chat.newConversationExtras, isNull);
          expect(binding(conversationId), isNull);
          expect(hooks(next), newHooks);
          expect(newHooks, everyElement(isNotNull));
          expect(resources.bindingForSession!(id), isNotNull);
          expect(replacement.read<EnvironmentDependencies?>(), isNotNull);
          expect(
            next.composerDrafts!.peek(conversationId)!.active.text,
            heldPaste ? 'First draft$quotePlaceholder' : 'First draft',
          );
          final background = MobileBackgroundCoordinator.instance;
          expect(background.visibleConversation!(), id);
          final nav = rootNavigatorKey.currentState!;
          expect(nav, same(Navigator.of(replacement)));
          unawaited(
            nav.push(
              MaterialPageRoute<void>(
                builder: (_) => const Text('Current route'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Current route'), findsOneWidget);
          expect(background.visibleConversation!(), isNull);
          nav.pop();
          await tester.pumpAndSettle();
          expect(background.visibleConversation!(), id);
          await tester.enterText(field, 'Still editing');
          await tester.pump();
          expect(next.composerDrafts!.peek(id)!.active.text, 'Still editing');
          if (heldPaste) {
            expect(oldDocument.isDraining, isTrue);
            final controller = tester
                .widget<ChatInputBar>(bar)
                .mediaController!;
            tester
                .widget<HomeMobileScaffold>(find.byType(HomeMobileScaffold))
                .onSelectConversation(conversationId);
            await pumpHomeUntil(
              tester,
              () =>
                  tester.widget<ChatInputBar>(bar).conversationId ==
                      conversationId &&
                  tester
                          .widget<MessageListView>(find.byType(MessageListView))
                          .messages
                          .single
                          .content ==
                      'Fixture',
            );
            final drafts = next.composerDrafts!;
            // A fresh read must also wait; the first read-only frame alone is just navigation.
            var ready = false;
            final binding = drafts.load(conversationId).then<void>((_) {
              ready = true;
            });
            await finishHomeIo(tester, drafts.flush());
            await tester.pumpAndSettle();
            expect(ready, isFalse);
            expect(controller.restoringDraft, isTrue);
            expect(tester.widget<EditableText>(field).readOnly, isTrue);
            clipboard.complete({'text': 'PASTE'});
            await finishHomeIo(tester, pasting);
            await finishHomeIo(tester, oldDocument.disposeAfterInput());
            await finishHomeIo(tester, binding);
            expect(drafts.peek(conversationId)!.active.quotes, isEmpty);
            await pumpHomeUntil(
              tester,
              () =>
                  controller.draftOwnerId == conversationId &&
                  !controller.restoringDraft,
            );
            final editor = tester.widget<EditableText>(field);
            expect(editor.readOnly, isFalse);
            expect(editor.controller.text, 'First draftPASTE');
            await tester.enterText(field, '${editor.controller.text} from B');
            await tester.pump();
            await finishHomeIo(tester, drafts.flush());
            const expected = 'First draftPASTE from B';
            expect(editor.controller.text, expected);
            expect(drafts.peek(conversationId)!.active.text, expected);
            expect(drafts.peek(id)!.active.text, 'Still editing');
            Future<void> checkRow(String owner, String text) async {
              late ComposerDraft reloaded;
              await finishHomeIo(
                tester,
                (() async {
                  final row = await lease.extensionEntityStore.get(
                    ComposerDraftStore.kind,
                    owner,
                  );
                  reloaded = ComposerDraft.fromJson(row!.payload);
                })(),
              );
              expect(reloaded.active.text, text);
              expect(reloaded.active.quotes, isEmpty);
              expect(reloaded.active.selectionExtent, text.length);
            }

            await checkRow(conversationId, expected);
            await checkRow(id, 'Still editing');
          }
          await messenger.handlePlatformMessage(
            shortcut.name,
            shortcut.codec.encodeMethodCall(const MethodCall('show')),
            null,
          );
          await tester.pumpAndSettle();
          expect(find.byType(SafeLaunchPage), findsOneWidget);
          var back = 0;
          await SafeLaunchShortcut.setAndroidBackHandler(() => back++);
          await tester.pumpWidget(const SizedBox.shrink());
          await messenger.handlePlatformMessage(
            shortcut.name,
            shortcut.codec.encodeMethodCall(const MethodCall('back')),
            null,
          );
          await SafeLaunchShortcut.setAndroidBackHandler(null);
          expect(back, 1);
          expect(background.visibleConversation, isNull);
          expect(hooks(next), everyElement(isNull));
          await finishHomeIo(tester, prefs.flushPendingWrites());
        } else if (!suspended) {
          final bar = find.byType(ChatInputBar);
          expect(settings.newChatOnLaunch, isFalse);
          expect(chat.currentConversationId, conversationId);
          expect(
            tester.widget<ChatInputBar>(bar).conversationId,
            conversationId,
          );
          final l = AppLocalizations.of(tester.element(bar))!;
          await tester.tap(find.byTooltip(l.chatInputBarMoreTooltip));
          await tester.pumpAndSettle();
          expect(find.byType(BottomToolsSheet), findsOneWidget);
          final skillsRow = tester.widget<ToolsSheetRow>(
            find.byKey(sessionSkillsKey),
          );
          expect(skillsRow.onLongPress, isNotNull);
          expect(skillsRow.trailing, isNotNull);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(l.chatInputBarActionsMoreTooltip));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.workspaceEntrySessionSkills));
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<ConversationSkillsPanel>(
                  find.byType(ConversationSkillsPanel),
                )
                .conversationId,
            conversationId,
          );
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(l.chatInputBarActionsMoreTooltip));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text(l.contextManagement));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.contextManagement));
          await tester.pumpAndSettle();
          expect(find.byType(ContextManagementSheet), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        } else {
          WorkspaceNavigation.onOpenTerminal = nextTerminal;
          SafeLaunchShortcut.listen(() => nextShortcutCalls++);
          addTearDown(() => WorkspaceNavigation.onOpenTerminal = null);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        if (!replace) gate?.complete();
        await finishHomeIo(tester, initialization);
        await finishHomeIo(tester, skills);
        expect(env.isDisposed, isTrue);
        if (suspended) {
          expect(runtime.runtime, isNull);
          expect(runtime.lastStatus, isNull);
          expect(
            WorkspaceNavigation.onOpenTerminal,
            replace ? isNull : nextTerminal,
          );
          WorkspaceNavigation.onOpenTerminal = null;
        } else {
          expect(() => dependencies!.addListener(() {}), throwsFlutterError);
        }
        expect(hooks(), everyElement(isNull));
        expect(binding(conversationId), isNull);
        expect(safeHost, 1);
        await messenger.handlePlatformMessage(
          shortcut.name,
          shortcut.codec.encodeMethodCall(const MethodCall('show')),
          null,
        );
        expect(nextShortcutCalls, suspended && !replace ? 1 : 0);
        expect(SafeLaunchShortcut.takePending(), !suspended || replace);
        expect(
          () => home.drawerController.addListener(() {}),
          throwsFlutterError,
        );
        expect(
          () => home.assistantPickerCloseTick.addListener(() {}),
          throwsFlutterError,
        );
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
