import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> drainPendingImages(WidgetTester tester) async {
  final cache = PaintingBinding.instance.imageCache;
  for (var i = 0; i < 200 && cache.pendingImageCount > 0; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(cache.pendingImageCount, 0);
  await tester.pumpAndSettle();
}
