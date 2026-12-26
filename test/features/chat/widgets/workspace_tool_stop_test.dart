import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:Kelivo/core/models/chat_message.dart';
import 'package:Kelivo/core/services/workspace/tool_run_registry.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'package:Kelivo/features/chat/widgets/workspace_tool_detail.dart';
import 'package:Kelivo/features/chat/widgets/workspace_tool_ui.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/snackbar.dart';

import '../../../support/fake_workspace_runtime.dart';

class _Runtime extends FakeWorkspaceRuntime {
  final calls = <String>[];
  final held = Completer<void>();

  @override
  Future<void> cancel(String id) async {
    calls.add(id);
    if (calls.length == 1) await held.future;
  }
}

void main() {
  for (final detail in [true, false]) {
    for (final dismissed in [true, false]) {
      testWidgets('failed stop detail=$detail dismissed=$dismissed', (
        tester,
      ) async {
        final runtime = _Runtime();
        final registry = ToolRunRegistry();
        addTearDown(registry.dispose);
        final run = detail
            ? registry.start(
                'slow',
                'shell',
                conversationId: 'c1',
                runtimeRunId: 'runtime-slow',
              )
            : ToolRun(
                toolCallId: 'slow',
                toolName: 'shell',
                runtimeRunId: 'runtime-slow',
                startedAt: DateTime.now().subtract(const Duration(seconds: 67)),
              );
        if (!detail) addTearDown(run.dispose);
        const part = WorkspaceToolPart(
          id: 'slow',
          toolName: 'shell',
          loading: true,
          arguments: {'command': 'hold'},
        );
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (_) => WorkspaceRuntimeProvider()..register(runtime),
              ),
              ChangeNotifierProvider.value(value: registry),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: AppSnackBarOverlay(
                child: Scaffold(
                  body: detail
                      ? WorkspaceToolDetailBody(
                          part: part,
                          message: ChatMessage(
                            id: 'message',
                            role: 'assistant',
                            conversationId: 'c1',
                            content: '',
                          ),
                        )
                      : WorkspaceStepBuilder(
                          part: part,
                          conversationId: 'c1',
                          run: run,
                          builder: (context, view) =>
                              WorkspaceStepTrailing(view: view),
                        ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final stop = detail
            ? find.text('Cancel')
            : find.byKey(WorkspaceStatusBadge.stopKey);
        expect(stop, findsOneWidget);
        await tester.tap(stop);
        expect(runtime.calls, ['runtime-slow']);
        if (dismissed) await tester.pumpWidget(const SizedBox.shrink());
        runtime.held.completeError(StateError('synthetic_stop_error'));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(AppSnackBarManager().activeToasts, hasLength(dismissed ? 0 : 1));
        if (!dismissed) {
          expect(
            AppSnackBarManager().activeToasts.single.notification.message,
            isNot(contains('synthetic_stop_error')),
          );
          expect(run.status, ToolRunStatus.running);
          await tester.pump(const Duration(seconds: 4));
          await tester.pump(const Duration(milliseconds: 500));
          await tester.tap(stop);
          expect(runtime.calls, ['runtime-slow', 'runtime-slow']);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }, variant: TargetPlatformVariant({TargetPlatform.android}));
    }
  }
}
