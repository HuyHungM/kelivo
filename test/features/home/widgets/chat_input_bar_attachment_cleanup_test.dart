import "../../../support/business_test_harness.dart";
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/core/database/composer_draft_store.dart';
import 'package:Kelivo/core/models/chat_input_data.dart';
import 'package:Kelivo/core/models/composer_draft.dart';
import 'package:Kelivo/core/models/quote_ref.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/chat/controllers/quote_editing_controller.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/icons/lucide_adapter.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/utils/image_compressor.dart';
import 'package:Kelivo/utils/sandbox_path_resolver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:irondash_message_channel/irondash_message_channel.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:path/path.dart' as p;
import '../../../support/home_page_test_app.dart'
    show finishHomeIo, pumpHomeUntil;
import '../../../support/native_message_input_harness.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages, implementation_imports
import 'package:super_native_extensions/src/native/context.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.path);

  final String path;
  Completer<void>? appDataGate;
  Completer<void>? cacheGate;
  int startedAppDataRequests = 0;
  int completedAppDataRequests = 0;

  Future<String> _getAppDataPath() async {
    startedAppDataRequests++;
    await appDataGate?.future;
    completedAppDataRequests++;
    return path;
  }

  @override
  Future<String?> getApplicationDocumentsPath() => _getAppDataPath();

  @override
  Future<String?> getApplicationSupportPath() => _getAppDataPath();

  @override
  Future<String?> getApplicationCachePath() async {
    await cacheGate?.future;
    return '$path/cache';
  }

  @override
  Future<String?> getTemporaryPath() async => '$path/tmp';
}

class _DeletionObservedFile extends Fake implements File {
  _DeletionObservedFile(this.delegate, this.deleted);

  final File delegate;
  final Completer<String> deleted;

  @override
  String get path => delegate.path;

  @override
  Future<File> create({bool recursive = false, bool exclusive = false}) async {
    await delegate.create(recursive: recursive, exclusive: exclusive);
    return this;
  }

  @override
  Future<File> writeAsString(
    String contents, {
    Encoding encoding = utf8,
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    await delegate.writeAsString(
      contents,
      encoding: encoding,
      mode: mode,
      flush: flush,
    );
    return this;
  }

  @override
  Future<bool> exists() => delegate.exists();

  @override
  Future<File> delete({bool recursive = false}) async {
    await delegate.delete(recursive: recursive);
    if (!deleted.isCompleted) deleted.complete(path);
    return this;
  }
}

const _config = ImageCompressConfig(
  enabled: true,
  quality: 80,
  maxLongEdge: 1024,
  includeTransparent: false,
);

void main() {
  late PathProviderPlatform previousPathProvider;
  late _FakePathProviderPlatform fakePathProvider;
  late Directory appSupportDir;
  late Directory userDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    previousPathProvider = PathProviderPlatform.instance;
    appSupportDir = await Directory.systemTemp.createTemp(
      'kelivo_input_cleanup_app_',
    );
    userDir = await Directory.systemTemp.createTemp(
      'kelivo_input_cleanup_user_',
    );
    fakePathProvider = _FakePathProviderPlatform(appSupportDir.path);
    PathProviderPlatform.instance = fakePathProvider;
  });

  tearDown(() async {
    PathProviderPlatform.instance = previousPathProvider;
    await _forceDelete(appSupportDir);
    await _forceDelete(userDir);
  });

  Future<File> writeUserImage(
    String name, {
    int byteCount = 256,
    Directory? parent,
  }) async {
    final dir = parent ?? userDir;
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(List<int>.filled(byteCount, 7), flush: true);
    return file;
  }

  Future<bool> fileExists(WidgetTester tester, File file) async {
    final result = await tester.runAsync(() => file.exists());
    return result ?? false;
  }

  Future<bool> pumpUntil(
    WidgetTester tester,
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final result = await tester.runAsync(() async {
      final deadline = DateTime.now().add(timeout);
      while (!condition() && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      return condition();
    });
    return result ?? false;
  }

  Widget buildHarness({
    required TextEditingController controller,
    required FocusNode focusNode,
    required Future<ChatInputSubmissionResult> Function(ChatInputData input)
    onSend,
    ChatInputBarController? mediaController,
    SettingsProvider? settings,
    bool hasQueuedInput = false,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(
          value: settings ?? SettingsProvider(createBusinessTestPreferences()),
        ),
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
          body: ChatInputBar(
            controller: controller,
            focusNode: focusNode,
            mediaController: mediaController,
            hasQueuedInput: hasQueuedInput,
            onSend: onSend,
          ),
        ),
      ),
    );
  }

  testWidgets('超过 5000 个字符的粘贴内容转为文本附件', (tester) async {
    final nativeClipboardContext = MockMessageChannelContext()
      ..registerMockMethodCallHandler('ClipboardReader', (_) {
        throw PlatformException(code: 'unavailable-in-widget-test');
      });
    setContextOverride(nativeClipboardContext);

    var clipboardText = '';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': clipboardText};
      }
      return null;
    });
    const clipboardFilesChannel = MethodChannel('app.clipboard');
    messenger.setMockMethodCallHandler(
      clipboardFilesChannel,
      (_) async => null,
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(clipboardFilesChannel, null);
    });

    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();
    ChatInputData? submitted;
    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (input) async {
          submitted = input;
          return ChatInputSubmissionResult.rejected;
        },
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    clipboardText = List.filled(5000, 'a').join();
    await _invokePasteShortcut(tester, focusNode);
    expect(
      await pumpUntil(tester, () => controller.text == clipboardText),
      isTrue,
    );
    expect(mediaController.snapshotInput(controller.text).documents, isEmpty);

    controller.text = 'keep';
    final firstLongPaste = List.filled(5001, 'b').join();
    final secondLongPaste = List.filled(5001, 'c').join();
    clipboardText = firstLongPaste;
    final firstWriteGate = Completer<void>();
    fakePathProvider.appDataGate = firstWriteGate;
    final startedRequestsBeforePaste = fakePathProvider.startedAppDataRequests;
    await _invokePasteShortcut(tester, focusNode);
    expect(
      fakePathProvider.startedAppDataRequests,
      greaterThan(startedRequestsBeforePaste),
    );

    fakePathProvider.appDataGate = null;
    clipboardText = secondLongPaste;
    await _invokePasteShortcut(tester, focusNode);
    expect(mediaController.hasUnreadyImages, isTrue);
    expect(mediaController.snapshotInput(controller.text).documents, isEmpty);

    await tester.tap(find.byIcon(Lucide.ArrowUp));
    await tester.pump();
    expect(submitted, isNull);

    firstWriteGate.complete();
    expect(
      await pumpUntil(
        tester,
        () =>
            mediaController.snapshotInput(controller.text).documents.length ==
            2,
      ),
      isTrue,
    );

    final input = mediaController.snapshotInput(controller.text);
    final firstAttachment = input.documents[0];
    final secondAttachment = input.documents[1];
    expect(controller.text, 'keep');
    final pastedFileName = RegExp(r'^pasted_\d+(?:\(\d+\))?\.txt$');
    expect(firstAttachment.fileName, matches(pastedFileName));
    expect(secondAttachment.fileName, matches(pastedFileName));
    expect(firstAttachment.path, isNot(secondAttachment.path));
    expect(firstAttachment.mime, 'text/plain');
    expect(secondAttachment.mime, 'text/plain');
    expect(
      await tester.runAsync(() => File(firstAttachment.path).readAsString()),
      firstLongPaste,
    );
    expect(
      await tester.runAsync(() => File(secondAttachment.path).readAsString()),
      secondLongPaste,
    );

    final uploadDir = Directory('${appSupportDir.path}/upload');
    final existingPaths = (await tester.runAsync(
      () => uploadDir.list().map((entry) => entry.path).toSet(),
    ))!;

    // These notifications are awaited inside runAsync, so create them in its
    // real async zone instead of queuing completion in the test's fake clock.
    final disposeGate = (await tester.runAsync(() async => Completer<void>()))!;
    final deleted = (await tester.runAsync(() async => Completer<String>()))!;
    fakePathProvider.appDataGate = disposeGate;
    final completedRequestsBeforeDispose =
        fakePathProvider.completedAppDataRequests;
    clipboardText = List.filled(5001, 'd').join();
    final filesystemZone = Zone.current;
    String? discardedPath;
    await IOOverrides.runZoned(
      () async {
        await _invokePasteShortcut(tester, focusNode);
        expect(mediaController.hasUnreadyImages, isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        discardedPath = await tester.runAsync(() async {
          disposeGate.complete();
          // A path lookup is followed by file creation, a flushed write and
          // cleanup. Wait for the real deletion instead of guessing its time.
          return deleted.future.timeout(const Duration(seconds: 10));
        });
      },
      createFile: (path) {
        final file = filesystemZone.run(() => File(path));
        if (p.equals(p.dirname(path), uploadDir.path) &&
            p.basename(path).startsWith('pasted_') &&
            !existingPaths.contains(path)) {
          return _DeletionObservedFile(file, deleted);
        }
        return file;
      },
    );
    expect(discardedPath, isNotNull);
    expect(existingPaths, isNot(contains(discardedPath)));
    expect(
      fakePathProvider.completedAppDataRequests,
      greaterThan(completedRequestsBeforeDispose),
    );
    // Pump the continuation that removes a file written after disposal; a
    // fixed real-clock delay does not drain the widget test's fake-clock work.
    Set<String>? remainingPaths;
    for (var attempt = 0; attempt < 400; attempt++) {
      await tester.pump();
      remainingPaths = await tester.runAsync(
        () => uploadDir.list().map((entry) => entry.path).toSet(),
      );
      if (setEquals(remainingPaths, existingPaths)) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(remainingPaths, existingPaths);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('关闭超长粘贴转文件后保持为输入文本', (tester) async {
    final nativeClipboardContext = MockMessageChannelContext()
      ..registerMockMethodCallHandler('ClipboardReader', (_) {
        throw PlatformException(code: 'unavailable-in-widget-test');
      });
    setContextOverride(nativeClipboardContext);

    var clipboardText = '';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': clipboardText};
      }
      return null;
    });
    const clipboardFilesChannel = MethodChannel('app.clipboard');
    messenger.setMockMethodCallHandler(
      clipboardFilesChannel,
      (_) async => null,
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(clipboardFilesChannel, null);
    });

    final settings = SettingsProvider(createBusinessTestPreferences());
    addTearDown(settings.dispose);
    await settings.loaded;
    await settings.setLongPasteAsFile(false);

    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();
    Widget composer({required bool queued}) => buildHarness(
      controller: controller,
      focusNode: focusNode,
      mediaController: mediaController,
      settings: settings,
      hasQueuedInput: queued,
      onSend: (_) async => ChatInputSubmissionResult.rejected,
    );
    await tester.pumpWidget(composer(queued: true));
    clipboardText = 'queued draft must be read-only';
    await _invokePasteShortcut(tester, focusNode);
    await tester.pumpAndSettle();
    expect(controller.text, isEmpty);
    await tester.pumpWidget(composer(queued: false));
    await tester.tap(find.byType(TextField));
    await tester.pump();

    clipboardText = List.filled(5001, 'a').join();
    await _invokePasteShortcut(tester, focusNode);
    expect(
      await pumpUntil(tester, () => controller.text == clipboardText),
      isTrue,
    );
    expect(mediaController.snapshotInput(controller.text).documents, isEmpty);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('自定义阈值决定是否将粘贴转为文本附件', (tester) async {
    final nativeClipboardContext = MockMessageChannelContext()
      ..registerMockMethodCallHandler('ClipboardReader', (_) {
        throw PlatformException(code: 'unavailable-in-widget-test');
      });
    setContextOverride(nativeClipboardContext);

    var clipboardText = '';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': clipboardText};
      }
      return null;
    });
    const clipboardFilesChannel = MethodChannel('app.clipboard');
    messenger.setMockMethodCallHandler(
      clipboardFilesChannel,
      (_) async => null,
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(clipboardFilesChannel, null);
    });

    final settings = SettingsProvider(createBusinessTestPreferences());
    addTearDown(settings.dispose);
    await settings.loaded;
    await settings.setLongPasteAsFileThreshold(100);

    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();
    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        settings: settings,
        onSend: (_) async => ChatInputSubmissionResult.rejected,
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    clipboardText = List.filled(100, 'a').join();
    await _invokePasteShortcut(
      tester,
      focusNode,
      modifier: LogicalKeyboardKey.metaLeft,
    );
    expect(
      await pumpUntil(tester, () => controller.text == clipboardText),
      isTrue,
    );
    expect(mediaController.snapshotInput(controller.text).documents, isEmpty);

    controller.text = '';
    clipboardText = List.filled(101, 'b').join();
    await _invokePasteShortcut(tester, focusNode);
    expect(
      await pumpUntil(
        tester,
        () =>
            controller.text.isEmpty &&
            mediaController.snapshotInput(controller.text).documents.length ==
                1,
      ),
      isTrue,
    );
    expect(
      await tester.runAsync(
        () => File(
          mediaController.snapshotInput(controller.text).documents.single.path,
        ).readAsString(),
      ),
      clipboardText,
    );

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('输入法图片落盘期间阻止发送并在取消时清理缓存', (tester) async {
    final controller = TextEditingController(text: 'send with image');
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();
    ChatInputData? submitted;
    Completer<ChatInputSubmissionResult>? submissionGate;
    final bytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );

    final cacheGate = Completer<void>();
    fakePathProvider.cacheGate = cacheGate;
    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (input) async {
          submitted = input;
          final gate = submissionGate;
          if (gate != null) return await gate.future;
          return ChatInputSubmissionResult.rejected;
        },
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    final beforePaste = mediaController.draftMediaIdentity;

    await tester.runAsync(() async {
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .insertContent(
            KeyboardInsertedContent(
              mimeType: 'image/png',
              uri: 'content://com.google.android.inputmethod.latin/image.png',
              data: bytes,
            ),
          );
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    expect(mediaController.hasUnreadyImages, isTrue);
    expect(mediaController.snapshotInput('').imagePaths, isEmpty);
    expect(mediaController.draftMediaIdentity, isNot(equals(beforePaste)));
    await tester.tap(find.byIcon(Lucide.ArrowUp));
    await tester.pump();
    expect(submitted, isNull);

    cacheGate.complete();
    fakePathProvider.cacheGate = null;
    expect(
      await pumpUntil(
        tester,
        () =>
            !mediaController.hasUnreadyImages &&
            mediaController.snapshotInput('').imagePaths.length == 1,
      ),
      isTrue,
    );
    final imagePath = mediaController.snapshotInput('').imagePaths.single;
    expect(imagePath, endsWith('.png'));
    expect(
      await tester.runAsync(() => File(imagePath).readAsBytes()),
      orderedEquals(bytes),
    );
    submissionGate = Completer<ChatInputSubmissionResult>();
    await tester.pump();
    await tester.tap(find.byIcon(Lucide.ArrowUp));
    await tester.pump();
    expect(submitted?.text, 'send with image');
    expect(submitted?.imagePaths, [imagePath]);
    expect(controller.text, isEmpty);
    // 提交的附件跟文本一样立刻离开输入框，不等发送 future 完成。
    expect(mediaController.snapshotInput('').imagePaths, isEmpty);

    controller.text = 'send with image';
    final source = File('${userDir.path}/late.txt')
      ..writeAsStringSync('late attachment');
    final lateDocument = DocumentAttachment(
      path: source.path,
      fileName: 'late.txt',
      mime: 'text/plain',
    );
    await tester.runAsync(() async {
      mediaController.addFiles([lateDocument]);
      await mediaController.documentCache.read(lateDocument);
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .insertContent(
            KeyboardInsertedContent(
              mimeType: 'image/png',
              uri: 'content://com.google.android.inputmethod.latin/late.png',
              data: bytes,
            ),
          );
    });
    expect(
      await pumpUntil(
        tester,
        () =>
            !mediaController.hasUnreadyImages &&
            mediaController.snapshotInput('').imagePaths.length == 1,
      ),
      isTrue,
    );
    final lateImagePath = mediaController.snapshotInput('').imagePaths.single;
    expect(lateImagePath, isNot(imagePath));
    await pumpHomeUntil(
      tester,
      () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
    );
    submissionGate.complete(ChatInputSubmissionResult.sent);
    submissionGate = null;
    await tester.pumpAndSettle();
    expect(controller.text, 'send with image');
    expect(mediaController.snapshotInput('').imagePaths, [lateImagePath]);
    expect(mediaController.snapshotInput('').documents, [lateDocument]);

    submissionGate = Completer<ChatInputSubmissionResult>();
    await tester.tap(find.byIcon(Lucide.ArrowUp));
    await tester.pump();
    expect(mediaController.snapshotInput('').imagePaths, isEmpty);
    expect(mediaController.snapshotInput('').documents, isEmpty);
    controller.value = const TextEditingValue(
      text: '下一条',
      selection: TextSelection.collapsed(offset: 3),
      composing: TextRange(start: 0, end: 2),
    );
    submissionGate.complete(ChatInputSubmissionResult.rejected);
    submissionGate = null;
    await tester.pumpAndSettle();
    expect(controller.text, 'send with image下一条');
    expect(controller.selection, const TextSelection.collapsed(offset: 18));
    expect(controller.value.composing, const TextRange(start: 15, end: 17));
    // 被拒绝的发送会把附件放回输入框。
    expect(mediaController.snapshotInput('').imagePaths, [lateImagePath]);
    expect(mediaController.snapshotInput('').documents, [lateDocument]);

    await pumpHomeUntil(
      tester,
      () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
    );
    controller.text = 'discarded';
    submissionGate = Completer<ChatInputSubmissionResult>();
    // Restoring the rejected document runs its asynchronous file check again.
    final send = find.ancestor(
      of: find.byIcon(Lucide.ArrowUp),
      matching: find.byType(InkWell),
    );
    await pumpHomeUntil(
      tester,
      () => tester.widget<InkWell>(send).onTap != null,
    );
    await tester.tap(find.byIcon(Lucide.ArrowUp));
    await tester.pump();
    expect(submitted?.text, 'discarded');
    expect(submitted?.imagePaths, [lateImagePath]);
    expect(await fileExists(tester, File(lateImagePath)), isTrue);
    expect(mediaController.snapshotInput('').imagePaths, isEmpty);
    mediaController.clearDraft();
    controller.value = const TextEditingValue(
      text: 'replacement',
      selection: TextSelection.collapsed(offset: 4),
    );
    submissionGate.complete(ChatInputSubmissionResult.rejected);
    submissionGate = null;
    await tester.pumpAndSettle();
    expect(controller.text, 'replacement');
    expect(controller.selection, const TextSelection.collapsed(offset: 4));
    await pumpHomeUntil(tester, () => !File(lateImagePath).existsSync());
    expect(await fileExists(tester, File(imagePath)), isTrue);
    expect(source.readAsStringSync(), 'late attachment');

    final cacheDir = Directory('${appSupportDir.path}/cache');
    await tester.runAsync(() => cacheDir.create(recursive: true));
    final cancelledCompressionGate = Completer<void>();
    fakePathProvider.appDataGate = cancelledCompressionGate;
    await tester.runAsync(() async {
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .insertContent(
            KeyboardInsertedContent(
              mimeType: 'image/png',
              uri:
                  'content://com.google.android.inputmethod.latin/cancelled.png',
              data: Uint8List.fromList(const [0x89, 0x50, 0x4e, 0x47]),
            ),
          );
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    final cancelledSource = await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 10));
      while (DateTime.now().isBefore(deadline)) {
        final files = await cacheDir.list().toList();
        for (final file in files.whereType<File>()) {
          if (file.path
              .split(Platform.pathSeparator)
              .last
              .startsWith('paste_')) {
            return file;
          }
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      return null;
    });
    expect(cancelledSource, isNotNull);
    expect(mediaController.hasUnreadyImages, isTrue);

    mediaController.clearDraft();
    cancelledCompressionGate.complete();
    fakePathProvider.appDataGate = null;
    expect(
      await pumpUntil(tester, () => !cancelledSource!.existsSync()),
      isTrue,
    );

    final cachedFiles = await tester.runAsync(
      () async => await cacheDir.exists() ? await cacheDir.list().toList() : [],
    );
    expect(mediaController.hasUnreadyImages, isFalse);
    expect(mediaController.snapshotInput('').imagePaths, isEmpty);
    expect(cachedFiles, isEmpty);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets(
    'hidden rejection merges an accepted paste into the same document',
    (tester) async {
      final native = NativeMessageInputHarness(tester);
      addTearDown(native.dispose);
      final clipboard = Completer<Map<String, String>>();
      final requested = Completer<void>();
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method != 'Clipboard.getData') return null;
        requested.complete();
        return clipboard.future;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final text = QuoteEditingController(
        text: 'first',
        nativeInputEnabled: true,
      );
      final media = ChatInputBarController()..draftOwnerId = 'temporary';
      final focus = FocusNode();
      addTearDown(text.dispose);
      addTearDown(focus.dispose);
      final gate = Completer<ChatInputSubmissionResult>();
      final sends = <ChatInputData>[];
      Future<void> mount() => tester.pumpWidget(
        buildHarness(
          controller: text,
          focusNode: focus,
          mediaController: media,
          onSend: (input) {
            sends.add(input);
            return gate.future;
          },
        ),
      );
      final quote = QuoteRef(
        id: 'q',
        messageId: 'm',
        start: 0,
        end: 1,
        text: 'M',
        model: null,
        createdAt: DateTime.utc(2026),
      );
      await mount();
      await tester.pump();
      await tester.tap(find.byIcon(Lucide.ArrowUp));
      await tester.pump();
      expect(sends.single.text, 'first');
      expect(text.text, isEmpty);
      text.insertQuote(quote);
      focus.requestFocus();
      await tester.pump();
      await tester.pump();
      final paste = text.performCommand('paste');
      await finishHomeIo(tester, requested.future);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(media.isAttached, isFalse);
      clipboard.complete({'text': 'PASTE'});
      await finishHomeIo(tester, paste);
      expect(text.text, '${quotePlaceholder}PASTE');
      expect(text.quotes, [quote]);
      expect(text.selection, const TextSelection.collapsed(offset: 6));
      gate.complete(ChatInputSubmissionResult.rejected);
      await tester.pump();
      await mount();
      await tester.pumpAndSettle();
      expect(text.text, 'first${quotePlaceholder}PASTE');
      expect(text.quotes, [quote]);
      expect(text.selection, const TextSelection.collapsed(offset: 11));
      expect(sends, hasLength(1));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpWidget(const SizedBox.shrink());
      await finishHomeIo(tester, text.retireInput());
      expect(tester.takeException(), isNull);
    },
  );

  for (final scenario in [
    'restore',
    'restore while hidden',
    'restore after failed overwrite',
    'clear during failed overwrite',
    'restore across second detach',
    'clear',
    'clear after remount',
    'clear while hidden',
    'clear after hidden rejection',
    'changed owner',
    'changed editor',
    'changed editor clears',
    'live reference',
    'detached reference',
    'other draft',
    'reused pending',
    'reused sent',
    'reused queued',
    'reused after hidden clear sent',
    'reused after hidden clear queued',
    'sent',
    'queued',
  ]) {
    testWidgets('temporary submission across detach: $scenario', (
      tester,
    ) async {
      var text = TextEditingController.fromValue(
        const TextEditingValue(
          text: 'first',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      final focus = FocusNode();
      final media = ChatInputBarController()..draftOwnerId = 'temporary';
      addTearDown(text.dispose);
      addTearDown(focus.dispose);
      final locked = scenario.endsWith('failed overwrite');
      if (scenario == 'other draft' || locked) {
        final harness = await createBusinessTestHarness();
        final store = ComposerDraftStore(
          harness.database,
          directory: () async => Directory('${appSupportDir.path}/drafts'),
        );
        addTearDown(store.dispose);
        await finishHomeIo(tester, store.load('other').then((_) {}));
        media.draftStore = store;
        expect(media.capture().persistent, isFalse);
      }
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
      );
      final source = File('${userDir.path}/first.png')..writeAsBytesSync(bytes);
      final lateImage = File('${userDir.path}/late.png')
        ..writeAsBytesSync(bytes);
      final reused = scenario.startsWith('reused');
      final delayedCleanup = scenario.startsWith('reused after hidden clear');
      final referenced =
          reused || scenario.endsWith('reference') || scenario == 'other draft';
      final disposable = File('${userDir.path}/discard.png')
        ..writeAsBytesSync(bytes);
      final gate = Completer<ChatInputSubmissionResult>();
      final nextGate = Completer<ChatInputSubmissionResult>();
      final sends = <ChatInputData>[];
      Future<void> mount() => tester.pumpWidget(
        buildHarness(
          controller: text,
          focusNode: focus,
          mediaController: media,
          onSend: (input) {
            sends.add(input);
            return sends.length == 1 ? gate.future : nextGate.future;
          },
        ),
      );
      await mount();
      await tester.runAsync(
        () async => media.enqueueImages([
          source.path,
          if (referenced) disposable.path,
        ], _config),
      );
      await pumpHomeUntil(
        tester,
        () =>
            !media.hasUnreadyImages &&
            PaintingBinding.instance.imageCache.pendingImageCount == 0,
      );
      final original = media.snapshotDraft(text.text).images.first;
      final owned = File(original.path);
      expect(owned.existsSync(), isTrue);
      expect(p.equals(owned.path, source.path), isFalse);
      await tester.tap(find.byIcon(Lucide.ArrowUp));
      await tester.pump();
      expect(sends.single.imagePaths.first, owned.path);
      if (referenced) expect(sends.single.imagePaths.last, isNot(owned.path));
      expect(text.text, isEmpty);
      expect(text.selection, const TextSelection.collapsed(offset: 0));
      final restore = scenario.startsWith('restore');
      if (scenario == 'clear' ||
          (referenced && !delayedCleanup) ||
          scenario == 'sent' ||
          scenario == 'queued') {
        media.clearDraft();
      }
      await tester.pumpWidget(const SizedBox.shrink());
      expect(media.isAttached, isFalse);
      final directoryGate = Completer<void>();
      if (delayedCleanup) {
        gate.complete(ChatInputSubmissionResult.rejected);
        await tester.pump();
        final beforeClear = fakePathProvider.startedAppDataRequests;
        fakePathProvider.appDataGate = directoryGate;
        media.clearDraft();
        await tester.pump();
        expect(
          fakePathProvider.startedAppDataRequests,
          greaterThan(beforeClear),
        );
        fakePathProvider.appDataGate = null;
      }
      if (scenario == 'clear while hidden') media.clearDraft();
      if (scenario == 'changed owner') media.draftOwnerId = 'replacement';
      if (scenario.startsWith('changed editor')) {
        text = TextEditingController();
        addTearDown(text.dispose);
      }
      final hidden =
          scenario == 'restore while hidden' ||
          scenario == 'clear after hidden rejection';
      if (!hidden) {
        await mount();
        if (scenario == 'clear after remount' ||
            scenario == 'changed editor clears') {
          media.clearDraft();
        }
        text.value = const TextEditingValue(
          text: 'next',
          selection: TextSelection.collapsed(offset: 3),
        );
        media.addImages([lateImage.path]);
        if (scenario.endsWith('reference') || reused) {
          media.addImages([owned.path]);
        }
        await tester.pump();
        await pumpHomeUntil(
          tester,
          () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
        );
        if (scenario == 'detached reference') {
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
      if (scenario == 'other draft') {
        media.draftStore!.setInput(
          'other',
          ComposerDraftInput(images: [DraftImage(path: owned.path)]),
        );
      }
      if (reused) {
        await tester.tap(find.byIcon(Lucide.ArrowUp));
        await tester.pump();
        expect(sends, hasLength(2));
        expect(sends.last.imagePaths, [lateImage.path, owned.path]);
        if (scenario != 'reused pending') {
          nextGate.complete(
            scenario.endsWith('sent')
                ? ChatInputSubmissionResult.sent
                : ChatInputSubmissionResult.queued,
          );
          await tester.pump();
        }
        text.value = const TextEditingValue(
          text: 'newer',
          selection: TextSelection.collapsed(offset: 3),
        );
      }
      expect(owned.existsSync(), isTrue);
      final acceptedBytes = owned.readAsBytesSync();
      final overwriteGate = Completer<void>();
      Future<void>? overwrite;
      if (locked) {
        final started = Completer<void>();
        overwrite = expectLater(
          media.draftStore!.overwrite<void>(() async {
            started.complete();
            await overwriteGate.future;
            throw StateError('restore failed');
          }),
          throwsStateError,
        );
        await finishHomeIo(tester, started.future);
        await mount();
        expect(media.restoringDraft, isTrue);
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).readOnly,
          isTrue,
        );
      }
      final requests = fakePathProvider.startedAppDataRequests;
      if (delayedCleanup) {
        expect(File(sends.first.imagePaths.last).existsSync(), isTrue);
        directoryGate.complete();
      } else {
        gate.complete(switch (scenario) {
          'sent' => ChatInputSubmissionResult.sent,
          'queued' => ChatInputSubmissionResult.queued,
          _ => ChatInputSubmissionResult.rejected,
        });
      }
      await tester.pump();
      if (locked) {
        expect(text.text, 'next');
        expect(media.snapshotInput(text.text).imagePaths, [lateImage.path]);
        if (!restore) media.clearDraft();
        overwriteGate.complete();
        await finishHomeIo(tester, overwrite!);
        expect(text.text, restore ? 'firstnext' : '');
        await mount();
        expect(media.restoringDraft, isFalse);
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).readOnly,
          isFalse,
        );
      }
      if (scenario == 'changed editor clears') {
        expect(
          fakePathProvider.startedAppDataRequests,
          requests,
          reason: 'A new editor cannot request cleanup for the old one',
        );
      }
      if (scenario == 'clear after hidden rejection') media.clearDraft();
      if (scenario.startsWith('clear') || referenced) {
        await pumpHomeUntil(
          tester,
          () => !File(sends.first.imagePaths.last).existsSync(),
        );
      }
      if (!nextGate.isCompleted && reused) {
        expect(owned.existsSync(), isTrue);
        nextGate.complete(ChatInputSubmissionResult.sent);
        await tester.pump();
      }
      if (!media.isAttached) await mount();
      await pumpHomeUntil(
        tester,
        () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
      );
      expect(owned.existsSync(), !scenario.startsWith('clear'));
      if (reused) expect(owned.readAsBytesSync(), acceptedBytes);
      if (scenario == 'other draft') {
        await finishHomeIo(tester, media.draftStore!.flush());
        expect(
          File(
            media.draftStore!.peek('other')!.active.images.single.path,
          ).readAsBytesSync(),
          source.readAsBytesSync(),
        );
      }
      final (expected, offset) = switch (scenario) {
        'restore while hidden' => ('first', 2),
        'clear after hidden rejection' ||
        'clear during failed overwrite' => ('', 0),
        _ when restore => ('firstnext', 8),
        _ => (reused ? 'newer' : 'next', 3),
      };
      expect(text.text, expected);
      expect(text.selection, TextSelection.collapsed(offset: offset));
      final restored = media.snapshotDraft(text.text).images;
      if (restore) expect(restored.first.sameValue(original), isTrue);
      expect(restored.map((i) => p.normalize(i.path)), [
        if (restore) p.normalize(owned.path),
        if (!hidden && !reused && scenario != 'clear during failed overwrite')
          p.normalize(lateImage.path),
        if (scenario.endsWith('reference')) p.normalize(owned.path),
      ]);
      expect(sends, hasLength(reused ? 2 : 1));
      if (scenario == 'restore across second detach') {
        await tester.pumpWidget(const SizedBox.shrink());
        await mount();
        await pumpHomeUntil(
          tester,
          () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
        );
        expect(text.text, expected);
        expect(
          media.snapshotDraft(text.text).images.map((i) => p.normalize(i.path)),
          [p.normalize(owned.path), p.normalize(lateImage.path)],
        );
        expect(owned.readAsBytesSync(), acceptedBytes);
      }
      if (restore) {
        media.clearDraft();
        await pumpHomeUntil(tester, () => !owned.existsSync());
      }
      expect(source.existsSync(), isTrue);
      expect(lateImage.existsSync(), isTrue);
      expect(disposable.existsSync(), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('退出页面会清理排队中的应用临时图片', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();
    final gate = Completer<void>();
    fakePathProvider.appDataGate = gate;
    late List<File> sources;
    await tester.runAsync(() async {
      sources = [
        await writeUserImage('queued_temp_1.png'),
        await writeUserImage('queued_temp_2.png'),
        await writeUserImage('queued_temp_3.png'),
      ];
    });

    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (_) async => ChatInputSubmissionResult.rejected,
      ),
    );
    final startedRequestsBeforeEnqueue =
        fakePathProvider.startedAppDataRequests;
    await tester.runAsync(() async {
      mediaController.enqueueImages(
        sources.map((file) => file.path).toList(),
        _config,
        deleteSourcesAfterProcessing: true,
      );
    });
    expect(
      fakePathProvider.startedAppDataRequests - startedRequestsBeforeEnqueue,
      2,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    expect(await pumpUntil(tester, () => !sources[2].existsSync()), isTrue);

    final uploadDir = Directory('${appSupportDir.path}/upload');
    gate.complete();
    fakePathProvider.appDataGate = null;
    expect(
      await pumpUntil(
        tester,
        () =>
            sources.every((file) => !file.existsSync()) &&
            (!uploadDir.existsSync() || uploadDir.listSync().isEmpty),
      ),
      isTrue,
    );

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('发送后保留用户源文件，提交的是压缩副本', (tester) async {
    late File source;
    await tester.runAsync(() async {
      source = await writeUserImage('user_photo.png');
    });
    final product = File('${appSupportDir.path}/upload/user_photo.png');
    final controller = TextEditingController(text: 'with image');
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();
    ChatInputData? submitted;

    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (input) async {
          submitted = input;
          return ChatInputSubmissionResult.sent;
        },
      ),
    );

    await tester.runAsync(() async {
      mediaController.enqueueImages(
        [source.path],
        _config,
        deleteSourcesAfterProcessing: false,
      );
    });
    expect(
      await pumpUntil(tester, () => !mediaController.hasUnreadyImages),
      isTrue,
      reason: 'image processing did not finish in time',
    );
    await tester.pump();
    expect(await fileExists(tester, product), isTrue);
    await pumpHomeUntil(
      tester,
      () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
    );

    await tester.tap(find.byIcon(Lucide.ArrowUp));
    await tester.pumpAndSettle();

    expect(p.equals(submitted!.imagePaths.single, product.path), isTrue);
    expect(await fileExists(tester, source), isTrue);
    expect(PaintingBinding.instance.imageCache.pendingImageCount, 0);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets(
    'history image submits the picked bytes after a composer remount',
    (tester) async {
      final root = appSupportDir.path.replaceAll(Platform.pathSeparator, '/');
      SandboxPathResolver.debugSetDirs(docsDir: root);
      addTearDown(SandboxPathResolver.debugSetDirs);
      final picked = File('$root/external/images/picked.png');
      final managed = File('$root/images/picked.png');
      picked.parent.createSync(recursive: true);
      managed.parent.createSync(recursive: true);
      picked.writeAsStringSync('external');
      managed.writeAsStringSync('internal');
      final media = ChatInputBarController();
      final text = TextEditingController();
      final focus = FocusNode();
      addTearDown(text.dispose);
      addTearDown(focus.dispose);
      late ChatInputData sent;
      Future<void> mount() => tester.pumpWidget(
        buildHarness(
          controller: text,
          focusNode: focus,
          mediaController: media,
          onSend: (input) async {
            sent = input;
            return ChatInputSubmissionResult.sent;
          },
        ),
      );
      await mount();
      media.restoreInput(ChatInputData(text: '', imagePaths: [picked.path]));
      await tester.pumpWidget(const SizedBox.shrink());
      await mount();
      await pumpHomeUntil(
        tester,
        () => PaintingBinding.instance.imageCache.pendingImageCount == 0,
      );
      await tester.tap(find.byIcon(Lucide.ArrowUp));
      await tester.pumpAndSettle();
      expect(File(sent.imagePaths.single).readAsStringSync(), 'external');
      expect(picked.readAsStringSync(), 'external');
      expect(managed.readAsStringSync(), 'internal');
      const remote = 'https://example.invalid/images/picked.png';
      final missing = '$root/missing/images/picked.png';
      media.restoreDraft(
        ComposerDraftInput(
          images: [
            const DraftImage(path: remote, sourcePath: remote),
            DraftImage(path: missing, sourcePath: missing),
          ],
        ),
      );
      final restored = media.snapshotDraft('').images;
      expect(restored.first.path, remote);
      expect(restored.first.sourcePath, remote);
      expect(restored.last.path, missing);
      expect(restored.last.sourcePath, missing);
      expect(restored.last.failed, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('removing restored history images only changes the draft', (
    tester,
  ) async {
    late List<File> sources;
    await tester.runAsync(() async {
      sources = [
        await writeUserImage('history_first.png'),
        await writeUserImage('history_second.png'),
      ];
    });
    final controller = TextEditingController(text: 'history caption');
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();
    var submissions = 0;
    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (_) async {
          submissions++;
          return ChatInputSubmissionResult.sent;
        },
      ),
    );
    mediaController.restoreInput(
      ChatInputData(
        text: controller.text,
        imagePaths: sources.map((file) => file.path).toList(),
      ),
    );
    await tester.pump();

    ChatInputData? changedDraft;
    mediaController.onDraftChanged = () {
      changedDraft = mediaController.snapshotInput(controller.text);
    };
    for (var remaining = 1; remaining >= 0; remaining--) {
      await tester.tap(find.byKey(const ValueKey('chat-input-image-remove:0')));
      await tester.pumpAndSettle();
      expect(
        changedDraft!.imagePaths,
        sources
            .skip(2 - remaining)
            .map((f) => f.path.replaceAll(Platform.pathSeparator, '/')),
      );
      expect(controller.text, 'history caption');
      expect(submissions, 0);
      expect(tester.takeException(), isNull);
      for (final source in sources) {
        expect(await fileExists(tester, source), isTrue);
      }
    }

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('restoreInput 清空草稿后保留用户源文件', (tester) async {
    late File source;
    await tester.runAsync(() async {
      source = await writeUserImage('restore_user.png');
    });
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();

    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (_) async => ChatInputSubmissionResult.rejected,
      ),
    );

    await tester.runAsync(() async {
      mediaController.enqueueImages(
        [source.path],
        _config,
        deleteSourcesAfterProcessing: false,
      );
    });
    expect(
      await pumpUntil(tester, () => !mediaController.hasUnreadyImages),
      isTrue,
    );
    await tester.pump();

    await tester.runAsync(() async {
      mediaController.restoreInput(const ChatInputData(text: ''));
    });
    await tester.pump();

    expect(await fileExists(tester, source), isTrue);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('dispose 后保留用户源文件', (tester) async {
    late File source;
    await tester.runAsync(() async {
      source = await writeUserImage('dispose_user.png');
    });
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();

    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (_) async => ChatInputSubmissionResult.rejected,
      ),
    );

    await tester.runAsync(() async {
      mediaController.enqueueImages(
        [source.path],
        _config,
        deleteSourcesAfterProcessing: false,
      );
    });
    expect(
      await pumpUntil(tester, () => !mediaController.hasUnreadyImages),
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());

    expect(await fileExists(tester, source), isTrue);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('丢弃复用的已有上传时不删除该文件', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();

    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (_) async => ChatInputSubmissionResult.rejected,
      ),
    );

    late File source;
    await tester.runAsync(() async {
      source = await writeUserImage('reused_user.png');
      mediaController.enqueueImages(
        [source.path],
        _config,
        deleteSourcesAfterProcessing: false,
      );
    });
    expect(
      await pumpUntil(tester, () => !mediaController.hasUnreadyImages),
      isTrue,
      reason: 'image processing did not finish in time',
    );
    final stored = File(mediaController.snapshotInput('').imagePaths.single);
    expect(await fileExists(tester, stored), isTrue);
    mediaController.clearImages();

    // The same picture again resolves to the stored upload, which earlier
    // messages may still reference — discarding this draft must not delete it.
    await tester.runAsync(() async {
      mediaController.enqueueImages(
        [source.path],
        _config,
        deleteSourcesAfterProcessing: false,
      );
      mediaController.clearImages();
      await Future<void>.delayed(const Duration(seconds: 2));
    });

    expect(await fileExists(tester, stored), isTrue);
    expect(await fileExists(tester, source), isTrue);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('处理中丢弃只清理压缩副本，保留用户源文件', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();

    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (_) async => ChatInputSubmissionResult.rejected,
      ),
    );

    late File source;
    final cleanupObserved = await tester.runAsync(() async {
      source = await writeUserImage(
        'inflight_user.png',
        byteCount: 8 * 1024 * 1024,
      );
      final uploadDir = Directory('${appSupportDir.path}/upload');
      await uploadDir.create(recursive: true);
      final product = File('${uploadDir.path}/inflight_user.png');
      var sawProductCreated = false;
      final productDeleted = Completer<void>();
      final subscription = uploadDir
          .watch(events: FileSystemEvent.create | FileSystemEvent.delete)
          .listen((event) {
            if (!p.equals(event.path, product.path)) return;
            if (event.type == FileSystemEvent.create) {
              sawProductCreated = true;
            } else if (event.type == FileSystemEvent.delete &&
                sawProductCreated &&
                !productDeleted.isCompleted) {
              productDeleted.complete();
            }
          });
      addTearDown(subscription.cancel);

      mediaController.enqueueImages(
        [source.path],
        _config,
        deleteSourcesAfterProcessing: false,
      );
      // Discard synchronously while the task is in flight.
      mediaController.clearImages();

      await productDeleted.future.timeout(const Duration(seconds: 10));
      return !await product.exists();
    });

    expect(
      cleanupObserved,
      isTrue,
      reason: 'discarded compressed copy was not cleaned up',
    );
    expect(await fileExists(tester, source), isTrue);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('应用自有临时源在处理完成后被删除', (tester) async {
    late File tempSource;
    await tester.runAsync(() async {
      tempSource = await writeUserImage('pasted_temp.png');
    });
    final product = File('${appSupportDir.path}/upload/pasted_temp.png');
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();

    await tester.pumpWidget(
      buildHarness(
        controller: controller,
        focusNode: focusNode,
        mediaController: mediaController,
        onSend: (_) async => ChatInputSubmissionResult.rejected,
      ),
    );

    await tester.runAsync(() async {
      mediaController.enqueueImages(
        [tempSource.path],
        _config,
        deleteSourcesAfterProcessing: true,
      );
    });
    expect(
      await pumpUntil(tester, () => !mediaController.hasUnreadyImages),
      isTrue,
    );

    expect(await fileExists(tester, tempSource), isFalse);
    expect(await fileExists(tester, product), isTrue);

    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('源文件删除失败会记录日志且保留源文件', (tester) async {
    final logs = <String>[];
    final previousDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) logs.add(message);
    };

    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();

    try {
      await tester.pumpWidget(
        buildHarness(
          controller: controller,
          focusNode: focusNode,
          mediaController: mediaController,
          onSend: (_) async => ChatInputSubmissionResult.rejected,
        ),
      );

      late File source;
      await tester.runAsync(() async {
        final readOnlyDir = Directory('${userDir.path}/readonly');
        await readOnlyDir.create(recursive: true);
        source = await writeUserImage('locked_temp.png', parent: readOnlyDir);
        await Process.run('chmod', ['0555', readOnlyDir.path]);

        mediaController.enqueueImages(
          [source.path],
          _config,
          deleteSourcesAfterProcessing: true,
        );
      });
      addTearDown(() async {
        await Process.run('chmod', ['-R', '0755', userDir.path]);
      });
      expect(
        await pumpUntil(tester, () => !mediaController.hasUnreadyImages),
        isTrue,
      );

      expect(
        logs.any((line) => line.contains('[ChatInputBar] Failed to delete')),
        isTrue,
        reason: 'deletion failure must be diagnosable via logs',
      );
      expect(await fileExists(tester, source), isTrue);
    } finally {
      debugPrint = previousDebugPrint;
    }

    controller.dispose();
    focusNode.dispose();
  }, skip: !(Platform.isMacOS || Platform.isLinux));

  testWidgets('压缩失败会记录日志且保留用户源文件', (tester) async {
    final logs = <String>[];
    final previousDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) logs.add(message);
    };

    final controller = TextEditingController();
    final focusNode = FocusNode();
    final mediaController = ChatInputBarController();

    try {
      await tester.pumpWidget(
        buildHarness(
          controller: controller,
          focusNode: focusNode,
          mediaController: mediaController,
          onSend: (_) async => ChatInputSubmissionResult.rejected,
        ),
      );

      late File source;
      await tester.runAsync(() async {
        // Block the upload directory with a plain file so compression cannot
        // persist the copy and must fail.
        await File('${appSupportDir.path}/upload').writeAsBytes(const [0]);
        source = await writeUserImage('failing_user.png');

        mediaController.enqueueImages(
          [source.path],
          _config,
          deleteSourcesAfterProcessing: false,
        );
      });
      expect(
        await pumpUntil(
          tester,
          () => logs.any((line) => line.contains('[ImageCompressor]')),
        ),
        isTrue,
        reason: 'compression failure must be diagnosable via logs',
      );

      expect(await fileExists(tester, source), isTrue);
    } finally {
      debugPrint = previousDebugPrint;
    }

    controller.dispose();
    focusNode.dispose();
  });
}

Future<void> _invokePasteShortcut(
  WidgetTester tester,
  FocusNode focusNode, {
  LogicalKeyboardKey modifier = LogicalKeyboardKey.controlLeft,
}) async {
  final focus = tester
      .widgetList<Focus>(
        find.ancestor(of: find.byType(TextField), matching: find.byType(Focus)),
      )
      .firstWhere((widget) => widget.onKeyEvent != null);
  await tester.sendKeyDownEvent(modifier);
  await tester.runAsync(() async {
    expect(
      focus.onKeyEvent!(
        focusNode,
        const KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.keyV,
          logicalKey: LogicalKeyboardKey.keyV,
          timeStamp: Duration.zero,
        ),
      ),
      KeyEventResult.handled,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });
  await tester.sendKeyUpEvent(modifier);
}

Future<void> _forceDelete(Directory dir) async {
  try {
    if (await dir.exists()) {
      await Process.run('chmod', ['-R', '0755', dir.path]);
      await dir.delete(recursive: true);
    }
  } catch (_) {}
}
