import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/core/database/app_database.dart';
import 'package:Kelivo/core/database/chat_database_gateway.dart';
import 'package:Kelivo/core/database/chat_database_observer.dart';
import 'package:Kelivo/core/database/chat_database_repository.dart';
import 'package:Kelivo/core/models/compress_context_options.dart';
import 'package:Kelivo/core/models/message_part.dart';
import 'package:Kelivo/core/services/api/generation/text_generation_result.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/core/services/chat/context_compression_service.dart';
import 'package:Kelivo/core/services/storage/attachment_file_lock.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

class _Paths extends PathProviderPlatform {
  _Paths(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;

  @override
  Future<String?> getApplicationSupportPath() async => path;

  @override
  Future<String?> getApplicationCachePath() async => '$path/cache';

  @override
  Future<String?> getTemporaryPath() async => '$path/tmp';
}

class _SqliteWriteLock {
  _SqliteWriteLock._(this._database);

  factory _SqliteWriteLock.hold(File file) {
    final database = sqlite.sqlite3.open(file.path);
    try {
      database.execute('BEGIN IMMEDIATE');
      return _SqliteWriteLock._(database);
    } catch (_) {
      database.close();
      rethrow;
    }
  }

  final sqlite.Database _database;
  var _released = false;

  void release() {
    if (_released) return;
    _released = true;
    try {
      _database.execute('COMMIT');
    } finally {
      _database.close();
    }
  }
}

Future<String> _seedConversation(ChatService service, String title) async {
  final conversationId = (await service.createConversation(title: title)).id;
  for (var i = 0; i < 8; i++) {
    await service.addMessage(
      conversationId: conversationId,
      role: 'user',
      content: 'user $i ${'history ' * 40}',
    );
    await service.addMessage(
      conversationId: conversationId,
      role: 'assistant',
      content: 'answer $i ${'answer ' * 40}',
    );
  }
  return conversationId;
}

class _OwnedChat {
  _OwnedChat._({
    required this.directory,
    required this.file,
    required this.gateway,
    required this.observer,
    required this.service,
    required this.repository,
    required this.conversationId,
    required this.previousPathProvider,
  });

  static Future<_OwnedChat> create({ChatDatabaseObserver? observer}) async {
    final directory = await Directory.systemTemp.createTemp(
      'chat_service_lifecycle_',
    );
    final previousPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(directory.path);
    final file = File('${directory.path}/${AppDatabase.databaseFileName}');
    final gateway = ChatDatabaseGateway(observer: observer);
    try {
      final initial = ChatDatabaseRepository.open(file: file);
      await initial.ensureReady();
      await initial.close();
      final service = ChatService(databaseGateway: gateway, safeLaunch: true);
      await service.init();
      final conversationId = await _seedConversation(service, 'Persisted chat');
      return _OwnedChat._(
        directory: directory,
        file: file,
        gateway: gateway,
        observer: observer,
        service: service,
        repository: service.chatRepositoryOrNull!,
        conversationId: conversationId,
        previousPathProvider: previousPathProvider,
      );
    } catch (_) {
      await gateway.shutdown();
      PathProviderPlatform.instance = previousPathProvider;
      if (await directory.exists()) await directory.delete(recursive: true);
      rethrow;
    }
  }

  final Directory directory;
  final File file;
  final ChatDatabaseGateway gateway;
  final ChatDatabaseObserver? observer;
  final ChatService service;
  final ChatDatabaseRepository repository;
  final String conversationId;
  final PathProviderPlatform previousPathProvider;

  ContextCompressionService get compression => service.contextCompression;

  CompressionRequest request(Future<String> Function() generate) =>
      CompressionRequest(
        options: const CompressContextOptions(
          mode: CompressContextLimitMode.keepRecent,
          keepUserMessages: 6,
        ),
        model: 'test',
        generate: (_, _, _, _) async =>
            TextGenerationResult(parts: [TextPart(await generate())]),
        quoteMarker: (_) => 'quote',
      );

  Future<String> addConversation(String title) =>
      _seedConversation(service, title);

  void createUsageFailureTrigger() {
    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('''
        CREATE TRIGGER reject_close_usage BEFORE UPDATE ON extension_entity_rows
        WHEN NEW.kind = 'contextCompressionTask'
          AND json_extract(NEW.payload, '\$.phase') = 'interrupted'
          AND json_extract(NEW.payload, '\$.unknownUsageAttempts') > 0
        BEGIN SELECT RAISE(FAIL, 'close usage write failed'); END
      ''');
    } finally {
      raw.close();
    }
  }

  void dropUsageFailureTrigger() {
    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('DROP TRIGGER IF EXISTS reject_close_usage');
    } finally {
      raw.close();
    }
  }

  void createInterruptionFailureTrigger() {
    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('''
        CREATE TRIGGER reject_close_interruption BEFORE UPDATE ON extension_entity_rows
        WHEN NEW.kind = 'contextCompressionTask'
          AND json_extract(NEW.payload, '\$.phase') = 'interrupted'
          AND json_extract(NEW.payload, '\$.dismissed') IS NULL
        BEGIN SELECT RAISE(FAIL, 'interruption write failed'); END
      ''');
    } finally {
      raw.close();
    }
  }

  void createInitialDrainFailureTrigger() {
    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('''
        CREATE TRIGGER reject_initial_drain BEFORE UPDATE ON extension_entity_rows
        WHEN NEW.kind = 'contextCompressionTask'
          AND NEW.id = '$conversationId'
          AND json_extract(NEW.payload, '\$.phase') = 'cancelled'
          AND json_extract(NEW.payload, '\$.unknownUsageAttempts') > 0
        BEGIN SELECT RAISE(FAIL, 'initial drain write failed'); END
      ''');
    } finally {
      raw.close();
    }
  }

  void dropTrigger(String name) {
    final raw = sqlite.sqlite3.open(file.path);
    try {
      raw.execute('DROP TRIGGER IF EXISTS $name');
    } finally {
      raw.close();
    }
  }

  Map<String, dynamic> readCompressionRecord([String? id]) {
    final raw = sqlite.sqlite3.open(file.path);
    try {
      final payload = raw.select(
        "SELECT payload FROM extension_entity_rows WHERE kind = 'contextCompressionTask' AND id = ?",
        [id ?? conversationId],
      ).single['payload'];
      return jsonDecode(payload as String) as Map<String, dynamic>;
    } finally {
      raw.close();
    }
  }

  Future<void> dispose() async {
    try {
      await service.close().catchError((Object _) {});
    } finally {
      AttachmentFileLock.unregisterTransientOwner(service);
      await gateway.shutdown();
      PathProviderPlatform.instance = previousPathProvider;
      if (await directory.exists()) await directory.delete(recursive: true);
    }
  }
}

Future<void> _until(bool Function() condition, String description) =>
    _untilAsync(() async => condition(), description);

Future<void> _untilAsync(
  Future<bool> Function() condition,
  String description,
) async {
  for (var i = 0; i < 500; i++) {
    if (await condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('ChatService did not reach: $description');
}

Future<void> _untilFinalDrain(_OwnedChat owned) async {
  var notified = false;
  void observe() => notified = true;
  owned.service.addListener(observe);
  try {
    await _untilAsync(() async {
      notified = false;
      await owned.repository.composerDrafts.overwrite(() async {});
      return !notified;
    }, 'final drain with the draft listener detached');
  } finally {
    owned.service.removeListener(observe);
  }
}

Future<({Object? error, StackTrace? stack})> _captureError(
  Future<void> future,
) async {
  try {
    await future;
    return (error: null, stack: null);
  } catch (error, stack) {
    return (error: error, stack: stack);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'failed final status write releases the lease before close reports it',
    () async {
      final owned = await _OwnedChat.create();
      addTearDown(owned.dispose);
      final result = Completer<String>();
      final entered = Completer<void>();
      await owned.compression.start(
        owned.conversationId,
        owned.request(() {
          entered.complete();
          return result.future;
        }),
      );
      await entered.future.timeout(const Duration(seconds: 3));

      final draftEntered = Completer<void>();
      final draftRelease = Completer<void>();
      final draft = owned.repository.composerDrafts.overwrite(() async {
        draftEntered.complete();
        await draftRelease.future;
      });
      await draftEntered.future.timeout(const Duration(seconds: 3));
      owned.createUsageFailureTrigger();
      final closing = owned.service.close();
      await _until(
        () =>
            owned.compression.taskFor(owned.conversationId)?.phase ==
            CompressionPhase.interrupted,
        'interrupted in memory',
      );
      await _untilAsync(
        () async =>
            (await owned.repository
                .readCompressionTasks())[owned.conversationId]?['phase'] ==
            'interrupted',
        'interrupted in SQLite',
      );

      final lock = _SqliteWriteLock.hold(owned.file);
      final usagePublished = Completer<void>();
      void observeUsage() {
        final task = owned.compression.taskFor(owned.conversationId);
        if ((task?.unknownUsageAttempts ?? 0) > 0 &&
            !usagePublished.isCompleted) {
          usagePublished.complete();
        }
      }

      owned.compression.addListener(observeUsage);
      late final Future<void> repeatedClose;
      try {
        result.complete('late usage');
        await usagePublished.future.timeout(const Duration(seconds: 3));
        draftRelease.complete();
        await draft;
        await _untilFinalDrain(owned);
        repeatedClose = owned.service.close();
        lock.release();
        Object? error;
        StackTrace? stack;
        try {
          await closing.timeout(const Duration(seconds: 3));
        } catch (caught, caughtStack) {
          error = caught;
          stack = caughtStack;
        }
        expect(error.toString(), contains('close usage write failed'));
        expect(
          stack.toString(),
          contains('saveCompressionTaskRecord'),
          reason: 'Close did not preserve the SQLite write stack',
        );
        final persisted = owned.readCompressionRecord();
        await owned.compression.dismiss(owned.conversationId);
        expect(
          owned.readCompressionRecord(),
          persisted,
          reason: 'A post-teardown publication reached SQLite',
        );

        final probe = await owned.gateway.acquire(
          owned.repository.databaseFile!,
        );
        expect(
          probe.repository,
          isNot(same(owned.repository)),
          reason: 'The failed close left its original gateway lease owned',
        );
        await probe.release();
        expect(repeatedClose, same(closing));
        await owned.service.close();

        owned.dropUsageFailureTrigger();
        await owned.service.init();
        expect(owned.service.initialized, isTrue);
        expect(owned.service.getConversation(owned.conversationId), isNotNull);
        await owned.service.addMessage(
          conversationId: owned.conversationId,
          role: 'user',
          content: 'usable after the failed close',
        );
        expect(
          (await owned.service.loadMessages(owned.conversationId)).any(
            (message) => message.content == 'usable after the failed close',
          ),
          isTrue,
        );
        final reopenedRepository = owned.service.chatRepositoryOrNull!;
        await owned.service.close();
        await expectLater(reopenedRepository.ensureReady(), throwsStateError);
        owned.service.dispose();
      } finally {
        owned.compression.removeListener(observeUsage);
        if (!result.isCompleted) result.complete('late usage');
        if (!draftRelease.isCompleted) draftRelease.complete();
        lock.release();
        await draft;
        await closing.catchError((Object _) {});
      }
    },
  );

  test(
    'init during the final drain waits for close and owns the reopened lease',
    () async {
      final owned = await _OwnedChat.create();
      addTearDown(owned.dispose);
      final result = Completer<String>();
      final entered = Completer<void>();
      await owned.compression.start(
        owned.conversationId,
        owned.request(() {
          entered.complete();
          return result.future;
        }),
      );
      await entered.future.timeout(const Duration(seconds: 3));

      final draftEntered = Completer<void>();
      final draftRelease = Completer<void>();
      final draft = owned.repository.composerDrafts.overwrite(() async {
        draftEntered.complete();
        await draftRelease.future;
      });
      await draftEntered.future.timeout(const Duration(seconds: 3));
      var closeCompleted = false;
      final closing = owned.service.close().whenComplete(() {
        closeCompleted = true;
      });
      await _until(
        () =>
            owned.compression.taskFor(owned.conversationId)?.phase ==
            CompressionPhase.interrupted,
        'interrupted in memory',
      );
      await _untilAsync(
        () async =>
            (await owned.repository
                .readCompressionTasks())[owned.conversationId]?['phase'] ==
            'interrupted',
        'interrupted in SQLite',
      );

      final lock = _SqliteWriteLock.hold(owned.file);
      final usagePublished = Completer<void>();
      void observeUsage() {
        final task = owned.compression.taskFor(owned.conversationId);
        if ((task?.unknownUsageAttempts ?? 0) > 0 &&
            !usagePublished.isCompleted) {
          usagePublished.complete();
        }
      }

      owned.compression.addListener(observeUsage);
      try {
        result.complete('late usage');
        await usagePublished.future.timeout(const Duration(seconds: 3));
        draftRelease.complete();
        await draft;
        await _untilFinalDrain(owned);
        var reopenCompleted = false;
        final reopening = owned.service.init().whenComplete(() {
          reopenCompleted = true;
        });
        await pumpEventQueue(times: 40);
        expect(reopenCompleted, isFalse);
        expect(closeCompleted, isFalse);

        lock.release();
        await closing.timeout(const Duration(seconds: 3));
        await reopening.timeout(const Duration(seconds: 3));
        expect(closeCompleted, isTrue);
        expect(owned.service.initialized, isTrue);
        final reopenedRepository = owned.service.chatRepositoryOrNull!;
        expect(reopenedRepository, isNot(same(owned.repository)));
        await owned.service.addMessage(
          conversationId: owned.conversationId,
          role: 'assistant',
          content: 'persisted after overlapping init',
        );
        expect(
          (await owned.service.loadMessages(owned.conversationId)).any(
            (message) => message.content == 'persisted after overlapping init',
          ),
          isTrue,
        );

        await owned.service.close();
        await owned.service.close();
        await expectLater(reopenedRepository.ensureReady(), throwsStateError);
        await Future.wait([owned.service.init(), owned.service.init()]);
        await owned.service.close();
        owned.service.dispose();
      } finally {
        owned.compression.removeListener(observeUsage);
        if (!result.isCompleted) result.complete('late usage');
        if (!draftRelease.isCompleted) draftRelease.complete();
        lock.release();
        await draft;
        await closing.catchError((Object _) {});
      }
    },
  );

  test('queued same-ID dismissal persists during the final drain', () async {
    final owned = await _OwnedChat.create();
    addTearDown(owned.dispose);
    final result = Completer<String>();
    final entered = Completer<void>();
    await owned.compression.start(
      owned.conversationId,
      owned.request(() {
        entered.complete();
        return result.future;
      }),
    );
    await entered.future.timeout(const Duration(seconds: 3));
    final draftEntered = Completer<void>();
    final draftRelease = Completer<void>();
    final draft = owned.repository.composerDrafts.overwrite(() async {
      draftEntered.complete();
      await draftRelease.future;
    });
    await draftEntered.future.timeout(const Duration(seconds: 3));
    final closing = owned.service.close();
    final closeOutcome = _captureError(closing);
    await _untilAsync(
      () async =>
          (await owned.repository
              .readCompressionTasks())[owned.conversationId]?['phase'] ==
          'interrupted',
      'interrupted in SQLite',
    );

    final lock = _SqliteWriteLock.hold(owned.file);
    final usagePublished = Completer<void>();
    Future<void>? dismissing;
    void observeUsage() {
      final task = owned.compression.taskFor(owned.conversationId);
      if ((task?.unknownUsageAttempts ?? 0) > 0 &&
          !usagePublished.isCompleted) {
        usagePublished.complete();
      }
    }

    owned.compression.addListener(observeUsage);
    try {
      result.complete('late usage');
      await usagePublished.future.timeout(const Duration(seconds: 3));
      dismissing = owned.compression.dismiss(owned.conversationId);
      draftRelease.complete();
      await draft;
      await _untilFinalDrain(owned);
      lock.release();
      await closing.timeout(const Duration(seconds: 3));
      await dismissing.timeout(const Duration(seconds: 3));
      expect((await closeOutcome).error, isNull);
      expect(owned.readCompressionRecord()['dismissed'], isTrue);
      await expectLater(owned.repository.ensureReady(), throwsStateError);

      await owned.service.init();
      expect(
        owned.compression.taskFor(owned.conversationId),
        isNull,
        reason: 'A dismissed terminal status resurrected on reopen',
      );
      await owned.service.close();
      owned.service.dispose();
    } finally {
      owned.compression.removeListener(observeUsage);
      if (!result.isCompleted) result.complete('late usage');
      if (!draftRelease.isCompleted) draftRelease.complete();
      lock.release();
      await draft;
      await closing.catchError((Object _) {});
      await dismissing?.catchError((Object _) {});
    }
  });

  test(
    'interruption failure drains a chained write and releases close',
    () async {
      final owned = await _OwnedChat.create();
      addTearDown(owned.dispose);
      final result = Completer<String>();
      final entered = Completer<void>();
      await owned.compression.start(
        owned.conversationId,
        owned.request(() {
          entered.complete();
          return result.future;
        }),
      );
      await entered.future.timeout(const Duration(seconds: 3));
      final draftEntered = Completer<void>();
      final draftRelease = Completer<void>();
      final draft = owned.repository.composerDrafts.overwrite(() async {
        draftEntered.complete();
        await draftRelease.future;
      });
      await draftEntered.future.timeout(const Duration(seconds: 3));
      owned.createInterruptionFailureTrigger();
      final dismissalQueued = Completer<void>();
      Future<void>? dismissing;
      void observeInterruption() {
        if (owned.compression.taskFor(owned.conversationId)?.phase ==
                CompressionPhase.interrupted &&
            !dismissalQueued.isCompleted) {
          dismissing = owned.compression.dismiss(owned.conversationId);
          dismissalQueued.complete();
        }
      }

      owned.compression.addListener(observeInterruption);
      var closeCompleted = false;
      final closing = owned.service.close().whenComplete(() {
        closeCompleted = true;
      });
      final closeOutcome = _captureError(closing);
      try {
        await dismissalQueued.future.timeout(const Duration(seconds: 3));
        await dismissing!.timeout(const Duration(seconds: 3));
        expect(owned.readCompressionRecord()['dismissed'], isTrue);
        final completedBeforeDraftRelease = closeCompleted;
        draftRelease.complete();
        await draft;
        final outcome = await closeOutcome.timeout(const Duration(seconds: 3));
        expect(outcome.error.toString(), contains('interruption write failed'));
        expect(outcome.stack.toString(), contains('saveCompressionTaskRecord'));

        final probe = await owned.gateway.acquire(
          owned.repository.databaseFile!,
        );
        expect(
          probe.repository,
          isNot(same(owned.repository)),
          reason: 'The interruption failure stranded the original lease',
        );
        await probe.release();
        expect(
          completedBeforeDraftRelease,
          isFalse,
          reason: 'Close skipped the independent draft flush after the error',
        );
        owned.dropTrigger('reject_close_interruption');
        await owned.service.init();
        expect(owned.compression.taskFor(owned.conversationId), isNull);
        await owned.service.close();
        owned.service.dispose();
      } finally {
        owned.compression.removeListener(observeInterruption);
        if (!result.isCompleted) result.complete('late usage');
        if (!draftRelease.isCompleted) draftRelease.complete();
        owned.dropTrigger('reject_close_interruption');
        await draft;
        await closing.catchError((Object _) {});
        await dismissing?.catchError((Object _) {});
      }
    },
  );

  test(
    'initial drain failure settles independent writes and releases',
    () async {
      final owned = await _OwnedChat.create();
      addTearDown(owned.dispose);
      final otherId = await owned.addConversation('Independent chat');
      final firstResult = Completer<String>();
      final secondResult = Completer<String>();
      final firstEntered = Completer<void>();
      final secondEntered = Completer<void>();
      await owned.compression.start(
        owned.conversationId,
        owned.request(() {
          firstEntered.complete();
          return firstResult.future;
        }),
      );
      await owned.compression.start(
        otherId,
        owned.request(() {
          secondEntered.complete();
          return secondResult.future;
        }),
      );
      await Future.wait([
        firstEntered.future.timeout(const Duration(seconds: 3)),
        secondEntered.future.timeout(const Duration(seconds: 3)),
      ]);
      await owned.compression.cancel(owned.conversationId);
      await owned.compression.cancel(otherId);
      owned.createInitialDrainFailureTrigger();
      final lock = _SqliteWriteLock.hold(owned.file);
      final firstUsage = Completer<void>();
      final secondUsage = Completer<void>();
      void observeUsage() {
        if ((owned.compression
                    .taskFor(owned.conversationId)
                    ?.unknownUsageAttempts ??
                0) >
            0) {
          if (!firstUsage.isCompleted) firstUsage.complete();
        }
        if ((owned.compression.taskFor(otherId)?.unknownUsageAttempts ?? 0) >
            0) {
          if (!secondUsage.isCompleted) secondUsage.complete();
        }
      }

      owned.compression.addListener(observeUsage);
      final closing = owned.service.close();
      final closeOutcome = _captureError(closing);
      try {
        firstResult.complete('first late usage');
        secondResult.complete('second late usage');
        await Future.wait([
          firstUsage.future.timeout(const Duration(seconds: 3)),
          secondUsage.future.timeout(const Duration(seconds: 3)),
        ]);
        lock.release();
        final outcome = await closeOutcome.timeout(const Duration(seconds: 3));
        expect(
          outcome.error.toString(),
          contains('initial drain write failed'),
        );
        expect(outcome.stack.toString(), contains('saveCompressionTaskRecord'));
        expect(owned.readCompressionRecord(otherId)['unknownUsageAttempts'], 1);

        final probe = await owned.gateway.acquire(
          owned.repository.databaseFile!,
        );
        expect(
          probe.repository,
          isNot(same(owned.repository)),
          reason: 'The initial drain failure stranded the original lease',
        );
        await probe.release();
        owned.dropTrigger('reject_initial_drain');
        await owned.service.init();
        await owned.service.close();
        owned.service.dispose();
      } finally {
        owned.compression.removeListener(observeUsage);
        if (!firstResult.isCompleted) firstResult.complete('first late usage');
        if (!secondResult.isCompleted) {
          secondResult.complete('second late usage');
        }
        lock.release();
        owned.dropTrigger('reject_initial_drain');
        await closing.catchError((Object _) {});
      }
    },
  );

  test('dispose blocks a reopen queued behind the final drain', () async {
    final observer = ChatDatabaseObserver();
    final owned = await _OwnedChat.create(observer: observer);
    addTearDown(owned.dispose);
    final transient = await owned.service.createDraftConversation(
      title: 'Transient ownership probe',
    );
    observer.reset();
    final result = Completer<String>();
    final entered = Completer<void>();
    await owned.compression.start(
      owned.conversationId,
      owned.request(() {
        entered.complete();
        return result.future;
      }),
    );
    await entered.future.timeout(const Duration(seconds: 3));
    final draftEntered = Completer<void>();
    final draftRelease = Completer<void>();
    final draft = owned.repository.composerDrafts.overwrite(() async {
      draftEntered.complete();
      await draftRelease.future;
    });
    await draftEntered.future.timeout(const Duration(seconds: 3));
    final closing = owned.service.close();
    final closeOutcome = _captureError(closing);
    await _untilAsync(
      () async =>
          (await owned.repository
              .readCompressionTasks())[owned.conversationId]?['phase'] ==
          'interrupted',
      'interrupted in SQLite',
    );
    final lock = _SqliteWriteLock.hold(owned.file);
    final usagePublished = Completer<void>();
    void observeUsage() {
      if ((owned.compression
                  .taskFor(owned.conversationId)
                  ?.unknownUsageAttempts ??
              0) >
          0) {
        if (!usagePublished.isCompleted) usagePublished.complete();
      }
    }

    owned.compression.addListener(observeUsage);
    try {
      result.complete('late usage');
      await usagePublished.future.timeout(const Duration(seconds: 3));
      draftRelease.complete();
      await draft;
      await _untilFinalDrain(owned);
      final reopenOutcome = _captureError(owned.service.init());
      owned.service.dispose();
      lock.release();
      expect((await closeOutcome).error, isNull);
      final reopened = await reopenOutcome.timeout(const Duration(seconds: 3));
      final partiallyInitialized = owned.service.chatRepositoryOrNull;
      Object? draftListenerError;
      if (partiallyInitialized != null) {
        try {
          await partiallyInitialized.composerDrafts.overwrite(() async {});
        } catch (error) {
          draftListenerError = error;
        }
      }
      final opens =
          observer
              .snapshot()
              .operations[ChatDatabaseOperation.gatewayOpen]
              ?.totalCount ??
          0;
      expect(
        opens,
        0,
        reason: 'A disposed service acquired a new gateway lease',
      );
      expect(reopened.error, isA<StateError>());
      expect(owned.service.initialized, isFalse);
      expect(partiallyInitialized, isNull);
      expect(draftListenerError, isNull);
      expect(AttachmentFileLock.liveSessionIds, isNot(contains(transient.id)));
      final postDispose = await _captureError(owned.service.init());
      expect(postDispose.error, isA<StateError>());
      expect(
        observer
                .snapshot()
                .operations[ChatDatabaseOperation.gatewayOpen]
                ?.totalCount ??
            0,
        0,
      );
    } finally {
      owned.compression.removeListener(observeUsage);
      if (!result.isCompleted) result.complete('late usage');
      if (!draftRelease.isCompleted) draftRelease.complete();
      lock.release();
      await draft;
      await closing.catchError((Object _) {});
    }
  });

  test('synchronous close reentry shares teardown and gates init', () async {
    final observer = ChatDatabaseObserver();
    final owned = await _OwnedChat.create(observer: observer);
    addTearDown(owned.dispose);
    final result = Completer<String>();
    final entered = Completer<void>();
    await owned.compression.start(
      owned.conversationId,
      owned.request(() {
        entered.complete();
        return result.future;
      }),
    );
    await entered.future.timeout(const Duration(seconds: 3));
    observer.reset();
    final lock = _SqliteWriteLock.hold(owned.file);
    final notification = Completer<void>();
    Future<void>? reentrantClose;
    Future<void>? reopening;
    var reopenCompleted = false;
    var reopenCompletedAfterClose = false;
    var closeCompleted = false;
    void observeCancellation() {
      if (owned.compression.taskFor(owned.conversationId)?.phase ==
              CompressionPhase.cancelled &&
          reentrantClose == null) {
        reentrantClose = owned.service.close();
        reopening = owned.service.init().whenComplete(() {
          reopenCompletedAfterClose = closeCompleted;
          reopenCompleted = true;
        });
        notification.complete();
      }
    }

    owned.compression.addListener(observeCancellation);
    final closing = owned.service.close();
    final trackedClosing = closing.whenComplete(() {
      closeCompleted = true;
    });
    try {
      await notification.future.timeout(const Duration(seconds: 3));
      await pumpEventQueue(times: 40);
      expect(reopenCompleted, isFalse);
      expect(closeCompleted, isFalse);
      expect(reentrantClose, same(closing));
      lock.release();
      await trackedClosing.timeout(const Duration(seconds: 3));
      await reentrantClose!.timeout(const Duration(seconds: 3));
      await reopening!.timeout(const Duration(seconds: 3));
      expect(closeCompleted, isTrue);
      expect(reopenCompleted, isTrue);
      expect(
        reopenCompletedAfterClose,
        isTrue,
        reason: 'Queued init completed before the original close',
      );
      expect(owned.service.initialized, isTrue);
      final reopenedRepository = owned.service.chatRepositoryOrNull!;
      expect(reopenedRepository, isNot(same(owned.repository)));
      await expectLater(owned.repository.ensureReady(), throwsStateError);
      expect(
        observer
                .snapshot()
                .operations[ChatDatabaseOperation.gatewayOpen]
                ?.totalCount ??
            0,
        1,
        reason: 'Reentrant close created an extra gateway generation',
      );

      var draftNotifications = 0;
      void observeDraft() => draftNotifications++;
      owned.service.addListener(observeDraft);
      try {
        await reopenedRepository.composerDrafts.overwrite(() async {});
        expect(
          draftNotifications,
          2,
          reason: 'Reopen did not install exactly one draft listener',
        );
      } finally {
        owned.service.removeListener(observeDraft);
      }
      await owned.service.addMessage(
        conversationId: owned.conversationId,
        role: 'assistant',
        content: 'persisted after synchronous close reentry',
      );
      await owned.service.close();
      owned.service.dispose();
    } finally {
      owned.compression.removeListener(observeCancellation);
      if (!result.isCompleted) result.complete('late usage');
      lock.release();
      await trackedClosing.catchError((Object _) {});
      await reentrantClose?.catchError((Object _) {});
      await reopening?.catchError((Object _) {});
    }
  });

  test('synchronous close and dispose reentry tears down once', () async {
    final observer = ChatDatabaseObserver();
    final owned = await _OwnedChat.create(observer: observer);
    addTearDown(owned.dispose);
    final transient = await owned.service.createDraftConversation(
      title: 'Reentrant disposal probe',
    );
    final result = Completer<String>();
    final entered = Completer<void>();
    await owned.compression.start(
      owned.conversationId,
      owned.request(() {
        entered.complete();
        return result.future;
      }),
    );
    await entered.future.timeout(const Duration(seconds: 3));
    observer.reset();
    final lock = _SqliteWriteLock.hold(owned.file);
    final notification = Completer<void>();
    Future<void>? reentrantClose;
    Future<({Object? error, StackTrace? stack})>? reopenOutcome;
    Object? listenerError;
    StackTrace? listenerStack;
    void observeCancellation() {
      if (owned.compression.taskFor(owned.conversationId)?.phase ==
              CompressionPhase.cancelled &&
          reentrantClose == null) {
        try {
          reentrantClose = owned.service.close();
          owned.service.dispose();
          reopenOutcome = _captureError(owned.service.init());
        } catch (error, stack) {
          listenerError = error;
          listenerStack = stack;
        } finally {
          notification.complete();
        }
      }
    }

    owned.compression.addListener(observeCancellation);
    var closeCompleted = false;
    final closing = owned.service.close();
    final trackedClosing = closing.whenComplete(() {
      closeCompleted = true;
    });
    try {
      await notification.future.timeout(const Duration(seconds: 3));
      expect(listenerError, isNull, reason: listenerStack.toString());
      await pumpEventQueue(times: 40);
      expect(closeCompleted, isFalse);
      expect(reentrantClose, same(closing));
      lock.release();
      final outcome = await _captureError(
        trackedClosing,
      ).timeout(const Duration(seconds: 3));
      expect(outcome.error, isNull);
      await reentrantClose!.timeout(const Duration(seconds: 3));
      expect((await reopenOutcome!).error, isA<StateError>());
      expect(closeCompleted, isTrue);
      expect(owned.service.initialized, isFalse);
      expect(owned.service.chatRepositoryOrNull, isNull);
      await expectLater(owned.repository.ensureReady(), throwsStateError);
      expect(AttachmentFileLock.liveSessionIds, isNot(contains(transient.id)));
      expect(
        observer
                .snapshot()
                .operations[ChatDatabaseOperation.gatewayOpen]
                ?.totalCount ??
            0,
        0,
        reason: 'Disposal acquired a replacement gateway lease',
      );
      await owned.service.close();
      expect(
        (await _captureError(owned.service.init())).error,
        isA<StateError>(),
      );
      expect(
        observer
                .snapshot()
                .operations[ChatDatabaseOperation.gatewayOpen]
                ?.totalCount ??
            0,
        0,
      );
    } finally {
      owned.compression.removeListener(observeCancellation);
      if (!result.isCompleted) result.complete('late usage');
      lock.release();
      await trackedClosing.catchError((Object _) {});
      await reentrantClose?.catchError((Object _) {});
      await reopenOutcome;
    }
  });
}
