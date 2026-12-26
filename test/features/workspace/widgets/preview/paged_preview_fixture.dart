import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> unmountPagedPreview(WidgetTester tester, File file) async {
  await tester.pumpWidget(const SizedBox.shrink());
  // The reader closes after outstanding reads. Windows locks the file until then.
  for (var attempt = 0; ; attempt++) {
    try {
      file.deleteSync();
      return;
    } on FileSystemException catch (error) {
      if (!Platform.isWindows ||
          error.osError?.errorCode != 32 ||
          attempt >= 100) {
        rethrow;
      }
      await tester.runAsync(file.exists);
      await tester.pump();
    }
  }
}
