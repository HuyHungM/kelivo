import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:Kelivo/core/services/backup/backup_partials.dart';
import 'package:Kelivo/core/services/backup/backup_staging.dart';

import '../../../support/business_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'startup reclaims fresh backup debris without following links or deleting user files',
    () async {
      final tmp = await Directory.systemTemp.createTemp();
      addTearDown(() => tmp.delete(recursive: true));
      final root = await BackupStaging.root(temporary: tmp);
      final user = File('${tmp.path}/user.kbackup')..writeAsStringSync('keep');
      final snap = File('${tmp.path}/snapshots/today.zip')
        ..createSync(recursive: true);
      final live = Directory('${root.path}/working')..createSync();
      final source = File('${live.path}/database')..createSync();
      final legacyWork = Directory('${tmp.path}/kelivo_backup_old')
        ..createSync();
      File('${legacyWork.path}/orphan.zip').createSync();
      final debris = [
        File('${root.path}/discard.kbackup'),
        File('${tmp.path}/kelivo_backup_old.kbackup'),
        File('${tmp.path}/kelivo_restore_interrupted.zip'),
        File('${tmp.path}/_bk_kelivo.db'),
        File('${tmp.path}/_bk_chats.json'),
      ];
      for (final file in debris) {
        file.createSync();
      }
      if (!Platform.isWindows) {
        await Link('${root.path}/foreign').create(user.path);
      }
      BackupStaging.register(source.path);
      try {
        await BackupStaging.sweep(temporary: tmp);
      } finally {
        BackupStaging.release(source.path);
      }
      expect(source.existsSync(), isTrue);
      expect(snap.existsSync(), isTrue);
      expect(user.readAsStringSync(), 'keep');
      expect(legacyWork.existsSync(), isFalse);
      expect(debris.where((f) => f.existsSync()), isEmpty);
    },
  );

  test(
    'marked and aged partials are cleaned; live, recent, unknown and final objects survive',
    () async {
      final prefs = (await createBusinessTestHarness()).preferences;
      final journal = BackupPartials(prefs);
      const scope = 'scope';
      const marked = 'kelivo_backup_marked.zip.partial';
      const old = 'kelivo_backup_old.zip.partial';
      const live = 'kelivo_backup_live.kbackup.partial';
      final now = DateTime.utc(2026, 1, 2);
      final older = now.subtract(const Duration(hours: 7));
      final started = Completer<void>(), finish = Completer<void>();
      await prefs.setStringList(BackupPartials.preferenceKey, [
        '$scope/$marked',
      ]);
      final publish = journal.publish(
        scope: scope,
        name: live,
        write: () async {
          started.complete();
          await finish.future;
        },
        removePartial: () async {},
      );
      await started.future;
      expect(journal.marked(scope), contains(live));
      final deleted = <String>[];
      await journal.sweep(
        scope: scope,
        now: now,
        owns: BackupPartials.isRemoteName,
        list: () async => {
          old: older,
          live: older,
          'kelivo_backup_recent.zip.partial': now,
          'kelivo_backup_no_date.zip.partial': null,
          'kelivo_backup_final.zip': older,
          'foreign.zip.partial': older,
        },
        remove: (n) async => deleted.add(n),
      );
      expect(deleted, unorderedEquals([marked, old]));
      finish.complete();
      await publish;
      expect(journal.marked(scope), isEmpty);
    },
  );
}
