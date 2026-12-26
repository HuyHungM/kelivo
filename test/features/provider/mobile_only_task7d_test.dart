import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Task 7d shared features have no direct desktop imports', () {
    const roots = [
      'lib/features/model',
      'lib/features/provider',
      'lib/features/media',
      'lib/features/stats',
    ];
    final offenders = <String>[];
    for (final root in roots) {
      for (final file
          in Directory(root)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))) {
        final source = file.readAsStringSync();
        if (source.contains('/desktop/') || source.contains('/desktop.')) {
          offenders.add(file.path);
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('Android OpenCode transport and mobile stats have no host branches', () {
    final network = File(
      'lib/core/services/network/provider_http_client.dart',
    ).readAsStringSync();
    expect(network, isNot(contains('defaultTargetPlatform')));

    final stats = File(
      'lib/features/stats/widgets/stats_range_picker.dart',
    ).readAsStringSync();
    expect(stats, isNot(contains('isDesktopWidth')));

    final video = File(
      'lib/features/media/widgets/creation_video_player.dart',
    ).readAsStringSync();
    expect(video, isNot(contains('Platform.isLinux')));
  });
}
