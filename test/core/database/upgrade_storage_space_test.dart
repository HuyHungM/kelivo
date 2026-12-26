import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:Kelivo/core/database/database_installation_gate.dart';
import 'package:Kelivo/core/database/startup_recovery_service.dart';
import 'package:Kelivo/core/services/storage/device_storage_probe.dart';

import 'generated_schema/schema_v3.dart' as v3;
import '../../support/recovery_fault_durability.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root, documents;
  late File source;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('upgrade-space-');
    documents = await Directory('${root.path}/Documents').create();
    source = File('${documents.path}/kelivo.db');
    final old = v3.DatabaseAtV3(NativeDatabase(source));
    try {
      await old.customStatement('PRAGMA user_version = 3');
      await old.customStatement(
        'INSERT INTO conversation_rows '
        '(id,title,created_at,updated_at,is_pinned,truncate_index,'
        'version_selections_json,last_summarized_message_count,'
        'chat_suggestions_json,last_memory_extracted_order) '
        "VALUES ('retained','Legacy chat',1,2,0,-1,'{}',0,'[]',-1)",
      );
    } finally {
      await old.close();
    }
  });
  tearDown(() async {
    DeviceStorageProbe.debugOverride = null;
    await root.delete(recursive: true);
  });

  for (final kind in ['complete', 'partial', 'SQLite backup', 'unpublished']) {
    test('reclaims an interrupted $kind copy before checking space', () async {
      final backup = File('${source.path}.premigrate-v3');
      final contents = await source.readAsBytes();
      final scratch = File('${source.path}.upgrade-copy.tmp');
      switch (kind) {
        case 'complete':
          await backup.writeAsBytes(contents);
        case 'partial':
          await backup.writeAsBytes(contents.sublist(0, contents.length ~/ 2));
        case 'SQLite backup':
          final db = sqlite.sqlite3.open(source.path);
          final copy = sqlite.sqlite3.open(backup.path);
          try {
            await db.backup(copy, nPage: -1).drain<void>();
          } finally {
            copy.close();
            db.close();
          }
        case 'unpublished':
          await scratch.writeAsBytes(contents);
      }
      DeviceStorageProbe.debugOverride = () async {
        var free = 64 * 1024 * 1024 + contents.length * 2;
        await for (final entry in documents.list()) {
          if (entry is File && entry.path.startsWith('${source.path}.')) {
            free -= await entry.length();
          }
        }
        return free;
      };
      await DatabaseInstallationGate.ensureReady(appDataDirectory: documents);
      expect(await backup.exists(), isFalse);
      expect(await scratch.exists(), isFalse);
      expect(
        await DatabaseInstallationGate.listDisplacedDatabases(
          appDataDirectory: documents,
        ),
        isEmpty,
      );
      final db = sqlite.sqlite3.open(
        source.path,
        mode: sqlite.OpenMode.readOnly,
      );
      try {
        expect(
          db.select('SELECT id FROM conversation_rows').single['id'],
          'retained',
        );
      } finally {
        db.close();
      }
    });
  }

  test(
    'a fresh reset reclaims an unpublished backup on its next open',
    () async {
      final scratch = File('${source.path}.upgrade-copy.tmp');
      final fault = FaultDurability()
        ..onSync = (file) async {
          if (p.equals(file.path, scratch.path)) {
            throw const FileSystemException('Interrupted backup flush');
          }
        };
      await expectLater(
        DatabaseInstallationGate.ensureReady(
          appDataDirectory: documents,
          durability: fault,
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await scratch.length(), greaterThan(0));
      await StartupRecoveryService.reset(appDataDirectory: documents);
      final receipt = await DatabaseInstallationGate.ensureReady(
        appDataDirectory: documents,
      );
      expect(await scratch.exists(), isFalse);
      expect(
        (await DatabaseInstallationGate.ensureReady(
          appDataDirectory: documents,
        )).databaseId,
        receipt.databaseId,
      );
    },
  );
}
