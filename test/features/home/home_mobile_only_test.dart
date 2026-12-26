import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/core/database/chat_database_repository.dart';
import 'package:Kelivo/core/database/composer_draft_store.dart';
import 'package:Kelivo/core/database/extension_entity_store.dart';
import 'package:Kelivo/core/models/composer_draft.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/core/services/mobile_background.dart';
import 'package:Kelivo/core/services/notification_service.dart';
import 'package:Kelivo/features/safe_launch/safe_launch.dart';
import 'package:Kelivo/features/safe_launch/safe_launch_page.dart';
import 'package:Kelivo/features/chat/widgets/tools_sheet_row.dart';
import 'package:Kelivo/features/home/pages/home_mobile_layout.dart';
import 'package:Kelivo/features/home/pages/home_page.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/features/home/widgets/message_list_view.dart';
import 'package:Kelivo/features/home/widgets/side_drawer.dart';
import 'package:Kelivo/features/media/pages/media_creation_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/interactive_drawer.dart';
import 'package:Kelivo/utils/sandbox_path_resolver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/home_page_test_app.dart';

class _HeldDrafts extends ComposerDraftStore {
  _HeldDrafts(super.db);
  String? hold;
  bool holdFresh = false;
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<ComposerDraft> load(String id, {String? assistantId}) async {
    if (holdFresh && peek(id) == null) hold ??= id;
    if (id == hold) {
      if (!started.isCompleted) started.complete();
      await release.future;
    }
    return super.load(id, assistantId: assistantId);
  }
}

class _HeldRepository extends ChatDatabaseRepository {
  _HeldRepository(super.db) : drafts = _HeldDrafts(db);
  final _HeldDrafts drafts;
  @override
  ComposerDraftStore get composerDrafts => drafts;
}

void main() {
  final bar = find.byType(ChatInputBar);
  final editor = find.descendant(of: bar, matching: find.byType(EditableText));

  for (final safe in [false, true]) {
    testWidgets('startup holds input until draft ownership: safe=$safe', (
      tester,
    ) async {
      const process = MethodChannel('app.process_text');
      const shortcut = MethodChannel('app.safe_launch');
      final messenger = tester.binding.defaultBinaryMessenger;
      var reads = 0;
      messenger.setMockMethodCallHandler(process, (call) async {
        expect(call.method, 'getInitialText');
        reads++;
        return 'initial';
      });
      messenger.setMockMethodCallHandler(
        shortcut,
        (call) async => switch (call.method) {
          'takeInitial' => false,
          'takeDraftInput' => {'text': 'recovery'},
          _ => null,
        },
      );
      await finishHomeIo(tester, SafeLaunchShortcut.install());
      final gate = Completer<void>();
      addTearDown(() {
        if (!gate.isCompleted) gate.complete();
        messenger.setMockMethodCallHandler(process, null);
        messenger.setMockMethodCallHandler(shortcut, null);
        shortcut.setMethodCallHandler(null);
      });
      late ChatService chat;
      late String saved;
      await pumpHomePage(
        tester,
        home: const SafeLaunchHost(child: HomePage()),
        holdSettings: gate.future,
        seed: (service, assistant) async {
          chat = service;
          saved = (await chat.createConversation(
            title: 'Existing',
            assistantId: assistant,
          )).id;
          await chat.addMessage(
            conversationId: saved,
            role: 'user',
            content: 'Message',
          );
          final drafts = chat.composerDrafts!;
          await drafts.load(saved);
          drafts.setInput(saved, const ComposerDraftInput(text: 'saved:'));
          await drafts.flush();
        },
      );
      await tester.pump();
      final l = AppLocalizations.of(tester.element(bar))!;
      final media = tester.widget<ChatInputBar>(bar).mediaController!;
      EditableText field() => tester.widget<EditableText>(editor);
      expect(media.draftOwnerId, isNull);
      final wasReadOnly = field().readOnly;
      await messenger.handlePlatformMessage(
        process.name,
        process.codec.encodeMethodCall(
          const MethodCall('onProcessText', 'live'),
        ),
        null,
      );
      await tester.pump();
      final before = field().controller.text;
      final send = tester.widget<InkWell>(
        find.descendant(
          of: find.byTooltip(l.chatInputBarSendTooltip),
          matching: find.byType(InkWell),
        ),
      );
      expect(send.onTap, isNull);
      expect(media.canInsertKeyboardImage, isFalse);
      await tester.tap(find.byTooltip(l.chatInputBarAttachmentsTooltip));
      await tester.pump(const Duration(milliseconds: 350));
      final opened = find.text(l.bottomToolsSheetCamera).evaluate().isNotEmpty;
      if (opened) {
        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }
      if (safe) {
        await messenger.handlePlatformMessage(
          shortcut.name,
          shortcut.codec.encodeMethodCall(const MethodCall('show')),
          null,
        );
        await tester.pump();
        await tester.pump();
        await tester.tap(find.text(l.safeLaunchNewChat));
        await pumpHomeUntil(
          tester,
          () =>
              find.byType(SafeLaunchPage).evaluate().isEmpty &&
              media.draftOwnerId != null,
        );
      }
      gate.complete();
      await pumpHomeUntil(
        tester,
        () => media.draftOwnerId != null && !media.restoringDraft,
      );
      final owner = media.draftOwnerId!;
      final expected = safe ? 'initialliverecovery' : 'saved:initiallive';
      expect(owner, safe ? isNot(saved) : saved);
      expect(field().controller.text, expected);
      expect(reads, 1);
      expect(before, isEmpty);
      expect(wasReadOnly, isTrue);
      expect(opened, isFalse);
      expect(field().readOnly, isFalse);
      expect(chat.composerDrafts!.peek(owner)!.active.text, expected);
      if (safe) expect(chat.composerDrafts!.peek(saved)!.active.text, 'saved:');
      await tester.enterText(editor, '$expected typed');
      await tester.pump(const Duration(milliseconds: 300));
      expect(field().controller.text, '$expected typed');
      expect(chat.composerDrafts!.peek(owner)!.active.text, '$expected typed');
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  for (final delivery in ['live', 'initial', 'recovery', 'cold recovery']) {
    testWidgets('Android $delivery selection stays with its original draft', (
      tester,
    ) async {
      const process = MethodChannel('app.process_text');
      const shortcut = MethodChannel('app.safe_launch');
      final messenger = tester.binding.defaultBinaryMessenger;
      final holdFresh = delivery == 'cold recovery';
      final recovery = delivery == 'recovery' || holdFresh;
      final read = Completer<void>();
      final release = Completer<void>();
      var recoveryReads = 0;
      late _HeldDrafts drafts;
      late ExtensionEntityStore rows;
      late String first, second;
      const other = ComposerDraftInput(
        text: 'do not replace',
        selectionBase: 3,
        selectionExtent: 9,
      );
      messenger.setMockMethodCallHandler(process, (call) async {
        if (delivery != 'initial') return null;
        read.complete();
        await release.future;
        return 'initial';
      });
      messenger.setMockMethodCallHandler(shortcut, (call) async {
        if (call.method != 'takeDraftInput') return null;
        recoveryReads++;
        read.complete();
        await release.future;
        return {'text': 'recovery'};
      });
      addTearDown(() {
        if (!release.isCompleted) release.complete();
        messenger.setMockMethodCallHandler(process, null);
        messenger.setMockMethodCallHandler(shortcut, null);
      });
      await pumpHomePage(
        tester,
        home: HomePage(safeChat: recovery ? const SafeChatStart() : null),
        holdSettings: Future.value(),
        repository: (harness) {
          rows = ExtensionEntityStore(harness.database);
          final repository = _HeldRepository(harness.database);
          drafts = repository.drafts;
          return repository;
        },
        seed: (chat, assistant) async {
          Future<String> seed(String title, ComposerDraftInput input) async {
            final id = (await chat.createConversation(
              title: title,
              assistantId: assistant,
            )).id;
            await chat.addMessage(
              conversationId: id,
              role: 'user',
              content: title,
            );
            await drafts.load(id);
            drafts.setInput(id, input);
            await drafts.flush();
            return id;
          }

          second = await seed('Other', other);
          first = await seed(
            'First',
            const ComposerDraftInput(
              text: 'A:old',
              selectionBase: 2,
              selectionExtent: 5,
            ),
          );
          if (delivery == 'live') drafts.hold = first;
          drafts.holdFresh = holdFresh;
        },
      );
      addTearDown(() {
        if (!drafts.release.isCompleted) drafts.release.complete();
      });
      HomeMobileScaffold home() =>
          tester.widget<HomeMobileScaffold>(find.byType(HomeMobileScaffold));
      final media = tester.widget<ChatInputBar>(bar).mediaController!;
      if (holdFresh) {
        await finishHomeIo(tester, drafts.started.future);
        await tester.pump();
        expect(drafts.hold, isNot(anyOf(first, second)));
        first = drafts.hold!;
        expect(home().conversationId, first);
        expect(media.restoringDraft, isTrue);
        expect(read.isCompleted, isFalse);
      } else if (delivery == 'live') {
        await finishHomeIo(tester, drafts.started.future);
        expect(home().conversationId, first);
        expect(media.restoringDraft, isTrue);
        await messenger.handlePlatformMessage(
          process.name,
          process.codec.encodeMethodCall(
            const MethodCall('onProcessText', 'live'),
          ),
          null,
        );
        await tester.pump();
      } else {
        await finishHomeIo(tester, read.future);
        await pumpHomeUntil(
          tester,
          () => media.draftOwnerId != null && !media.restoringDraft,
        );
        if (recovery) {
          expect(media.draftOwnerId, isNot(first));
          first = media.draftOwnerId!;
        }
        expect(media.draftOwnerId, first);
      }
      home().onSelectConversation(second);
      await pumpHomeUntil(
        tester,
        () => media.draftOwnerId == second && !media.restoringDraft,
      );
      final field = tester.widget<EditableText>(editor).controller;
      const selected = TextSelection(baseOffset: 3, extentOffset: 9);
      expect(field.text, other.text);
      expect(field.selection, selected);
      if (holdFresh) expect(read.isCompleted, isFalse);
      drafts.release.complete();
      if (holdFresh) await finishHomeIo(tester, read.future);
      release.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(field.text, other.text);
      expect(field.selection, selected);
      expect(drafts.peek(second)!.active.sameValue(other), isTrue);
      final expected = recovery ? 'recovery' : 'A:$delivery';
      await pumpHomeUntil(
        tester,
        () => drafts.peek(first)?.active.text == expected,
      );
      if (holdFresh) {
        await finishHomeIo(tester, drafts.flush());
        Future<ComposerDraftInput> stored(String id) async {
          late ComposerDraftInput input;
          await finishHomeIo(
            tester,
            rows.get(ComposerDraftStore.kind, id).then((row) {
              input = ComposerDraft.fromJson(row!.payload).active;
            }),
          );
          return input;
        }

        expect((await stored(first)).text, expected);
        expect((await stored(second)).sameValue(other), isTrue);
        expect(media.draftOwnerId, second);
        expect(field.text, other.text);
        expect(field.selection, selected);
      }
      home().onSelectConversation(first);
      await pumpHomeUntil(
        tester,
        () => media.draftOwnerId == first && !media.restoringDraft,
      );
      expect(field.text, expected);
      expect(field.selection, TextSelection.collapsed(offset: expected.length));
      expect(drafts.peek(second)!.active.sameValue(other), isTrue);
      await tester.pump(const Duration(milliseconds: 600));
      expect(recoveryReads, recovery ? 1 : 0);
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  Future<void> openChat(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await pumpHomePage(
      tester,
      home: const HomePage(),
      withCreation: true,
      seed: (chat, assistant) async {
        final conversation = await chat.createConversation(
          title: 'Draft',
          assistantId: assistant,
        );
        await chat.addMessage(
          conversationId: conversation.id,
          role: 'user',
          content: 'Select a model',
        );
      },
    );
  }

  testWidgets(
    'Android rotation preserves the mobile drawer, editor and draft',
    (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        (call) async {
          calls.add(call.method);
          return false;
        },
      );
      await openChat(tester, const Size(390, 844));
      expect(find.byType(HomeMobileScaffold), findsOneWidget);
      await tester.enterText(editor, 'Keep my draft');
      await tester.pumpAndSettle();
      final composer = tester.state(bar);
      final l = AppLocalizations.of(tester.element(bar))!;
      final move = tester
          .widget<ChatInputBar>(bar)
          .mediaController!
          .sharedDraftAction;
      move.value = () {};
      for (final size in const [
        Size(1280, 800),
        Size(800, 1280),
        Size(1600, 1000),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(
          find.byType(HomeMobileScaffold),
          findsOneWidget,
          reason: '$size',
        );
        expect(find.byType(InteractiveDrawer), findsOneWidget);
        expect(tester.state(bar), same(composer));
        expect(find.text(l.incomingShareTitle), findsOneWidget);
        expect(
          tester.widget<EditableText>(editor).controller.text,
          'Keep my draft',
        );
        expect(tester.takeException(), isNull);
      }
      expect(calls, isEmpty);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets(
      'Notification reveals chat, message and draft from Creation at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        late String first, destination, message;
        late String middle;
        await pumpHomePage(
          tester,
          home: const HomePage(),
          withCreation: true,
          seed: (chat, assistant) async {
            destination = (await chat.createConversation(
              title: 'Destination',
              assistantId: assistant,
            )).id;
            for (var i = 0; i < 50; i++) {
              final row = await chat.addMessage(
                conversationId: destination,
                role: 'user',
                content: 'Row $i',
              );
              if (i == 4) message = row.id;
              if (i == 22) middle = row.id;
            }
            final drafts = chat.composerDrafts!;
            await drafts.load(destination);
            drafts.setInput(
              destination,
              const ComposerDraftInput(text: 'Destination draft'),
            );
            await drafts.flush();
            first = (await chat.createConversation(
              title: 'Start',
              assistantId: assistant,
            )).id;
            await chat.addMessage(
              conversationId: first,
              role: 'user',
              content: 'Start',
            );
          },
        );
        HomeMobileScaffold home() =>
            tester.widget<HomeMobileScaffold>(find.byType(HomeMobileScaffold));
        final visible =
            MobileBackgroundCoordinator.instance.visibleConversation!;
        expect(visible(), first);
        home().onToggleDrawer();
        await tester.pumpAndSettle();
        tester.widget<SideDrawer>(find.byType(SideDrawer)).onOpenCreation!();
        await tester.pumpAndSettle();
        expect(find.byType(MediaCreationPage), findsOneWidget);
        final hidden = visible();
        home().onToggleDrawer();
        await tester.pumpAndSettle();
        NotificationService.openConversation(destination, messageId: message);
        await pumpHomeUntil(
          tester,
          () =>
              home().conversationId == destination &&
              bar.evaluate().isNotEmpty &&
              tester.widget<ChatInputBar>(bar).mediaController!.draftOwnerId ==
                  destination,
        );
        expect(hidden, isNull);
        expect(find.byType(MediaCreationPage), findsNothing);
        expect(home().drawerController.isClosed, isTrue);
        expect(visible(), destination);
        expect(
          tester.widget<EditableText>(editor).controller.text,
          'Destination draft',
        );
        final timeline = tester.widget<MessageListView>(
          find.byType(MessageListView),
        );
        final range = timeline.listController.visibleRange!;
        expect(
          timeline.messages.indexWhere((m) => m.id == message),
          inInclusiveRange(range.$1, range.$2),
        );
        expect(NotificationService.takePendingMessageId(destination), isNull);
        home().onOpenCreation!();
        await tester.pumpAndSettle();
        expect(visible(), isNull);
        NotificationService.openConversation(destination, messageId: middle);
        await tester.pumpAndSettle();
        final returned = tester.widget<MessageListView>(
          find.byType(MessageListView),
        );
        final visibleRows = returned.listController.visibleRange!;
        expect(
          returned.messages.indexWhere((m) => m.id == middle),
          inInclusiveRange(visibleRows.$1, visibleRows.$2),
        );
        expect(visible(), destination);
        expect(
          tester.widget<EditableText>(editor).controller.text,
          'Destination draft',
        );
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }

  testWidgets('picked image keeps its identity across selection and Creation', (
    tester,
  ) async {
    final root = Directory.systemTemp.createTempSync('home-picked-');
    addTearDown(() => root.deleteSync(recursive: true));
    final docs = root.path.replaceAll(Platform.pathSeparator, '/');
    SandboxPathResolver.debugSetDirs(docsDir: docs);
    addTearDown(SandboxPathResolver.debugSetDirs);
    final picked = File('$docs/external/images/picked.png');
    final managed = File('$docs/images/picked.png');
    final bytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );
    picked.parent.createSync(recursive: true);
    managed.parent.createSync(recursive: true);
    picked.writeAsBytesSync(bytes);
    managed.writeAsBytesSync([...bytes, 42]);
    await openChat(tester, const Size(390, 844));
    final media = tester.widget<ChatInputBar>(bar).mediaController!;
    media.addImages([picked.path]);
    await tester.pump();
    await pumpHomeUntil(
      tester,
      () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
    );
    final list = tester.widget<MessageListView>(find.byType(MessageListView));
    list.onSelectMessages!(0, list.messages);
    await tester.pumpAndSettle();
    expect(media.isAttached, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(media.isAttached, isTrue);
    final selected = media.snapshotDraft('').images.single;
    tester
        .widget<HomeMobileScaffold>(find.byType(HomeMobileScaffold))
        .onOpenCreation!();
    await tester.pumpAndSettle();
    expect(media.isAttached, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(media.isAttached, isTrue);
    late DraftImage submitted;
    media.onBeginSubmission = (input) {
      submitted = input.images.single;
      // Stop at the draft transaction boundary, before a model can run.
      throw StateError('test submission stopped');
    };
    await tester.tap(
      find.byTooltip(
        AppLocalizations.of(tester.element(bar))!.chatInputBarSendTooltip,
      ),
    );
    await pumpHomeUntil(
      tester,
      () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
    );
    for (final image in [selected, submitted]) {
      expect(File(image.path).readAsBytesSync(), bytes);
      expect(image.path, picked.path);
      expect(image.sourcePath, picked.path);
      expect(image.sourceIsOriginal, isTrue);
    }
    expect(picked.readAsBytesSync(), bytes);
    expect(managed.readAsBytesSync(), [...bytes, 42]);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('wide Android drawer opens Creation and back returns to chat', (
    tester,
  ) async {
    await openChat(tester, const Size(1280, 800));
    final home = tester.widget<HomeMobileScaffold>(
      find.byType(HomeMobileScaffold),
    );
    home.onToggleDrawer();
    await tester.pumpAndSettle();
    tester.widget<SideDrawer>(find.byType(SideDrawer)).onOpenCreation!();
    await tester.pumpAndSettle();
    expect(find.byType(MediaCreationPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MediaCreationPage), findsNothing);
    expect(
      tester
          .widget<HomeMobileScaffold>(find.byType(HomeMobileScaffold))
          .conversationId,
      home.conversationId,
    );
    expect(bar, findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  for (final size in const [
    Size(320, 690),
    Size(390, 844),
    Size(844, 390),
    Size(1280, 800),
  ]) {
    testWidgets('Home exposes Android Attach and More actions at $size', (
      tester,
    ) async {
      await openChat(tester, size);
      final l = AppLocalizations.of(tester.element(bar))!;
      final attach = find.byTooltip(l.chatInputBarAttachmentsTooltip);
      final more = find.byTooltip(l.chatInputBarActionsMoreTooltip);
      Future<void> checkActions(Finder button, List<String> labels) async {
        await tester.tap(button.hitTestable());
        await tester.pumpAndSettle();
        for (final label in labels) {
          expect(
            find.byWidgetPredicate(
              (w) => w is ToolsSheetRow && w.label == label,
            ),
            findsOneWidget,
            reason: label,
          );
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      await checkActions(attach, [
        l.bottomToolsSheetCamera,
        l.bottomToolsSheetPhotos,
        l.bottomToolsSheetUpload,
      ]);
      await checkActions(more, [
        l.workspaceEntrySessionSkills,
        l.browserOpen,
        l.miniMapTooltip,
        l.contextManagement,
      ]);
      expect(find.byTooltip(l.chatInputBarMoreTooltip), findsOneWidget);
      await tester.enterText(editor, 'Typing');
      await tester.pumpAndSettle();
      expect(attach.hitTestable(), findsOneWidget);
      expect(more.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
