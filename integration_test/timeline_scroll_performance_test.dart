import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:Kelivo/core/models/chat_message.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/providers/tts_provider.dart';
import 'package:Kelivo/core/providers/user_provider.dart';
import 'package:Kelivo/features/chat/widgets/chat_message_widget.dart';
import 'package:Kelivo/features/home/controllers/scroll_controller.dart'
    as scroll_ctrl;
import 'package:Kelivo/features/home/services/ask_user_interaction_service.dart';
import 'package:Kelivo/features/home/services/tool_approval_service.dart';
import 'package:Kelivo/features/home/widgets/message_list_view.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

import '../test/support/business_test_harness.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final tools in const [0, 12]) {
    testWidgets('profiles timeline scrolling with $tools tools per turn', (
      tester,
    ) async {
      final frames = <FrameTiming>[];
      void collect(List<FrameTiming> batch) => frames.addAll(batch);
      SchedulerBinding.instance.addTimingsCallback(collect);
      try {
        await tester.pumpWidget(_TimelineHost(toolsPerTurn: tools));
        await tester.pump(const Duration(seconds: 1));
        final host = tester.state<_TimelineHostState>(
          find.byType(_TimelineHost),
        );
        final position = host.scrollController.position;

        // Measure every row before collecting the animated scrolling frames.
        for (var i = 0; i <= 200; i++) {
          position.jumpTo(
            (position.maxScrollExtent * (i / 200)).clamp(
              0.0,
              position.maxScrollExtent,
            ),
          );
          await tester.pump();
        }
        position.jumpTo(0);
        await tester.pump(const Duration(seconds: 1));
        frames.clear();

        for (var pass = 0; pass < 4; pass++) {
          await position.animateTo(
            pass.isEven ? position.maxScrollExtent : 0,
            duration: const Duration(seconds: 2),
            curve: Curves.linear,
          );
        }
        await tester.pump(const Duration(milliseconds: 600));

        final name = 'rounds-40-tools-$tools';
        final summary = <String, Object>{
          'rounds': 40,
          'tools': tools,
          'frames': frames.length,
          'buildP90Us': _percentile(
            frames.map((frame) => frame.buildDuration.inMicroseconds),
            .9,
          ),
          'rasterP90Us': _percentile(
            frames.map((frame) => frame.rasterDuration.inMicroseconds),
            .9,
          ),
          'missed60Hz': frames
              .where(
                (frame) =>
                    frame.buildDuration.inMicroseconds > 16667 ||
                    frame.rasterDuration.inMicroseconds > 16667,
              )
              .length,
          'refreshRateHz':
              PlatformDispatcher.instance.views.first.display.refreshRate,
          'rssBytes': ProcessInfo.currentRss,
        };
        binding.reportData = {...?binding.reportData, name: summary};
        // ignore: avoid_print
        print('TIMELINE_SCROLL_DEVICE $name ${jsonEncode(summary)}');
        expect(frames, isNotEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      } finally {
        SchedulerBinding.instance.removeTimingsCallback(collect);
      }
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}

int _percentile(Iterable<int> input, double fraction) {
  final sorted = input.toList()..sort();
  return sorted.isEmpty ? 0 : sorted[((sorted.length - 1) * fraction).ceil()];
}

class _TimelineHost extends StatefulWidget {
  const _TimelineHost({required this.toolsPerTurn});

  final int toolsPerTurn;

  @override
  State<_TimelineHost> createState() => _TimelineHostState();
}

class _TimelineHostState extends State<_TimelineHost> {
  final scrollController = scroll_ctrl.ChatAutoFollowScrollController();
  late final scroll_ctrl.ChatScrollController scrollCtrl;
  final processingFilesMessageId = ValueNotifier<String?>(null);

  late final List<ChatMessage> messages = [
    for (var i = 0; i < 80; i++)
      ChatMessage(
        id: 'm-$i',
        role: i.isEven ? 'user' : 'assistant',
        content: i.isEven ? '用户提问 $i' : '好的，我来看看。',
        conversationId: 'c1',
      ),
  ];

  late final Map<String, List<ToolUIPart>> toolParts = {
    for (var i = 1; i < messages.length; i += 2)
      'm-$i': [
        for (var tool = 0; tool < widget.toolsPerTurn; tool++)
          ToolUIPart(
            id: 'tool-$i-$tool',
            toolName: 'read_file',
            arguments: {'path': 'lib/foo/bar_$tool.dart'},
            content: '工具返回的普通文本结果 $tool',
            loading: false,
          ),
      ],
  };

  @override
  void initState() {
    super.initState();
    scrollCtrl = scroll_ctrl.ChatScrollController(
      scrollController: scrollController,
      onStateChanged: () {},
      getAutoScrollEnabled: () => false,
      isGenerating: () => false,
    );
  }

  @override
  void dispose() {
    scrollCtrl.dispose();
    scrollController.dispose();
    processingFilesMessageId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(createBusinessTestPreferences()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              AssistantProvider(preferences: createBusinessTestPreferences()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              TtsProvider(preferences: createBusinessTestPreferences()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              UserProvider(preferences: createBusinessTestPreferences()),
        ),
        ChangeNotifierProvider(create: (_) => AskUserInteractionService()),
        ChangeNotifierProvider(create: (_) => ToolApprovalService()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MessageListView(
            scrollController: scrollController,
            listController: scrollCtrl.messageListController,
            messages: messages,
            byGroup: const {},
            versionSelections: const {},
            reasoning: const {},
            reasoningSegments: const {},
            contentSplits: const {},
            toolParts: toolParts,
            translations: const {},
            selecting: false,
            selectedItems: const {},
            dividerPadding: EdgeInsets.zero,
            processingFilesMessageId: processingFilesMessageId,
          ),
        ),
      ),
    );
  }
}
