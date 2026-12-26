import 'dart:convert';
import 'dart:ui';

import 'package:Kelivo/core/models/chat_input_data.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/features/chat/widgets/tools_sheet_row.dart';
import 'package:Kelivo/features/home/widgets/chat_input_bar.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/custom_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

import '../test/support/business_test_harness.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('composer groups survive Android layout and input states', (
    tester,
  ) async {
    final results = <String, Object>{};
    final captureKey = GlobalKey();
    final draft = TextEditingController();
    final focus = FocusNode();
    var photos = 0;
    var sendAttempts = 0;

    Future<void> snapshot(String name) async {
      final boundary =
          captureKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = boundary.toImageSync(pixelRatio: 1);
      try {
        final bytes = (await image.toByteData(format: ImageByteFormat.png))!;
        results['$name.png'] = base64Encode(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        binding.reportData = {...?binding.reportData, ...results};
      } finally {
        image.dispose();
      }
    }

    Future<void> pump({
      required Size size,
      required Brightness brightness,
      double textScale = 1,
      bool disableAnimations = false,
      bool realKeyboard = false,
    }) async {
      if (realKeyboard) {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      } else {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
      }
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => SettingsProvider(createBusinessTestPreferences()),
            ),
            ChangeNotifierProvider(
              create: (_) => AssistantProvider(
                preferences: createBusinessTestPreferences(),
              ),
            ),
          ],
          child: RepaintBoundary(
            key: captureKey,
            child: MaterialApp(
              theme: ThemeData(
                platform: TargetPlatform.android,
                brightness: brightness,
              ),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(textScale),
                    disableAnimations: disableAnimations,
                  ),
                  child: Scaffold(
                    body: Align(
                      alignment: Alignment.bottomCenter,
                      child: ChatInputBar(
                        controller: draft,
                        focusNode: focus,
                        onSend: (_) async {
                          sendAttempts++;
                          return sendAttempts == 1
                              ? ChatInputSubmissionResult.rejected
                              : ChatInputSubmissionResult.sent;
                        },
                        onSelectModel: () {},
                        onOpenSearch: () {},
                        onConfigureReasoning: () {},
                        onOpenSkills: () {},
                        skillsActive: true,
                        onOpenBrowser: () {},
                        onPickCamera: () {},
                        onPickPhotos: () => photos++,
                        onUploadFiles: () {},
                        showQuickPhraseButton: true,
                        onQuickPhrase: () {},
                        onToggleLearningMode: () {},
                        onOpenWorldBook: () {},
                        onClearContext: () {},
                        showMiniMapButton: true,
                        onOpenMiniMap: () {},
                        showOcrButton: true,
                        onToggleOcr: () {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> open(String tooltip) async {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CustomBottomSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    Future<void> close() async {
      await tester.tap(find.byKey(CustomBottomSheet.closeButtonKey));
      await tester.pump(const Duration(milliseconds: 500));
    }

    addTearDown(() async {
      focus.dispose();
      draft.dispose();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    await pump(size: const Size(390, 844), brightness: Brightness.light);
    for (final tooltip in ['Select Model', 'Online Search', 'Attach', 'More']) {
      expect(find.byTooltip(tooltip), findsOneWidget);
    }
    expect(find.byTooltip('Camera'), findsNothing);
    expect(find.byTooltip('Open browser'), findsNothing);
    await open('Attach');
    await tester.tap(find.text('Photos'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(photos, 1);
    await open('More');
    await snapshot('portrait-light');
    await close();

    draft.text = 'Retry after rejection';
    tester
        .widget<TextField>(find.byType(TextField))
        .onChanged
        ?.call(draft.text);
    await tester.pump();
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(sendAttempts, 1);
    expect(draft.text, 'Retry after rejection');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(sendAttempts, 2);
    expect(draft.text, isEmpty);

    await pump(size: const Size(844, 390), brightness: Brightness.dark);
    await open('More');
    final rows = tester.widgetList<ToolsSheetRow>(find.byType(ToolsSheetRow));
    expect(rows, isNotEmpty);
    for (final row in rows) {
      expect(
        tester.getSize(find.byWidget(row)).height,
        greaterThanOrEqualTo(48),
      );
    }
    await snapshot('landscape-dark');
    await close();

    draft.text = 'Keep this draft';
    await pump(
      size: const Size(390, 844),
      brightness: Brightness.light,
      textScale: 1.3,
      disableAnimations: true,
      realKeyboard: true,
    );
    focus.requestFocus();
    await SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    var inset = 0.0;
    for (var attempt = 0; attempt < 50 && inset == 0; attempt++) {
      await tester.pump(const Duration(milliseconds: 100));
      inset = View.of(captureKey.currentContext!).viewInsets.bottom;
    }
    expect(draft.text, 'Keep this draft');
    await snapshot('large-text-keyboard');
    expect(inset, greaterThan(0), reason: 'Real Android IME must open');
    await open('More');
    await tester.ensureVisible(find.text('Image OCR'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CustomBottomSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close();
    expect(focus.hasFocus, isTrue);
    expect(draft.text, 'Keep this draft');
    focus.unfocus();
    await tester.pump(const Duration(seconds: 1));

    results['keyboardInsetPx'] = inset;
    results['photosCallbacks'] = photos;
    results['sendAttempts'] = sendAttempts;
    binding.reportData = results;
  }, timeout: const Timeout(Duration(minutes: 5)));
}
