import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:Kelivo/core/database/app_database.dart';
import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/core/database/business_repository.dart';
import 'package:Kelivo/core/database/chat_database_repository.dart';
import 'package:Kelivo/core/database/database_installation_gate.dart';
import 'package:Kelivo/core/models/conversation.dart';
import 'package:Kelivo/core/providers/local_snapshot_provider.dart';
import 'package:Kelivo/core/services/backup/data_sync.dart';
import 'package:Kelivo/core/services/backup/local_copy_catalog.dart';
import 'package:Kelivo/core/services/backup/recovery_file_discovery.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/utils/app_directories.dart';
import 'package:Kelivo/utils/sandbox_path_resolver.dart';

import '../../support/recovery_snapshot_fixture.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async =>
      p.join(root.path, 'Documents');
  @override
  Future<String?> getApplicationSupportPath() async =>
      p.join(root.path, 'Library', 'Application Support');
  @override
  Future<String?> getApplicationCachePath() async =>
      p.join(root.path, 'Library', 'Caches');
  @override
  Future<String?> getTemporaryPath() async => p.join(root.path, 'tmp');
}

Future<String> digest(File file) async =>
    (await sha256.bind(file.openRead()).first).toString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root, documents, active;
  late File source;
  late String originalHash;
  late PathProviderPlatform previous;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('single-root-recovery-');
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    documents = await (await AppDirectories.getContentDirectory()).create(
      recursive: true,
    );
    active = await AppDirectories.getAppDataDirectory();
    expect(active.path, documents.path);
    source = File(p.join(documents.path, 'kelivo.db'));
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Kelivo',
      packageName: 'Kelivo',
      version: '1.3.2',
      buildNumber: '82',
      buildSignature: 'test',
    );
    final repository = ChatDatabaseRepository.open(file: source);
    try {
      await repository.ensureReady();
      await repository.putConversation(
        Conversation(id: 'before-upgrade', title: 'Before upgrade'),
      );
      await repository.checkpoint();
    } finally {
      await repository.close();
    }
    originalHash = await digest(source);
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    PathProviderPlatform.instance = previous;
    SandboxPathResolver.debugSetDirs();
    await root.delete(recursive: true);
  });

  test(
    'snapshot builder reads the active database and preserves a discovered original',
    () async {
      final discovered = await source.copy(
        p.join(documents.path, 'kelivo 2.db'),
      );
      await DatabaseInstallationGate.ensureReady(appDataDirectory: active);
      final activeFile = File(p.join(active.path, 'kelivo.db'));
      final db = AppDatabase.open(file: activeFile);
      final repository = ChatDatabaseRepository(db, databaseFile: activeFile);
      final business = BusinessRepository(db);
      final prefs = BusinessPreferences(business);
      await prefs.load();
      final chat = ChatService(existingRepository: repository);
      final provider = LocalSnapshotProvider(
        appDataDirectory: active,
        chatService: chat,
        businessRepository: business,
        businessPreferences: prefs,
        autoLoad: false,
      );
      try {
        await chat.init();
        await repository.putConversation(
          Conversation(id: 'active-only', title: 'Created after upgrade'),
        );
        final entry = await provider.takeNow(prune: false);
        final info = await DataSync.inspectRecoverySnapshot(entry.file);
        expect(info.conversationCount, 2);
        expect(entry.file.parent.path, p.join(active.path, 'snapshots'));
        expect(await digest(discovered), originalHash);
      } finally {
        provider.dispose();
        await chat.close();
        chat.dispose();
        await repository.close();
      }
    },
  );

  test(
    'preexisting renamed DB yields an explicit missing-prior-data error',
    () async {
      final renamed = await source.rename(
        p.join(documents.path, 'kelivo 2.db'),
      );
      await expectLater(
        DatabaseInstallationGate.ensureReady(appDataDirectory: active),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            'database_missing_with_prior_data',
          ),
        ),
      );
      expect(await File(p.join(active.path, 'kelivo.db')).exists(), isFalse);
      expect(await digest(renamed), originalHash);
      final copies = await LocalCopyCatalog(appDataDirectory: active).list();
      expect(copies.any((c) => c.file.path == renamed.path), isTrue);
    },
  );

  test(
    'app-local trash copies block fresh initialization and remain discoverable',
    () async {
      final trash = await Directory(
        p.join(documents.path, '.Trash', 'retained'),
      ).create(recursive: true);
      final retained = await source.rename(p.join(trash.path, 'kelivo.db'));
      final snapshot = await writeRecoverySnapshot(
        File(
          p.join(
            trash.path,
            'snapshots',
            'kelivo-snapshot-1792421104232879.zip',
          ),
        ),
      );
      final snapshotHash = await digest(snapshot);
      expect(
        (await DataSync.inspectRecoverySnapshot(snapshot)).messageCount,
        42,
      );
      final copies = await LocalCopyCatalog(appDataDirectory: active).list();
      expect(
        copies.map((c) => c.file.path),
        containsAll([retained.path, snapshot.path]),
      );
      expect(await RecoveryFileDiscovery.hasPriorData(active), isTrue);
      await expectLater(
        DatabaseInstallationGate.ensureReady(appDataDirectory: active),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'code',
            'database_missing_with_prior_data',
          ),
        ),
      );
      expect(await File(p.join(active.path, 'kelivo.db')).exists(), isFalse);
      expect(await digest(retained), originalHash);
      expect(await digest(snapshot), snapshotHash);
    },
  );
}
