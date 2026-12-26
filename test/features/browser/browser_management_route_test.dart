import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Kelivo/features/browser/browser_management_route.dart';

void main() {
  const underlayKey = ValueKey('nativeBrowserBounds');

  for (final size in [const Size(390, 844), const Size(1280, 900)]) {
    testWidgets('Android management motion stays stationary at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final navigator = GlobalKey<NavigatorState>();
      late PageRoute<dynamic> underlay;
      late BuildContext browserContext;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          navigatorKey: navigator,
          home: Builder(
            builder: (context) {
              browserContext = context;
              underlay = ModalRoute.of(context)! as PageRoute<dynamic>;
              return const SizedBox.expand(key: underlayKey);
            },
          ),
        ),
      );
      final route = browserManagementRoute<String>(
        context: browserContext,
        builder: (_) => const Scaffold(body: Text('Settings')),
      );
      expect(route, isA<BrowserManagementRoute<String>>());
      final result = navigator.currentState!.push(route);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(route.animation!.value, inExclusiveRange(0, 1));
      expect(underlay.secondaryAnimation!.value, 0);
      expect(
        tester.getRect(find.byKey(underlayKey, skipOffstage: false)),
        Offset.zero & size,
      );
      await tester.pumpAndSettle();
      navigator.currentState!.pop('saved');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(route.animation!.value, inExclusiveRange(0, 1));
      expect(underlay.secondaryAnimation!.value, 0);
      await tester.pumpAndSettle();
      expect(await result, 'saved');
    });
  }
}
