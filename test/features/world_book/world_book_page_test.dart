import 'package:Kelivo/core/providers/settings_provider.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:Kelivo/core/models/world_book.dart';
import 'package:Kelivo/core/providers/world_book_provider.dart';
import 'package:Kelivo/features/world_book/pages/world_book_page.dart';
import 'package:Kelivo/features/world_book/widgets/world_book_entry_widgets.dart';
import 'package:Kelivo/features/world_book/widgets/world_book_card_header.dart';
import 'package:Kelivo/features/world_book/widgets/world_book_library.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/ios_form_text_field.dart';
import 'package:Kelivo/shared/widgets/ios_checkbox.dart';
import 'package:Kelivo/shared/widgets/ios_switch.dart';
import 'package:Kelivo/shared/widgets/adaptive_form.dart';
import 'package:Kelivo/shared/widgets/snackbar.dart';
import 'package:Kelivo/shared/widgets/text_input_dialog.dart';
import 'package:Kelivo/theme/theme_factory.dart';

import '../../support/business_test_harness.dart';

class _WorldBookFilePicker extends FilePicker {
  _WorldBookFilePicker(this.json);

  final Map<String, dynamic> json;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    expect(allowedExtensions, ['json']);
    expect(withData, isTrue);
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(json)));
    return FilePickerResult([
      PlatformFile(
        name: 'Imported world.json',
        size: bytes.length,
        bytes: bytes,
      ),
    ]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final harnesses = Expando<BusinessTestHarness>();
  final screenshotDir = Platform.environment['KELIVO_WORLD_BOOK_SCREENSHOTS'];
  setUpAll(() async {
    if (screenshotDir == null) return;
    final font = File('/System/Library/Fonts/Supplemental/Arial.ttf');
    final bytes = await font.readAsBytes();
    await (FontLoader(
      'WorldBookPreview',
    )..addFont(Future.value(bytes.buffer.asByteData()))).load();
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
          rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
        ))
        .load();
  });

  Future<WorldBookProvider> mount(
    WidgetTester tester, {
    required double width,
    Brightness brightness = Brightness.light,
    Size? size,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    final harness = await tester.runAsync(() => createBusinessTestHarness());
    late WorldBookProvider provider;
    late SettingsProvider settings;
    await tester.runAsync(() async {
      provider = WorldBookProvider(preferences: harness!.preferences);
      harnesses[provider] = harness;
      settings = SettingsProvider(harness.preferences);
      await settings.loaded;
      await provider.initialize();
      await provider.addBook(
        const WorldBook(
          id: 'book',
          name: 'Story world',
          description: 'Characters and setting',
          entries: [
            WorldBookEntry(
              id: 'alpha',
              name: 'Alpha',
              content: 'A',
              keywords: ['dragon'],
              sticky: 3,
              cooldown: 2,
              position: WorldBookInjectionPosition.beforeSystemPrompt,
            ),
            WorldBookEntry(
              id: 'beta',
              name: 'Beta',
              content: 'B',
              constantActive: true,
              position: WorldBookInjectionPosition.atDepth,
            ),
            WorldBookEntry(
              id: 'gamma',
              name: 'Gamma',
              content: 'C',
              enabled: false,
              constantActive: true,
              position: WorldBookInjectionPosition.bottomOfChat,
            ),
          ],
        ),
      );
    });
    tester.view.physicalSize = size ?? Size(width, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var theme =
        (brightness == Brightness.light
                ? buildLightTheme(null)
                : buildDarkTheme(null))
            .copyWith(platform: TargetPlatform.android);
    if (screenshotDir != null) {
      theme = theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: 'WorldBookPreview'),
        primaryTextTheme: theme.primaryTextTheme.apply(
          fontFamily: 'WorldBookPreview',
        ),
      );
    }
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: RepaintBoundary(
          key: const ValueKey('world-book-screenshot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: AppSnackBarOverlay(child: child!),
            ),
            home: const WorldBookPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return provider;
  }

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (screenshotDir == null) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('world-book-screenshot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await Directory(screenshotDir).create(recursive: true);
      await File(
        '$screenshotDir/$name.png',
      ).writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> reloadBooks(
    WidgetTester tester,
    WorldBookProvider provider,
  ) async {
    var completed = false;
    final reload = provider.loadAll().then((_) {
      completed = true;
    });
    // UI callbacks use FakeAsync; the serialized writes also need real SQLite
    // work to finish. Keep both schedulers moving until the queued reload ends.
    for (var i = 0; i < 100 && !completed; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(completed, isTrue, reason: 'World book operations did not finish');
    await reload;
    await tester.pumpAndSettle();
  }

  Future<void> completeTransfer(
    WidgetTester tester,
    String targetId,
    String successMessage,
  ) async {
    await tester.tap(find.byKey(ValueKey('world-book-destination-$targetId')));
    await tester.pump();
    for (
      var i = 0;
      i < 100 && find.text(successMessage).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(find.text(successMessage), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  for (final width in [393.0, 1280.0]) {
    final platform = 'width-$width';
    testWidgets('$platform edits a book and its group from the same form', (
      tester,
    ) async {
      const haptics = MethodChannel('haptic_feedback');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(haptics, (_) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(haptics, null));
      final provider = await mount(tester, width: width);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(WorldBookLibrary)),
      )!;
      final groupField = find.text(l10n.worldBookGroupLabel);

      await tester.tap(find.byTooltip(l10n.worldBookConfig));
      await tester.pumpAndSettle();
      expect(find.text(l10n.worldBookGroupUngrouped), findsOneWidget);
      await tester.tap(groupField);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.worldBookGroupNew).last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(TextInputDialog),
          matching: find.byType(EditableText),
        ),
        'History',
      );
      await tester.pump();
      await tester.tap(find.text(l10n.worldBookSave).last);
      await reloadBooks(tester, provider);
      expect(
        find.descendant(
          of: find.byType(AdaptiveForm),
          matching: find.text('History'),
        ),
        findsOneWidget,
      );
      final id = provider.groups.keys.single;
      expect(provider.groupIdForBook('book'), isNull);

      await tester.enterText(find.byType(EditableText).first, 'Renamed lore');
      await tester.tap(
        find.descendant(
          of: find.byType(AdaptiveForm),
          matching: find.byType(IosSwitch),
        ),
      );
      await tester.tap(find.text(l10n.worldBookSave));
      await reloadBooks(tester, provider);
      expect(provider.groupIdForBook('book'), id);
      expect(provider.getById('book')?.name, 'Renamed lore');
      expect(provider.getById('book')?.entries.length, 3);
      expect(provider.getById('book')?.enabled, isFalse);
      expect(
        find.descendant(
          of: find.byType(WorldBookCardHeader),
          matching: find.textContaining(l10n.worldBookDisabledTag),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip(l10n.worldBookConfig));
      await tester.pumpAndSettle();
      await tester.tap(groupField);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-option-ungrouped')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.worldBookCancel));
      await tester.pumpAndSettle();
      expect(provider.groupIdForBook('book'), id);
    }, variant: TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('$platform reorders empty World Book groups by dragging', (
      tester,
    ) async {
      const haptics = MethodChannel('haptic_feedback');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(haptics, (_) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(haptics, null));
      final provider = await mount(tester, width: width);
      await tester.runAsync(() async {
        await provider.deleteBook('book');
        await provider.createGroup('Past');
        await provider.createGroup('Present');
        await provider.createGroup('Future');
      });
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(WorldBookLibrary)),
      )!;
      await tester.tap(find.byKey(const ValueKey('world-book-library-menu')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.worldBookGroupSelectBooks), findsNothing);
      await tester.tap(find.text(l10n.worldBookGroupOrder));
      await tester.pumpAndSettle();

      final handles = find.byType(ReorderableDragStartListener);
      expect(handles, findsNWidgets(3));
      Future<void> moveFirstToLast({bool pumpFrames = true}) async {
        final start = tester.getCenter(handles.first);
        final end = tester.getCenter(handles.last) + const Offset(0, 12);
        final drag = await tester.startGesture(
          start,
          kind: PointerDeviceKind.touch,
        );
        for (var step = 1; step <= 12; step++) {
          await drag.moveTo(Offset.lerp(start, end, step / 12)!);
          if (pumpFrames) await tester.pump(const Duration(milliseconds: 30));
        }
        await drag.up();
      }

      await moveFirstToLast(pumpFrames: false);
      await tester.pumpAndSettle();
      await reloadBooks(tester, provider);
      expect(provider.groups.values, ['Present', 'Past', 'Future']);
      expect(
        tester
            .widgetList<ReorderableDragStartListener>(handles)
            .every((handle) => handle.enabled),
        isTrue,
      );

      final labels = WidgetsLocalizations.of(tester.element(handles.last));
      tester.semantics.performAction(
        find.semantics.byLabel('Future'),
        ui.SemanticsAction.customAction,
        args: CustomSemanticsAction.getIdentifier(
          CustomSemanticsAction(label: labels.reorderItemToStart),
        ),
      );
      await reloadBooks(tester, provider);
      expect(provider.groups.values, ['Future', 'Present', 'Past']);

      await moveFirstToLast();
      await tester.pump(const Duration(milliseconds: 90));
      await tester.tap(find.byTooltip(l10n.worldBookSelectionDone));
      await reloadBooks(tester, provider);
      expect(provider.groups.values, ['Present', 'Past', 'Future']);
      expect(handles, findsNothing);
      final headings = [
        'Present',
        'Past',
        'Future',
      ].map((name) => tester.getTopLeft(find.text(name)).dy).toList();
      expect(headings[0], lessThan(headings[1]));
      expect(headings[1], lessThan(headings[2]));
    }, variant: TargetPlatformVariant({TargetPlatform.android}));

    testWidgets(
      '$platform shows multiple World Book groups and keeps cards in selection',
      (tester) async {
        const haptics = MethodChannel('haptic_feedback');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(haptics, (_) async => null);
        addTearDown(() => messenger.setMockMethodCallHandler(haptics, null));
        final provider = await mount(tester, width: width);
        await tester.runAsync(() async {
          final past = await provider.createGroup('Past timeline');
          final present = await provider.createGroup('Present timeline');
          await provider.addBook(
            const WorldBook(id: 'past', name: 'Past book'),
            groupId: past,
          );
          await provider.addBook(
            const WorldBook(id: 'present', name: 'Present book'),
            groupId: present,
          );
        });
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(WorldBookLibrary)),
        )!;
        final past = find.text('Past timeline');
        final present = find.text('Present timeline');
        final editor = find.descendant(
          of: find.byType(TextInputDialog),
          matching: find.byType(EditableText),
        );
        expect(past, findsOneWidget);
        expect(present, findsOneWidget);
        expect(find.text(l10n.worldBookGroupUngrouped), findsOneWidget);
        expect(find.text('Past book'), findsOneWidget);
        expect(find.text('Present book'), findsOneWidget);

        await tester.tap(past);
        await tester.pumpAndSettle();
        expect(find.text('Past book'), findsNothing);
        expect(find.text('Present book'), findsOneWidget);
        await tester.tap(past);
        await tester.pumpAndSettle();
        expect(find.text('Past book'), findsOneWidget);
        expect(find.text('Present book'), findsOneWidget);

        await tester.tap(find.byTooltip(l10n.worldBookGroupNew));
        await tester.pumpAndSettle();
        await tester.enterText(editor, 'Shared');
        await tester.pump();
        await tester.tap(find.text(l10n.worldBookSave));
        await reloadBooks(tester, provider);
        final shared = provider.groups.entries
            .singleWhere((entry) => entry.value == 'Shared')
            .key;

        final libraryMenu = find.byKey(
          const ValueKey('world-book-library-menu'),
        );
        await tester.tap(libraryMenu);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.worldBookGroupSelectBooks));
        await tester.pumpAndSettle();
        for (final id in ['book', 'past']) {
          final checkbox = find.byKey(ValueKey('world-book-select-$id'));
          expect(
            find.ancestor(
              of: checkbox,
              matching: find.byType(WorldBookCardHeader),
            ),
            findsOneWidget,
          );
          await tester.tap(checkbox);
          await tester.pump();
        }
        expect(find.text(l10n.worldBookGroupSelectedBooks(2)), findsOneWidget);
        await tester.tap(find.text(l10n.worldBookGroupMove));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('group-option-$shared')));
        await reloadBooks(tester, provider);
        expect(provider.booksInGroup(shared).map((book) => book.id), [
          'book',
          'past',
        ]);
        expect(past, findsOneWidget);
        expect(present, findsOneWidget);

        final sharedMenu = find.byKey(
          ValueKey('world-book-group-menu-$shared'),
        );
        await tester.tap(sharedMenu);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.worldBookGroupRename));
        await tester.pumpAndSettle();
        await tester.enterText(editor, 'Shared lore');
        await tester.pump();
        await tester.tap(find.text(l10n.worldBookSave));
        await reloadBooks(tester, provider);
        expect(find.text('Shared lore'), findsOneWidget);

        await tester.tap(sharedMenu);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.worldBookGroupDelete));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.worldBookDelete));
        await reloadBooks(tester, provider);
        expect(find.text('Shared lore'), findsNothing);
        expect(provider.booksInGroup(null).map((book) => book.id), [
          'book',
          'past',
        ]);
        expect(find.text(l10n.worldBookGroupUngrouped), findsOneWidget);

        await tester.tap(libraryMenu);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.worldBookOrder));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('world-book-order-book')),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip(l10n.worldBookSelectionDone));
        await tester.pumpAndSettle();
        expect(past, findsOneWidget);
        expect(present, findsOneWidget);
      },
      variant: TargetPlatformVariant({TargetPlatform.android}),
    );

    testWidgets(
      '$platform keeps selection after a failed save and can exit selection',
      (tester) async {
        final provider = await mount(tester, width: width);
        final l10n = AppLocalizations.of(
          tester.element(find.text('Story world')),
        )!;
        await tester.tap(find.byTooltip(l10n.worldBookSelectEntries));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Alpha'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('world-book-selection-copy')),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => harnesses[provider]!.preferences.runWithRestoreWriteFence(
            () async {},
          ),
        );
        await completeTransfer(tester, 'book', l10n.worldBookTransferFailed);
        expect(provider.books.single.entries.map((e) => e.id), [
          'alpha',
          'beta',
          'gamma',
        ]);
        expect(find.text(l10n.worldBookSelectedEntries(1)), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('world-book-selection-done')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(IosCheckbox), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
    for (final copy in [false, true]) {
      testWidgets(
        '$platform selects multiple entries and ${copy ? 'copies' : 'moves'} them',
        (tester) async {
          final provider = await mount(
            tester,
            width: width,
            size: Size(width < 1200 ? 320 : 600, 900),
            textScale: 1.4,
            locale: copy ? const Locale('zh') : const Locale('en'),
          );
          await tester.runAsync(
            () => provider.addBook(
              const WorldBook(id: 'target', name: 'Destination'),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.text('Story world')),
          )!;
          final original = provider.getById('book')!.entries;
          await tester.tap(find.byTooltip(l10n.worldBookSelectEntries).first);
          await tester.pumpAndSettle();
          expect(find.text(l10n.worldBookSelectedEntries(0)), findsOneWidget);
          final copyButton = find.byKey(
            const ValueKey('world-book-selection-copy'),
          );
          expect(
            tester.getCenter(copyButton).dy,
            closeTo(
              tester.getCenter(find.text(l10n.worldBookSelectedEntries(0))).dy,
              1,
            ),
          );
          await tester.tap(copyButton);
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsNothing);
          expect(find.byType(BottomSheet), findsNothing);
          await tester.tap(find.byTooltip(l10n.sideDrawerSelectionSelectAll));
          await tester.pumpAndSettle();
          expect(find.text(l10n.worldBookSelectedEntries(3)), findsOneWidget);
          await tester.tap(find.byTooltip(l10n.sideDrawerSelectionDeselectAll));
          await tester.pumpAndSettle();
          expect(find.text(l10n.worldBookSelectedEntries(0)), findsOneWidget);
          // Include a disabled entry, and mix row and checkbox interaction.
          await tester.tap(find.text('Alpha'));
          await tester.tap(
            find.byWidgetPredicate(
              (w) => w is IosCheckbox && w.semanticLabel == 'Gamma',
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.worldBookSelectedEntries(2)), findsOneWidget);
          await screenshot(tester, '$platform-entry-selection');
          final action = find.byKey(
            ValueKey('world-book-selection-${copy ? 'copy' : 'move'}'),
          );
          await tester.ensureVisible(action);
          await tester.tap(action);
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsNothing);
          expect(find.byType(BottomSheet), findsOneWidget);
          expect(
            find.byKey(const ValueKey('world-book-destination-book')),
            copy ? findsOneWidget : findsNothing,
          );
          // Cancelling must retain the selection and leave both books intact.
          await tester.tap(find.byTooltip(l10n.worldBookCancel));
          await tester.pumpAndSettle();
          expect(find.text(l10n.worldBookSelectedEntries(2)), findsOneWidget);
          expect(provider.getById('target')!.entries, isEmpty);
          await tester.tap(action);
          await tester.pumpAndSettle();
          await screenshot(tester, '$platform-entry-destination');
          await completeTransfer(
            tester,
            'target',
            copy
                ? l10n.worldBookEntriesCopied(2)
                : l10n.worldBookEntriesMoved(2),
          );
          await reloadBooks(tester, provider);
          expect(
            provider.getById('book')!.entries.map((e) => e.id),
            copy ? ['alpha', 'beta', 'gamma'] : ['beta'],
          );
          final transferred = provider.getById('target')!.entries;
          expect(transferred.map((e) => e.name), ['Alpha', 'Gamma']);
          for (var i = 0; i < transferred.length; i++) {
            final before = original[i == 0 ? 0 : 2];
            expect(
              transferred[i].toJson()..remove('id'),
              before.toJson()..remove('id'),
            );
            expect(transferred[i].id, copy ? isNot(before.id) : before.id);
          }
          expect(find.byType(IosCheckbox), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      '$platform single-entry copy can duplicate within the same book',
      (tester) async {
        final provider = await mount(tester, width: width);
        final original = provider.books.single.entries.first;
        final l10n = AppLocalizations.of(
          tester.element(find.text('Story world')),
        )!;
        await tester.longPress(find.text('Alpha'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.worldBookCopyEntries));
        await tester.pumpAndSettle();
        await completeTransfer(tester, 'book', l10n.worldBookEntriesCopied(1));
        await reloadBooks(tester, provider);
        expect(provider.books.single.entries, hasLength(4));
        final duplicate = provider.books.single.entries.last;
        expect(duplicate.id, isNot(original.id));
        expect(
          duplicate.toJson()..remove('id'),
          original.toJson()..remove('id'),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$platform single-entry move handles no destinations and moves after one is added',
      (tester) async {
        final provider = await mount(tester, width: width);
        final l10n = AppLocalizations.of(
          tester.element(find.text('Story world')),
        )!;
        Future<void> openMove() async {
          await tester.longPress(find.text('Alpha'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.worldBookMoveEntries));
          await tester.pumpAndSettle();
        }

        await openMove();
        expect(find.text(l10n.worldBookNoMoveTargets), findsOneWidget);
        await tester.tap(find.byTooltip(l10n.worldBookCancel));
        await tester.pumpAndSettle();
        expect(provider.books.single.entries, hasLength(3));
        await tester.runAsync(
          () => provider.addBook(
            const WorldBook(id: 'target', name: 'Destination'),
          ),
        );
        await tester.pumpAndSettle();
        await openMove();
        await completeTransfer(tester, 'target', l10n.worldBookEntriesMoved(1));
        await reloadBooks(tester, provider);
        expect(provider.getById('book')!.entries.map((e) => e.id), [
          'beta',
          'gamma',
        ]);
        expect(provider.getById('target')!.entries.single.id, 'alpha');
        expect(tester.takeException(), isNull);
      },
    );

    for (final unsupported in [false, true]) {
      testWidgets(
        '$platform imports SillyTavern JSON and reports unsupported rules: $unsupported',
        (tester) async {
          final provider = await mount(tester, width: width);
          FilePicker? previousPicker;
          try {
            previousPicker = FilePicker.platform;
          } catch (_) {}
          FilePicker.platform = _WorldBookFilePicker({
            'entries': {
              '0': {
                'uid': 0,
                'key': ['dragon'],
                'comment': 'Imported entry',
                'content': 'Imported lore',
                'position': 4,
                'depth': 0,
                'role': unsupported ? 0 : 1,
                if (unsupported) 'keysecondary': ['mountain'],
              },
            },
          });
          addTearDown(() {
            if (previousPicker != null) FilePicker.platform = previousPicker;
          });
          final l10n = AppLocalizations.of(
            tester.element(find.text('Story world')),
          )!;
          await tester.tap(find.byTooltip(l10n.providersPageImportTooltip));
          await tester.pump();
          for (var i = 0; i < 100 && provider.books.length < 2; i++) {
            await tester.runAsync(() async {
              await Future<void>.delayed(const Duration(milliseconds: 10));
            });
            await tester.pump();
          }
          expect(provider.books, hasLength(2));
          await tester.pumpAndSettle();
          expect(find.text('Imported world'), findsOneWidget);
          expect(find.text('Imported entry'), findsOneWidget);
          final book = provider.books.last;
          expect(book.entries.single.content, 'Imported lore');
          expect(book.entries.single.enabled, !unsupported);
          expect(book.entries.single.role, WorldBookInjectionRole.user);
          expect(book.entries.single.injectDepth, 0);
          expect(
            find.text(l10n.worldBookImportUnsupportedEntries(1)),
            unsupported ? findsOneWidget : findsNothing,
          );
          await reloadBooks(tester, provider);
          expect(provider.books.last.toJson(), book.toJson());
          if (unsupported) {
            await tester.pump(const Duration(seconds: 11));
            await tester.pumpAndSettle();
          } else {
            await tester.tap(find.text('Imported entry'));
            await tester.pumpAndSettle();
            final priority = find.byWidgetPredicate(
              (widget) =>
                  widget is TextField && widget.controller?.text == '-100',
            );
            await tester.ensureVisible(priority);
            await tester.enterText(priority, '-250');
            FocusManager.instance.primaryFocus?.unfocus();
            await tester.pumpAndSettle();
            await tester.tap(find.text(l10n.worldBookSave));
            await tester.pump();
            for (
              var i = 0;
              i < 100 && provider.books.last.entries.single.priority != -250;
              i++
            ) {
              await tester.runAsync(() async {
                await Future<void>.delayed(const Duration(milliseconds: 10));
              });
              await tester.pump();
            }
            await tester.pumpAndSettle();
            final saved = provider.books.last.entries.single;
            expect(saved.priority, -250);
            expect(saved.injectDepth, 0);
            expect(saved.role, WorldBookInjectionRole.user);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
    for (final locale in [const Locale('en'), const Locale('zh')]) {
      testWidgets(
        '$platform ${locale.languageCode} keeps labels and counts aligned at narrow widths',
        (tester) async {
          final provider = await mount(
            tester,
            width: width,
            locale: locale,
            size: Size(width < 1200 ? 320 : 600, 850),
            textScale: 1.4,
          );
          await tester.runAsync(
            () => provider.updateBook(
              provider.books.single.id,
              (current) => current.copyWith(
                name: 'A world with a long name 很长的世界书名称',
                entries: [
                  current.entries.first.copyWith(
                    name: 'A very long entry title 很长的条目名称',
                  ),
                  ...current.entries.skip(1),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final title in find.byType(WorldBookEntryTitle).evaluate()) {
            final row = find.byWidget(title.widget);
            final label = find
                .descendant(of: row, matching: find.byType(Text))
                .first;
            final badge = find.descendant(
              of: row,
              matching: find.byType(WorldBookPositionBadge),
            );
            expect(
              tester.getCenter(label).dy,
              closeTo(tester.getCenter(badge).dy, 1),
            );
            expect(
              tester.getRect(label).right,
              lessThan(tester.getRect(badge).left),
            );
          }
          final l10n = AppLocalizations.of(tester.element(find.text('2/3')))!;
          expect(find.text(l10n.worldBookSelectEntries), findsNothing);
          expect(
            tester.getCenter(find.byTooltip(l10n.worldBookSelectEntries)).dy,
            closeTo(
              tester.getCenter(find.byTooltip(l10n.worldBookAddEntry)).dy,
              1,
            ),
          );
          final actionsY = tester
              .getCenter(find.byTooltip(l10n.worldBookAddEntry))
              .dy;
          if (width >= 1200) {
            expect(tester.getCenter(find.text('2/3')).dy, closeTo(actionsY, 1));
          } else {
            expect(tester.getCenter(find.text('2/3')).dy, lessThan(actionsY));
          }
          expect(tester.takeException(), isNull);
          await screenshot(tester, '$platform-${locale.languageCode}-narrow');
        },
      );
    }
    testWidgets(
      '$platform moves entries down exactly one place and persists enabled state',
      (tester) async {
        final provider = await mount(tester, width: width);
        expect(find.text('2/3'), findsOneWidget);
        expect(find.byType(WorldBookPositionBadge), findsNWidgets(3));
        final positions = tester
            .widgetList<WorldBookPositionBadge>(
              find.byType(WorldBookPositionBadge),
            )
            .map((w) => w.position)
            .toSet();
        expect(positions, hasLength(3));
        final handles = find.byType(ReorderableDragStartListener);
        final first = tester.getCenter(handles.at(0));
        final second = tester.getCenter(handles.at(1));
        final gesture = await tester.startGesture(first);
        await tester.pump();
        final distance = second.dy - first.dy + 20;
        for (double dy = 8; dy <= distance; dy += 8) {
          await gesture.moveTo(first + Offset(0, dy));
          await tester.pump(const Duration(milliseconds: 30));
        }
        await tester.pump(const Duration(milliseconds: 300));
        await gesture.up();
        await tester.pumpAndSettle();
        await reloadBooks(tester, provider);
        expect(provider.books.single.entries.map((e) => e.id), [
          'beta',
          'alpha',
          'gamma',
        ]);
        await tester.tap(find.byType(IosSwitch).first);
        await tester.pump();
        await reloadBooks(tester, provider);
        expect(find.text('1/3'), findsOneWidget);
        expect(provider.books.single.entries.first.enabled, isFalse);
        expect(provider.books.single.entries.map((e) => e.id), [
          'beta',
          'alpha',
          'gamma',
        ]);
        expect(tester.takeException(), isNull);
      },
    );

    for (final brightness in Brightness.values) {
      testWidgets(
        '$platform ${brightness.name} editor saves timing values without layout errors',
        (tester) async {
          final provider = await mount(
            tester,
            width: width,
            brightness: brightness,
          );
          await screenshot(tester, '$platform-${brightness.name}-list');
          await tester.tap(find.text('Alpha'));
          await tester.pumpAndSettle();
          final position = find.text('Injection position');
          await tester.ensureVisible(position);
          expect(
            tester.renderObject<RenderParagraph>(position).didExceedMaxLines,
            isFalse,
          );
          await tester.tap(position);
          await tester.pumpAndSettle();
          expect(
            find.text('After system prompt').hitTestable(),
            findsOneWidget,
          );
          await tester.tap(find.text('After system prompt').hitTestable());
          await tester.pumpAndSettle();
          final timed = find.byType(WorldBookTimedEffectsFields);
          await tester.ensureVisible(timed);
          await tester.pumpAndSettle();
          for (final pair in [
            ('Sticky (messages)', '5'),
            ('Cooldown (messages)', '4'),
            ('Delay (messages)', '3'),
          ]) {
            final field = find.descendant(
              of: find.byWidgetPredicate(
                (w) => w is IosFormTextField && w.label == pair.$1,
              ),
              matching: find.byType(TextField),
            );
            await tester.ensureVisible(field);
            await tester.enterText(field, pair.$2);
          }
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          await screenshot(tester, '$platform-${brightness.name}-editor');
          await tester.tap(find.text('Save').last);
          await tester.pumpAndSettle();
          await reloadBooks(tester, provider);
          final entry = provider.books.single.entries.first;
          expect((entry.sticky, entry.cooldown, entry.delay), (5, 4, 3));
          expect(entry.position, WorldBookInjectionPosition.afterSystemPrompt);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
