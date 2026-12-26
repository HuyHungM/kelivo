import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:Kelivo/core/providers/mcp_provider.dart';

import 'package:Kelivo/features/chat/widgets/chat_tools_sheet.dart';
import 'package:Kelivo/features/mcp/widgets/mcp_server_avatar.dart';
import 'package:Kelivo/shared/widgets/ios_switch.dart';

import '../../../support/mcp_presentation_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    '50 servers are built lazily and the last row remains reachable',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final harness = await McpPresentationHarness.create(count: 50);
      await tester.pumpWidget(
        harness.app(
          Scaffold(body: ChatToolsSheet(assistantId: harness.assistantId)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(McpServerAvatar).evaluate().length, lessThan(25));
      final last = find.byKey(ChatToolsSheet.mcpServerKey('server-49'));
      expect(last, findsNothing);
      await tester.scrollUntilVisible(
        last,
        500,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(last, findsOneWidget);
      await tester.tap(
        find.descendant(of: last, matching: find.byType(IosSwitch)),
      );
      await tester.runAsync(harness.preferences.flushPendingWrites);
      expect(
        harness.assistants.getById(harness.assistantId)!.mcpServerIds,
        isNot(contains('server-49')),
      );
    },
  );

  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'tool groups follow settings order and keep server toggles at width $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final harness = (await tester.runAsync(
          () => McpPresentationHarness.create(count: 4),
        ))!;
        await tester.runAsync(() async {
          final development = await harness.mcp.createGroup(
            'Development group',
          );
          final search = await harness.mcp.createGroup('Search group');
          final offline = await harness.mcp.createGroup('Offline group');
          await harness.mcp.moveServersToGroup({'server-0'}, development);
          await harness.mcp.moveServersToGroup({'server-1'}, search);
          await harness.mcp.moveServersToGroup({'server-3'}, offline);
          await harness.mcp.reorderGroup(search, 0);
          // Settings collapse does not hide available tools in the chat picker.
          await harness.mcp.setGroupCollapsed(development, true);
        });
        harness.mcp.items[3] = harness.mcp.items[3].copyWith(
          name: 'Offline server',
        );
        harness.mcp.statuses['server-3'] = McpStatus.error;
        await tester.pumpWidget(
          harness.app(
            Scaffold(body: ChatToolsSheet(assistantId: harness.assistantId)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Offline group'), findsOneWidget);
        final order = [
          'Search group',
          'Brave Search',
          'Development group',
          'GitHub',
          'Offline group',
          'Offline server',
          'Other',
          'Filesystem',
        ];
        for (var index = 1; index < order.length; index++) {
          expect(
            tester.getTopLeft(find.text(order[index])).dy,
            greaterThan(tester.getTopLeft(find.text(order[index - 1])).dy),
          );
        }
        final row = find.byKey(ChatToolsSheet.mcpServerKey('server-0'));
        final avatar = find.descendant(
          of: row,
          matching: find.byType(McpServerAvatar),
        );
        final mark = find.descendant(
          of: avatar,
          matching: find.byType(SvgPicture),
        );
        expect(tester.getSize(mark), const Size.square(20));
        expect(tester.widget<McpServerAvatar>(avatar).showBackground, isFalse);
        expect(find.text('18/26'), findsNWidgets(4));
        final reconnect = find.byKey(const ValueKey('mcp-reconnect-server-3'));
        await tester.ensureVisible(reconnect);
        await tester.tap(reconnect);
        await tester.pumpAndSettle();
        expect(harness.mcp.statusFor('server-3'), McpStatus.connected);
        expect(
          harness.assistants.getById(harness.assistantId)!.mcpServerIds,
          contains('server-3'),
        );
        expect(reconnect, findsNothing);
        await tester.ensureVisible(row);
        await tester.tap(row);
        await tester.pump();
        for (var turn = 0; turn < 6; turn++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();
        final selected = harness.assistants
            .getById(harness.assistantId)!
            .mcpServerIds;
        expect(selected, isNot(contains('server-0')));
        expect(selected, contains('server-2'));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('tools sheet remains readable at 1.3 text scale in both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final harness = await McpPresentationHarness.create();
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        harness.app(
          Scaffold(body: ChatToolsSheet(assistantId: harness.assistantId)),
          brightness: brightness,
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('18/26'), findsNWidgets(3));
      expect(find.text('Manage'), findsNothing);
      expect(find.textContaining(' on'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
}
