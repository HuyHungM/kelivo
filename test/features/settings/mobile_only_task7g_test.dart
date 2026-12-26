import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Task 7g active Dart sources have no desktop modules or layouts', () {
    const module = 'desktop';
    final offenders = <String>[];
    for (final root in ['lib', 'test', 'integration_test', 'tool']) {
      for (final file
          in Directory(root)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))) {
        final path = file.path.replaceAll('\\', '/');
        if (path.startsWith('lib/$module/') ||
            path.startsWith('test/$module/')) {
          offenders.add(path);
          continue;
        }
        final source = file.readAsStringSync();
        final deletedModuleDirective = RegExp(
          "(?:import|export|part)\\s+['\"][^'\"]*(?:/$module/|_${module}_layout\\.dart)[^'\"]*['\"]",
          multiLine: true,
        );
        if (deletedModuleDirective.hasMatch(source)) {
          offenders.add(path);
        }
      }
    }
    expect(offenders, isEmpty);
    expect(Directory('lib/$module').existsSync(), isFalse);
  });
}
