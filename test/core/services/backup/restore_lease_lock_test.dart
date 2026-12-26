import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:Kelivo/core/services/backup/restore_lease_lock.dart';

void main() {
  group('RestoreLeaseLock', () {
    late Directory root;
    late File lockFile;

    setUp(() async {
      root = await Directory.systemTemp.createTemp(
        'kelivo_restore_lease_lock_test_',
      );
      lockFile = File(p.join(root.path, 'lease.lock'));
      await lockFile.create();
    });

    tearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });

    test(
      Platform.isWindows
          ? 'reacquires after a lock-holder process exits abruptly'
          : 'reacquires after a previous isolate left its descriptor open',
      () async {
        final leakedPath = lockFile.path;
        if (Platform.isWindows) {
          final helper = File(p.join(root.path, 'abandon.dart'));
          await helper.writeAsString('''
import 'dart:io';
import 'package:Kelivo/core/services/backup/restore_lease_lock.dart';
Future<void> main(List<String> args) async {
  final lease = await RestoreLeaseLock.tryAcquire(File(args.single));
  if (lease == null) throw StateError('No lock');
  exit(0);
}
''', flush: true);
          final result = await Process.run('dart', [
            '--packages=${p.absolute('.dart_tool', 'package_config.json')}',
            helper.path,
            leakedPath,
          ]).timeout(const Duration(seconds: 15));
          expect(result.exitCode, 0, reason: result.stderr.toString());
        } else {
          // Android engine recreation leaves the old isolate's descriptor open.
          final acquired = await Isolate.run(() async {
            final leaked = await RestoreLeaseLock.tryAcquire(File(leakedPath));
            return leaked != null;
          });
          expect(acquired, isTrue);
        }

        final lock = await RestoreLeaseLock.tryAcquire(lockFile);
        expect(
          lock,
          isNotNull,
          reason:
              'a descriptor-scoped lock would lock this process out of its '
              'own data until the process dies',
        );
        await lock!.release();
      },
    );

    test('release is idempotent and allows reacquire', () async {
      final held = await RestoreLeaseLock.tryAcquire(lockFile);
      expect(held, isNotNull);
      await held!.release();
      await held.release();

      final reacquired = await RestoreLeaseLock.tryAcquire(lockFile);
      expect(reacquired, isNotNull);
      await reacquired!.release();
    });
  });
}
