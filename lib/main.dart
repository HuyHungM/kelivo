import 'features/update/pages/update_details.dart';
import 'core/services/media/media_file_store.dart';
import 'core/services/media/media_generation_runner.dart';
import 'features/media/providers/media_creation_controller.dart';
import 'core/services/usage/usage_recorder.dart';
import 'core/services/auth/provider_oauth_service.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'package:Kelivo/core/providers/external_mounts_provider.dart';
import 'package:Kelivo/core/services/sandbox/environment_dependencies.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'features/safe_launch/safe_launch.dart';
import 'features/safe_launch/safe_launch_page.dart';
import 'l10n/app_localizations.dart';
import 'features/home/pages/home_page.dart';
import 'features/migration/hive_to_sqlite_migration_page.dart';
import 'features/migration/hive_to_sqlite_migration_service.dart';
import 'package:flutter/services.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'shared/text_input/android_ime_selection.dart';
import 'theme/theme_factory.dart';
import 'theme/palettes.dart';
import 'theme/custom_theme.dart';
import 'package:provider/provider.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'core/providers/user_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/mcp_provider.dart';
import 'core/providers/tts_provider.dart';
import 'core/providers/asr_provider.dart';
import 'core/providers/assistant_provider.dart';
import 'core/providers/message_favorites_provider.dart';
import 'features/search/controllers/conversation_search_controller.dart';
import 'core/providers/tag_provider.dart';
import 'core/providers/update_provider.dart';
import 'core/providers/quick_phrase_provider.dart';
import 'core/providers/instruction_injection_provider.dart';
import 'core/providers/instruction_injection_group_provider.dart';
import 'core/providers/world_book_provider.dart';
import 'core/providers/memory_provider.dart';
import 'core/providers/memory_provider_v2.dart';
import 'core/providers/backup_provider.dart';
import 'core/providers/local_snapshot_provider.dart';
import 'features/backup/local_snapshot_scheduler.dart';
import 'features/backup/external_backup_auto_scheduler.dart';
import 'core/providers/external_backup_auto_provider.dart';
import 'core/services/memory/memory_pipeline.dart';
import 'core/services/memory/memory_repository.dart';
import 'core/providers/s3_backup_provider.dart';
import 'core/providers/backup_reminder_provider.dart';
import 'core/providers/workspace_provider.dart';
import 'core/services/workspace/workspace_binding_actions.dart';
import 'core/providers/environment_provider.dart';
import 'features/workspace/pages/environment_page.dart';
import 'features/workspace/pages/workspaces_page.dart';
import 'features/workspace/terminal/open_terminal.dart';
import 'features/workspace/widgets/files/conversation_files_panel.dart';
import 'features/workspace/workspace_navigation.dart';
import 'core/services/sandbox/environment_manager.dart';
import 'core/services/sandbox/mirror_service.dart';
import 'core/services/skills/skills_service.dart';
import 'core/services/workspace/tool_run_registry.dart';
import 'core/services/workspace/workspace_runtime.dart';
import 'core/services/workspace/workspace_runtime_bootstrap.dart';
import 'features/workspace/terminal/terminal_session_manager.dart';
import 'core/database/extension_entity_store.dart';
import 'core/database/database_installation_gate.dart';
import 'core/database/schema_migrations.dart';
import 'core/database/empty_database_recovery_guard.dart';
import 'core/database/app_database.dart';
import 'core/database/business_migration_engine.dart';
import 'core/database/business_preferences.dart';
import 'core/database/business_repository.dart';
import 'core/database/business_startup_gate.dart';
import 'core/database/chat_database_gateway.dart';
import 'core/services/backup/backup_activity.dart';
import 'core/services/backup/local_snapshot_schedule.dart';
import 'core/services/chat/chat_service.dart';
import 'features/home/services/context_usage_service.dart';
import 'core/services/model_catalog/model_catalog_service.dart';
import 'core/services/backup/restore_archive_pruner.dart';
import 'core/services/backup/restore_business_lease.dart';
import 'core/services/backup/restore_startup_gate.dart';
import 'core/services/backup/restore_receipt.dart';
import 'core/services/mcp/mcp_tool_service.dart';
import 'core/services/logging/flutter_logger.dart';
import 'features/home/services/ask_user_interaction_service.dart';
import 'features/home/services/tool_approval_service.dart';
import 'utils/app_directories.dart';
import 'utils/platform_utils.dart';
import 'utils/sandbox_path_resolver.dart';
import 'shared/widgets/app_overlays.dart';
import 'shared/widgets/snackbar.dart';
import 'shared/widgets/restore_failure_screen.dart';
import 'shared/widgets/restore_progress_screen.dart';
import 'shared/widgets/startup_progress_screen.dart';
import 'shared/widgets/restore_outcome_notice.dart';
import 'shared/widgets/update_required_screen.dart';
import 'dart:io' show Directory, File, FileSystemException, stderr;
import 'core/services/mobile_background.dart';
import 'core/services/notification_service.dart';
import 'features/home/controllers/chat_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/models/workspace_binding.dart';
import 'core/services/browser/browser_workspace_resources.dart';
import 'core/services/workspace/workspace_file_access.dart';
import 'core/services/workspace/workspace_paths.dart';
import 'core/services/conversation_tool_permissions.dart';

VoidCallback _wireWorkspaceServices(BuildContext ctx) {
  final chat = ctx.read<ChatService>();
  final workspaces = ctx.read<WorkspaceProvider>();
  final assistants = ctx.read<AssistantProvider>();
  final resources = BrowserWorkspaceResources.instance;
  Future<Directory>? storageSkills;
  late final String? Function(String) binding;
  bool active() => ctx.mounted && resources.bindingForSession == binding;

  binding = (sessionId) {
    if (!active()) return null;
    final conversation = chat.getConversation(sessionId);
    return conversation == null
        ? null
        : '${WorkspaceBinding.fromExtras(conversation.extras).workspaceId}\n${conversation.assistantId}';
  };

  Future<void> authorize(
    String sessionId,
    String relativePath,
    bool write,
  ) async {
    if (!active()) throw StateError('browser_workspace_not_bound');
    final mounts = ctx.read<ExternalMountsProvider>();
    final conversation = chat.getConversation(sessionId);
    final state = ConversationToolPermissions.forChat(chat).read(sessionId);
    final workspace = state?.workspaceId == null
        ? null
        : workspaces.byId(state!.workspaceId!);
    if (conversation == null || workspace == null) {
      throw StateError('browser_workspace_not_bound');
    }
    final tool = write ? 'write_file' : 'read_file';
    final root = await workspaces.hostRootFor(workspace);
    final skills = await (storageSkills ??=
        AppDirectories.getSkillsDirectory());
    await mounts.loaded;
    final session = await AppDirectories.sessionDir(conversation.fileSessionId);
    if (!active()) throw StateError('browser_workspace_not_bound');
    // Uses the existing path-zone rules without starting a shell/VM or
    // repeatedly resolving directory bookmarks for each auto-save.
    final paths = WorkspacePaths.sandboxed(
      workspaceHostRoot: root,
      sessionHostDir: session.path,
      skillsHostDir: skills.path,
      externalMounts: mounts.activeMounts,
    );
    await WorkspaceFileAccess(
      paths: paths,
      arguments: const {},
      permission: ToolCallPermission(
        toolName: tool,
        toolCallId: '',
        conversationId: sessionId,
        workspaceId: workspace.id,
        assistantId: state!.assistantId,
        readState: () => active()
            ? ConversationToolPermissions.forChat(chat).read(sessionId)
            : null,
        isEnabled: () =>
            active() &&
            workspaces.byId(workspace.id)?.isToolEnabled(tool) == true,
      ),
    ).resolve(relativePath, paths.modelRoot, write: write);
    if (!active()) throw StateError('browser_workspace_not_bound');
  }

  Future<Directory?> workspaceRoot(String sessionId) async {
    if (!active()) return null;
    await workspaces.loaded;
    if (!active()) return null;
    final conversation = chat.getConversation(sessionId);
    if (conversation == null) return null;
    final binding = WorkspaceBinding.fromExtras(conversation.extras);
    final workspace = binding.workspaceId == null
        ? null
        : workspaces.byId(binding.workspaceId!);
    if (workspace == null) return null;
    final root = await workspaces.hostRootFor(workspace);
    return active() ? Directory(root) : null;
  }

  Future<Directory?> sessionRoot(String sessionId) async {
    if (!active()) return null;
    final conversation = chat.getConversation(sessionId);
    if (conversation == null) return null;
    final directory = await AppDirectories.sessionDir(
      conversation.fileSessionId,
    );
    return active() ? directory : null;
  }

  Map<String, dynamic> extras(String? assistantId) {
    if (assistantId == null || !active()) {
      return const <String, dynamic>{};
    }
    return workspaceExtrasForNewConversation(
      assistant: assistants.getById(assistantId),
      workspaceById: workspaces.byId,
    );
  }

  void environment(BuildContext navContext) {
    if (active()) openEnvironmentPage(navContext);
  }

  void terminal(BuildContext navContext, {String? command}) {
    if (!active()) return;
    openTerminal(
      navContext,
      conversationId: chat.currentConversationId,
      command: command,
    );
  }

  void files(BuildContext navContext, {String? path}) {
    if (!active()) return;
    final id = chat.currentConversationId;
    if (id != null) {
      showConversationFilesPanel(navContext, conversationId: id);
    } else {
      Navigator.of(
        navContext,
      ).push(MaterialPageRoute<void>(builder: (_) => const WorkspacesPage()));
    }
  }

  resources
    ..bindingForSession = binding
    ..authorizeData = authorize
    ..rootForSession = workspaceRoot
    ..sessionRootForSession = sessionRoot;
  chat.newConversationExtras = extras;
  WorkspaceNavigation.onOpenEnvironmentPage = environment;
  WorkspaceNavigation.onOpenTerminal = terminal;
  WorkspaceNavigation.onOpenWorkspaceFiles = files;
  return () {
    if (chat.newConversationExtras == extras) chat.newConversationExtras = null;
    if (resources.bindingForSession == binding) {
      resources.bindingForSession = null;
    }
    if (resources.authorizeData == authorize) resources.authorizeData = null;
    if (resources.rootForSession == workspaceRoot) {
      resources.rootForSession = null;
    }
    if (resources.sessionRootForSession == sessionRoot) {
      resources.sessionRootForSession = null;
    }
    if (WorkspaceNavigation.onOpenEnvironmentPage == environment) {
      WorkspaceNavigation.onOpenEnvironmentPage = null;
    }
    if (WorkspaceNavigation.onOpenTerminal == terminal) {
      WorkspaceNavigation.onOpenTerminal = null;
    }
    if (WorkspaceNavigation.onOpenWorkspaceFiles == files) {
      WorkspaceNavigation.onOpenWorkspaceFiles = null;
    }
  };
}

Future<void> main(List<String> _) async {
  await runZoned(
    () async {
      SafeLaunchStartup? safeStartup;
      void showSafeMenu(SafeLaunchStartup startup) =>
          runApp(SafeLaunchApp(startup: startup));

      try {
        WidgetsFlutterBinding.ensureInitialized();
        await SafeLaunchShortcut.install();
        if (SafeLaunchShortcut.takePending()) {
          final startup = safeStartup = SafeLaunchStartup();
          showSafeMenu(startup);
          await startup.requested;
        }
        // Balance polling follows the badge's visibility after each frame.
        VisibilityDetectorController.instance.updateInterval = Duration.zero;
        AndroidImeSelection.instance.install();
        // A completion can launch the app after the user changes their settings.
        // Register for taps without prompting for permissions.
        try {
          await NotificationService.ensureInitialized();
        } catch (_) {}
        FlutterLogger.installGlobalHandlers();
        final appDataDirectory = await AppDirectories.getAppDataDirectory();
        final upgradeProgress = _DatabaseUpgradePresentation();
        final onUpgrade = safeStartup == null ? upgradeProgress.show : null;
        late final RestoreReceipt? restoreOutcome;
        final restoreDiagnostics = RestoreStartupDiagnostics();
        RestoreBusinessLease? businessLease;
        // A restore large enough to take seconds would otherwise spend all of
        // them before the first frame, which is indistinguishable from a hang.
        // Only paint when there is actually work waiting: an ordinary launch
        // must not pay for a frame it immediately replaces.
        final hasPendingRestore = await RestoreStartupGate.hasPendingWork(
          appDataDirectory: appDataDirectory,
        );
        while (true) {
          // Start each retry with fresh progress. Resetting a nullable notifier
          // in this loop lets Dart 3.13 AOT hoist its type-argument load above
          // the null check and leave an invalid GC root across the lease await
          // on ordinary launches (dart-lang/sdk#63413).
          final restoreProgress = hasPendingRestore
              ? ValueNotifier<RestoreStartupProgress>((
                  stage: RestoreStartupStage.checkingBackup,
                  detail: null,
                ))
              : null;
          if (restoreProgress != null && safeStartup == null) {
            runApp(_StartupProgressApp.restore(progress: restoreProgress));
          }
          try {
            // The lease remains process-owned through its internal registry until
            // process exit, preventing another instance from racing business I/O.
            businessLease ??= await RestoreBusinessLease.acquire(
              appDataDirectory: appDataDirectory,
            );
            restoreOutcome =
                await RestoreStartupGate.recoverAndRequireBusinessReady(
                  appDataDirectory: appDataDirectory,
                  businessLease: businessLease,
                  diagnostics: restoreDiagnostics,
                  onUpgradeStage: restoreProgress == null ? onUpgrade : null,
                  onStage: restoreProgress == null
                      ? null
                      : (stage) => restoreProgress.value = (
                          stage: stage,
                          detail: null,
                        ),
                  onProgress: restoreProgress == null
                      ? null
                      : (detail) => restoreProgress.value = (
                          stage: restoreProgress.value.stage,
                          detail: detail,
                        ),
                );
            break;
          } catch (error, stackTrace) {
            stderr.writeln('[RestoreStartupGate] $error\n$stackTrace');
            final report = StartupFailureReport.capture(
              stage: StartupFailureStage.restoreGate,
              error: error,
              step: 'recover_and_require_business_ready',
              stackTrace: stackTrace,
              restoreDetails: restoreDiagnostics.details,
            );
            final retry = report.blockedRestoreDirectory == null
                ? null
                : Completer<void>();
            runApp(
              _RestoreFailureApp(
                key: ObjectKey(report),
                report: report,
                appDataDirectory: appDataDirectory,
                businessLease: businessLease,
                retryRestore: retry == null
                    ? null
                    : () async {
                        if (!retry.isCompleted) retry.complete();
                      },
              ),
            );
            if (retry == null) return;
            await retry.future;
            if (safeStartup != null) {
              showSafeMenu(safeStartup);
            }
          }
        }
        try {
          final prefs = await SharedPreferences.getInstance();
          final enabled = prefs.getBool('flutter_log_enabled_v1') ?? false;
          await FlutterLogger.setEnabled(enabled);
        } catch (_) {}
        // Trim Flutter global image cache to reduce memory pressure from large images
        try {
          PaintingBinding.instance.imageCache.maximumSize = 200;
          PaintingBinding.instance.imageCache.maximumSizeBytes =
              48 << 20; // ~48MB
        } catch (_) {}
        await SandboxPathResolver.init();
        ChatDatabaseLease? processDatabaseLease;
        BusinessPreferences? businessPreferences;
        var recoveryAttempted = false;
        // Every call below can fail through drift's worker isolate, which erases
        // the distinction between them. Naming the current one is what lets the
        // failure screen say where startup actually stopped.
        var admissionStep = 'legacy_migration_check';
        while (true) {
          try {
            admissionStep = 'legacy_migration_check';
            final migrationDecision = await HiveToSqliteMigrationService.check(
              recoverInterruptedUpgrade: (directory) =>
                  DatabaseInstallationGate.recoverPreMigrationBackups(
                    directory,
                    onUpgradeStage: onUpgrade,
                  ),
            );
            if (migrationDecision.needsMigration) {
              runApp(
                MigrationApp(
                  service: HiveToSqliteMigrationService(
                    migrationDecision,
                    businessLease: businessLease,
                  ),
                  restoreOutcome: restoreOutcome?.state,
                ),
              );
              return;
            }
            admissionStep = 'installation_gate';
            final installationReceipt =
                await DatabaseInstallationGate.ensureReady(
                  appDataDirectory: appDataDirectory,
                  onUpgradeStage: onUpgrade,
                  allowDatabaseIdentityChange:
                      restoreOutcome?.selectedComponents.contains(
                        RestoreComponent.database,
                      ) ??
                      false,
                );
            upgradeProgress.finish();
            admissionStep = 'empty_database_recovery_check';
            if (restoreOutcome?.state == RestoreReceiptState.committed &&
                restoreOutcome!.selectedComponents.contains(
                  RestoreComponent.database,
                )) {
              await EmptyDatabaseRecoveryGuard.acknowledge(appDataDirectory);
            } else {
              await EmptyDatabaseRecoveryGuard.check(
                appDataDirectory: appDataDirectory,
                databaseId: installationReceipt.databaseId,
              );
            }
            final databaseFile = File(
              '${appDataDirectory.path}/${AppDatabase.databaseFileName}',
            );
            admissionStep = 'gateway_open';
            final databaseLease = await ChatDatabaseGateway.instance.acquire(
              databaseFile,
            );
            try {
              admissionStep = 'business_migration';
              final legacyPreferences =
                  await SharedPreferencesLegacyBusinessPreferences.open();
              final loadedBusinessPreferences =
                  await BusinessStartupGate.migrateAndLoad(
                    repository: databaseLease.businessRepository,
                    legacyPreferences: legacyPreferences,
                    loadPreferences: safeStartup == null,
                  );
              processDatabaseLease = databaseLease;
              businessPreferences = loadedBusinessPreferences;
            } catch (_) {
              await databaseLease.release();
              rethrow;
            }
            break;
          } catch (error, stackTrace) {
            stderr.writeln('[DatabaseAdmission] $error\n$stackTrace');
            if (!recoveryAttempted) {
              recoveryAttempted = true;
              final recovery = await _recoverFailedAdmission(
                appDataDirectory,
                error,
              );
              if (recovery == _AdmissionRecovery.remigrate) {
                runApp(
                  MigrationApp(
                    service: HiveToSqliteMigrationService(
                      _legacyMigrationDecision(appDataDirectory),
                      businessLease: businessLease,
                    ),
                    restoreOutcome: restoreOutcome?.state,
                  ),
                );
                return;
              }
            }
            runApp(
              _RestoreFailureApp(
                report: StartupFailureReport.capture(
                  stage: StartupFailureStage.databaseAdmission,
                  error: error,
                  step: admissionStep,
                  stackTrace: stackTrace,
                ),
                appDataDirectory: appDataDirectory,
                businessLease: businessLease,
              ),
            );
            return;
          }
        }
        if (SafeLaunchShortcut.takePending() && safeStartup == null) {
          safeStartup = SafeLaunchStartup();
          showSafeMenu(safeStartup);
        }
        final chatService = ChatService(
          existingRepository: processDatabaseLease.chatRepository,
          safeLaunch: safeStartup != null,
        );
        final lease = processDatabaseLease;
        final preferences = businessPreferences;
        Future<void> openApp(SafeChatStart? safeChat) async {
          if (safeChat != null) SafeLaunchShortcut.takePending();
          UsageRecorder.instance
            ..isTemporaryConversation = chatService.isTemporaryConversation
            ..attach(lease.chatRepository.usageLedger);
          final mediaRunner = MediaGenerationRunner(
            repository: lease.mediaRepository,
            files: const MediaFileStore(),
            assistantForConversation: (id) =>
                chatService.getConversation(id)?.assistantId,
          );
          try {
            await mediaRunner.initialized;
            try {
              await mediaRunner.recoverBatchDeletions();
            } on FileSystemException catch (error) {
              stderr.writeln('[CreationCleanup] ${error.message}');
            }
            // Best-effort trim of archived restore runs after a few cold starts.
            unawaited(_pruneRestoreArchive(appDataDirectory));
            unawaited(ModelCatalogService.instance.maybeAutoRefresh());
            // Enable edge-to-edge to allow content under system bars (Android)
            SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
            // Start app (Flutter log capture is toggleable and off by default)
            runApp(
              MyApp(
                databaseLease: lease,
                safeChat: safeChat,
                mediaRunner: mediaRunner,
                chatService: chatService,
                businessPreferences: preferences,
                appDataDirectory: appDataDirectory,
                restoreOutcome: restoreOutcome?.state,
              ),
            );
          } catch (_) {
            mediaRunner.dispose();
            rethrow;
          }
        }

        if (safeStartup != null) {
          safeStartup.admit(
            SafeLaunchData(chatService, lease.businessRepository, preferences),
            openApp,
          );
        } else {
          await openApp(null);
        }
      } catch (error, stackTrace) {
        if (safeStartup == null) rethrow;
        stderr.writeln('[SafeLaunch] $error\n$stackTrace');
        runApp(
          _RestoreFailureApp(
            report: StartupFailureReport.capture(
              stage: StartupFailureStage.databaseAdmission,
              step: 'safe_launch',
              error: error,
              stackTrace: stackTrace,
            ),
          ),
        );
      }
    },
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        FlutterLogger.logPrint(line);
        parent.print(zone, line);
      },
    ),
  );
}

enum _AdmissionRecovery { none, remigrate }

/// Names must mirror HiveToSqliteMigrationService.check().
const _legacyHiveSourceNames = <String>[
  'conversations.hive',
  'messages.hive',
  'tool_events_v1.hive',
];

bool _legacyHiveSourcesExist(Directory appDataDirectory) =>
    _legacyHiveSourceNames.any(
      (name) => File('${appDataDirectory.path}/$name').existsSync(),
    );

Future<_AdmissionRecovery> _recoverFailedAdmission(
  Directory appDataDirectory,
  Object error,
) async {
  final action = await DatabaseInstallationGate.recoveryActionFor(
    appDataDirectory: appDataDirectory,
    error: error,
    legacyHiveDataPresent: _legacyHiveSourcesExist(appDataDirectory),
  );
  switch (action) {
    case DatabaseRecoveryAction.promptRemigration:
      return _AdmissionRecovery.remigrate;
    case DatabaseRecoveryAction.promptUpgrade:
    case DatabaseRecoveryAction.none:
      return _AdmissionRecovery.none;
  }
}

HiveToSqliteMigrationDecision _legacyMigrationDecision(
  Directory appDataDirectory,
) {
  return HiveToSqliteMigrationDecision(
    needsMigration: true,
    appDataDir: appDataDirectory,
    sqliteFile: File(
      '${appDataDirectory.path}/${AppDatabase.databaseFileName}',
    ),
    hiveFiles: [
      for (final name in _legacyHiveSourceNames)
        if (File('${appDataDirectory.path}/$name').existsSync())
          File('${appDataDirectory.path}/$name'),
    ],
  );
}

class _DatabaseUpgradePresentation {
  ValueNotifier<DatabaseUpgradeStage>? _progress;

  void show(DatabaseUpgradeStage stage) {
    final progress = _progress;
    if (progress != null) {
      progress.value = stage;
      return;
    }
    final notifier = ValueNotifier(stage);
    _progress = notifier;
    runApp(_StartupProgressApp.databaseUpgrade(progress: notifier));
  }

  void finish() {
    _progress?.value = DatabaseUpgradeStage.opening;
    _progress = null;
  }
}

/// Uses defaults while the user's database and settings are unavailable.
class _StartupProgressApp extends StatelessWidget {
  _StartupProgressApp.restore({
    required ValueNotifier<RestoreStartupProgress> progress,
  }) : screen = RestoreProgressScreen(progress: progress);

  _StartupProgressApp.databaseUpgrade({
    required ValueNotifier<DatabaseUpgradeStage> progress,
  }) : screen = DatabaseUpgradeProgressScreen(progress: progress);

  final Widget screen;

  @override
  Widget build(BuildContext context) {
    final palette = ThemePalettes.defaultPalette;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kelivo',
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildLightThemeForScheme(palette.light),
      darkTheme: buildDarkThemeForScheme(palette.dark),
      home: screen,
    );
  }
}

class _RestoreFailureApp extends StatelessWidget {
  const _RestoreFailureApp({
    super.key,
    required this.report,
    this.appDataDirectory,
    this.businessLease,
    this.retryRestore,
  });

  final StartupFailureReport report;
  final Directory? appDataDirectory;
  final RestoreBusinessLease? businessLease;
  final Future<void> Function()? retryRestore;

  @override
  Widget build(BuildContext context) {
    final palette = ThemePalettes.defaultPalette;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kelivo',
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildLightThemeForScheme(palette.light),
      darkTheme: buildDarkThemeForScheme(palette.dark),
      home: report.diagnosticCode == 'database_schema_too_new'
          ? UpdateRequiredScreen(diagnosticCode: report.diagnosticCode)
          : RestoreFailureScreen(
              report: report,
              restart: PlatformUtils.restartApp,
              retryRestore: retryRestore,
              appDataDirectory: appDataDirectory,
              businessLease: businessLease,
            ),
    );
  }
}

Future<void> _pruneRestoreArchive(Directory appDataDirectory) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    const key = RestoreArchivePruner.coldStartsKey;
    await RestoreArchivePruner(
      appDataDirectory: appDataDirectory,
      readColdStarts: () async => prefs.getInt(key) ?? 0,
      writeColdStarts: (count) => prefs.setInt(key, count),
    ).pruneAfterSuccessfulColdStart();
  } catch (_) {}
}

class MigrationApp extends StatelessWidget {
  const MigrationApp({super.key, required this.service, this.restoreOutcome});

  final HiveToSqliteMigrationService service;
  final RestoreReceiptState? restoreOutcome;

  @override
  Widget build(BuildContext context) {
    final palette = ThemePalettes.defaultPalette;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kelivo',
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildLightThemeForScheme(palette.light),
      darkTheme: buildDarkThemeForScheme(palette.dark),
      builder: (context, child) =>
          AppSnackBarOverlay(child: child ?? const SizedBox.shrink()),
      home: RestoreOutcomeNotice(
        outcome: restoreOutcome,
        child: HiveToSqliteMigrationPage(service: service),
      ),
    );
  }
}

/// Holds [EnvironmentManager] / [MirrorService] until [createWorkspaceStack]
/// finishes after the first frame.
class _WorkspaceStackHolder extends ChangeNotifier {
  EnvironmentManager? environmentManager;
  MirrorService? mirrors;
  EnvironmentDependencies? dependencies;

  @override
  void dispose() {
    dependencies?.dispose();
    super.dispose();
  }

  void apply(WorkspaceStack stack) {
    environmentManager = stack.environmentManager;
    mirrors = stack.mirrors;
    dependencies = stack.dependencies;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.databaseLease,
    required this.chatService,
    required this.mediaRunner,
    required this.businessPreferences,
    required this.appDataDirectory,
    this.restoreOutcome,
    this.safeChat,
  });

  final SafeChatStart? safeChat;
  final ChatDatabaseLease databaseLease;
  final ChatService chatService;
  final MediaGenerationRunner mediaRunner;
  final BusinessPreferences businessPreferences;
  final Directory appDataDirectory;
  final RestoreReceiptState? restoreOutcome;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      key: ObjectKey(chatService),
      providers: [
        Provider<BusinessRepository>.value(
          value: databaseLease.businessRepository,
        ),
        Provider<BusinessPreferences>.value(value: businessPreferences),
        ChangeNotifierProvider(
          create: (_) => UserProvider(preferences: businessPreferences),
        ),
        ChangeNotifierProvider(create: (_) => chatService),
        ChangeNotifierProvider(create: (_) => McpToolService()),
        ChangeNotifierProvider(create: (_) => ToolApprovalService()),
        ChangeNotifierProvider(create: (_) => AskUserInteractionService()),
        ChangeNotifierProvider(
          create: (ctx) => AssistantProvider(
            preferences: businessPreferences,
            chatService: ctx.read<ChatService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ConversationSearchController(
            chatService: ctx.read<ChatService>(),
            assistantProvider: ctx.read<AssistantProvider>(),
            businessPreferences: businessPreferences,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              MessageFavoritesProvider(databaseLease.chatRepository.favorites),
        ),
        ChangeNotifierProvider(
          create: (ctx) {
            final assistants = ctx.read<AssistantProvider>();
            final settings = SettingsProvider(
              businessPreferences,
              mediaOutputsSaved: mediaRunner.mediaOutputsSaved,
              onProviderModelsRetired:
                  assistants.clearModelSelectionsForProvider,
            );
            unawaited(
              settings.loaded.then((_) async {
                if (ctx.mounted) await settings.incrementAppLaunchCount();
              }),
            );
            unawaited(
              ProviderOAuthService.instance.syncOutdatedModels(settings),
            );
            return settings;
          },
        ),
        ChangeNotifierProvider.value(value: mediaRunner),
        ChangeNotifierProvider(
          create: (context) => MediaCreationController(
            runner: mediaRunner,
            settings: context.read<SettingsProvider>(),
            preferences: businessPreferences,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              InstructionInjectionProvider(preferences: businessPreferences),
        ),
        ChangeNotifierProvider(
          create: (_) => WorldBookProvider(preferences: businessPreferences),
        ),
        ChangeNotifierProvider(
          create: (_) => MemoryProviderV2(
            repository: MemoryRepository(businessPreferences),
            chatRepository: databaseLease.chatRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TagProvider(preferences: businessPreferences),
        ),
        ChangeNotifierProvider(
          create: (_) => TtsProvider(preferences: businessPreferences),
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              AsrProvider(settingsProvider: ctx.read<SettingsProvider>()),
        ),
        ChangeNotifierProvider(create: (_) => UpdateProvider()),
        ChangeNotifierProvider(
          create: (_) => QuickPhraseProvider(preferences: businessPreferences),
        ),
        ChangeNotifierProvider(
          create: (_) => InstructionInjectionGroupProvider(
            preferences: businessPreferences,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MemoryProvider(preferences: businessPreferences),
        ),
        Provider<ExtensionEntityStore>.value(
          value: databaseLease.extensionEntityStore,
        ),
        if (WorkspaceChannel.isSupportedPlatform)
          ChangeNotifierProvider(
            lazy: false,
            create: (ctx) =>
                ExternalMountsProvider(store: ctx.read<ExtensionEntityStore>()),
          ),
        ChangeNotifierProvider(
          create: (ctx) => WorkspaceProvider(
            store: ctx.read<ExtensionEntityStore>(),
            assistants: ctx.read<AssistantProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => SkillsService(
            store: ctx.read<ExtensionEntityStore>(),
            bundledAssets: rootBundle,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => EnvironmentProvider(
            preferences: businessPreferences,
            proxySettings: WorkspaceChannel.isSupportedPlatform
                ? ctx.read<SettingsProvider>()
                : null,
          ),
        ),
        ChangeNotifierProvider(create: (_) => _WorkspaceStackHolder()),
        ChangeNotifierProvider(
          create: (ctx) {
            final provider = WorkspaceRuntimeProvider();
            final extras = ctx.read<_WorkspaceStackHolder>();
            final env = ctx.read<EnvironmentProvider>();
            provider.initialization = (() async {
              try {
                final stack = await createWorkspaceStack(env: env);
                if (!ctx.mounted) {
                  stack.dependencies?.dispose();
                  return;
                }
                extras.apply(stack);
                applyWorkspaceStack(provider, stack);
              } catch (error, stackTrace) {
                debugPrint(
                  'Failed to create workspace stack: $error\n$stackTrace',
                );
              }
            })();
            unawaited(provider.initialization);
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (ctx) => McpProvider(
            preferences: businessPreferences,
            workspaceRuntime: ctx.read<WorkspaceRuntimeProvider>(),
            environment: ctx.read<EnvironmentProvider>(),
            workspaces: ctx.read<WorkspaceProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ContextUsageService(
            chatService: ctx.read<ChatService>(),
            settings: ctx.read<SettingsProvider>(),
            assistants: ctx.read<AssistantProvider>(),
            instructions: ctx.read<InstructionInjectionProvider>(),
            worldBooks: ctx.read<WorldBookProvider>(),
            memories: ctx.read<MemoryProviderV2>(),
            toolChanges: ctx.read<McpProvider>(),
          ),
        ),
        ProxyProvider<_WorkspaceStackHolder, EnvironmentManager?>(
          update: (_, extras, __) => extras.environmentManager,
        ),
        ProxyProvider<_WorkspaceStackHolder, MirrorService?>(
          update: (_, extras, __) => extras.mirrors,
        ),
        ListenableProxyProvider<
          _WorkspaceStackHolder,
          EnvironmentDependencies?
        >(update: (_, extras, __) => extras.dependencies),
        ChangeNotifierProvider(create: (_) => ToolRunRegistry()),
        ChangeNotifierProvider(
          create: (ctx) {
            final environment = ctx.read<EnvironmentProvider>();
            return TerminalSessionManager(
              loadEnvironment: () async =>
                  (await environment.loadExecutionConfig()).variables,
            );
          },
        ),
        Provider<MemoryPipelineService>(
          create: (ctx) {
            final memoryV2 = ctx.read<MemoryProviderV2>();
            return MemoryPipelineService(
              chatService: ctx.read<ChatService>(),
              repository: memoryV2.repository,
              chatRepository: memoryV2.chatRepository,
              settings: () => ctx.read<SettingsProvider>(),
              assistants: () => ctx.read<AssistantProvider>(),
              memoryV2: () => ctx.read<MemoryProviderV2>(),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (ctx) {
            final settings = ctx.read<SettingsProvider>();
            return BackupReminderProvider(
              preferences: businessPreferences,
              onDisabled: () async {
                if (settings.autoBackupEnabled) {
                  await settings.setAutomaticBackup(false);
                }
              },
            );
          },
        ),
        ChangeNotifierProvider(
          create: (ctx) => BackupProvider(
            chatService: ctx.read<ChatService>(),
            businessRepository: databaseLease.businessRepository,
            businessPreferences: businessPreferences,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => S3BackupProvider(
            chatService: ctx.read<ChatService>(),
            businessRepository: databaseLease.businessRepository,
            businessPreferences: businessPreferences,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ExternalBackupAutoProvider(
            preferences: businessPreferences,
            settings: ctx.read<SettingsProvider>(),
            reminder: ctx.read<BackupReminderProvider>(),
            webdav: ctx.read<BackupProvider>(),
            s3: ctx.read<S3BackupProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => LocalSnapshotProvider(
            appDataDirectory: appDataDirectory,
            chatService: ctx.read<ChatService>(),
            businessRepository: databaseLease.businessRepository,
            businessPreferences: businessPreferences,
            isBusy: () {
              // Never compete with a reply the user is watching, nor with a
              // backup, restore or import that is already holding the
              // database. Local-file restores also use the process-wide tracker.
              if (ChatActions.hasAnyActiveGeneration) {
                return LocalSnapshotSkipReason.generating;
              }
              if (BackupActivity.isActive ||
                  ctx.read<BackupProvider>().busy ||
                  ctx.read<S3BackupProvider>().busy) {
                return LocalSnapshotSkipReason.busy;
              }
              return null;
            },
          ),
        ),
      ],
      child: _AppView(safeChat: safeChat, restoreOutcome: restoreOutcome),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView({required this.safeChat, required this.restoreOutcome});
  final SafeChatStart? safeChat;
  final RestoreReceiptState? restoreOutcome;

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _routeObserver = RouteObserver<ModalRoute<dynamic>>();
  late final VoidCallback _detachWorkspace;
  bool _didEnsureAssistants = false;

  @override
  void initState() {
    super.initState();
    rootNavigatorKey = _navigatorKey;
    _detachWorkspace = _wireWorkspaceServices(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdates());
  }

  @override
  void dispose() {
    _detachWorkspace();
    super.dispose();
  }

  Future<void> _checkUpdates() async {
    if (!mounted) return;
    final settings = context.read<SettingsProvider>();
    await settings.loaded;
    if (!mounted) return;
    final updates = context.read<UpdateProvider>();
    try {
      await updates.initialize();
      if (!mounted) return;
      final ctx = _navigatorKey.currentState?.overlay?.context;
      if (ctx != null && ctx.mounted && updates.previousVersion != null) {
        final l = AppLocalizations.of(ctx)!;
        showAppSnackBar(
          ctx,
          message: l.appUpdateInstalled(updates.currentVersion),
          type: NotificationType.success,
          duration: const Duration(seconds: 6),
          actionLabel: l.appUpdateWhatsNew,
          onAction: () {
            if (!mounted) return;
            final current = _navigatorKey.currentState?.overlay?.context;
            if (current != null) {
              showUpdateDetails(current, whatsNew: true);
            }
          },
        );
      }
      if (settings.autoCheckAppUpdates) {
        await updates.checkForUpdates();
      }
    } catch (e) {
      debugPrint('Update initialization: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    settings.applyGlobalProxyOverridesIfNeeded();
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        // Update dynamic color capability for settings UI (avoid notify during build)
        final dynSupported = lightDynamic != null || darkDynamic != null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) settings.setDynamicColorSupported(dynSupported);
        });

        final useDyn = settings.useDynamicColor;
        final custom = settings.selectedCustomTheme;
        final palette =
            settings.themePaletteId == ThemePalettes.customPaletteId &&
                custom != null
            ? buildCustomThemePalette(custom)
            : ThemePalettes.byId(settings.themePaletteId);

        final light = buildLightThemeForScheme(
          palette.light,
          dynamicScheme: useDyn ? lightDynamic : null,
          pureBackground: settings.usePureBackground,
          layeredSurfaces: settings.useLayeredSurfaces,
        );
        final dark = buildDarkThemeForScheme(
          palette.dark,
          dynamicScheme: useDyn ? darkDynamic : null,
          pureBackground: settings.usePureBackground,
          layeredSurfaces: settings.useLayeredSurfaces,
        );
        // Resolve effective app font family (system/local alias)
        String? effectiveAppFontFamily() {
          final fam = settings.appFontFamily;
          if (fam == null || fam.isEmpty) return null;
          return fam;
        }

        final effectiveAppFont = effectiveAppFontFamily();

        // Apply user-selected app font to theme text styles and app bar
        ThemeData applyAppFont(ThemeData base) {
          if (effectiveAppFont == null || effectiveAppFont.isEmpty) {
            return base;
          }
          TextStyle? withFamily(TextStyle? s) =>
              s?.copyWith(fontFamily: effectiveAppFont);
          TextTheme apply(TextTheme t) => t.copyWith(
            displayLarge: withFamily(t.displayLarge),
            displayMedium: withFamily(t.displayMedium),
            displaySmall: withFamily(t.displaySmall),
            headlineLarge: withFamily(t.headlineLarge),
            headlineMedium: withFamily(t.headlineMedium),
            headlineSmall: withFamily(t.headlineSmall),
            titleLarge: withFamily(t.titleLarge),
            titleMedium: withFamily(t.titleMedium),
            titleSmall: withFamily(t.titleSmall),
            bodyLarge: withFamily(t.bodyLarge),
            bodyMedium: withFamily(t.bodyMedium),
            bodySmall: withFamily(t.bodySmall),
            labelLarge: withFamily(t.labelLarge),
            labelMedium: withFamily(t.labelMedium),
            labelSmall: withFamily(t.labelSmall),
          );
          final bar = base.appBarTheme;
          final appBar = bar.copyWith(
            titleTextStyle: (bar.titleTextStyle ?? const TextStyle()).copyWith(
              fontFamily: effectiveAppFont,
            ),
            toolbarTextStyle: (bar.toolbarTextStyle ?? const TextStyle())
                .copyWith(fontFamily: effectiveAppFont),
          );
          // Apply as default family to all text in ThemeData
          return base.copyWith(
            textTheme: apply(base.textTheme),
            primaryTextTheme: apply(base.primaryTextTheme),
            appBarTheme: appBar,
          );
        }

        final themedLight = applyAppFont(light);
        final themedDark = applyAppFont(dark);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Kelivo',
          navigatorKey: _navigatorKey,
          // A null locale follows the system language.
          locale: settings.appLocaleForMaterialApp,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: themedLight,
          darkTheme: themedDark,
          themeMode: settings.themeMode,
          navigatorObservers: <NavigatorObserver>[_routeObserver],
          home: RestoreOutcomeNotice(
            outcome: widget.restoreOutcome,
            child: HomePage(
              safeChat: widget.safeChat,
              routeObserver: _routeObserver,
            ),
          ),
          builder: (ctx, child) {
            final appTheme = Theme.of(ctx);
            final bright = appTheme.brightness;
            final overlay = bright == Brightness.dark
                ? const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.light,
                    statusBarBrightness: Brightness.dark,
                    systemNavigationBarColor: Colors.transparent,
                    systemNavigationBarIconBrightness: Brightness.light,
                    systemNavigationBarDividerColor: Colors.transparent,
                    systemNavigationBarContrastEnforced: false,
                  )
                : const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.dark,
                    statusBarBrightness: Brightness.light,
                    systemNavigationBarColor: Colors.transparent,
                    systemNavigationBarIconBrightness: Brightness.dark,
                    systemNavigationBarDividerColor: Colors.transparent,
                    systemNavigationBarContrastEnforced: false,
                  );
            // Ensure localized defaults (assistants and chat default title) after first frame
            if (!_didEnsureAssistants) {
              _didEnsureAssistants = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted || !ctx.mounted) return;
                try {
                  ctx.read<AssistantProvider>().ensureDefaults(ctx);
                } catch (_) {}
                try {
                  ctx.read<ChatService>().setDefaultConversationTitle(
                    AppLocalizations.of(
                      ctx,
                    )!.chatServiceDefaultConversationTitle,
                  );
                } catch (_) {}
                try {
                  ctx.read<UserProvider>().setDefaultNameIfUnset(
                    AppLocalizations.of(ctx)!.userProviderDefaultUserName,
                  );
                } catch (_) {}
              });
            }
            final l10n = AppLocalizations.of(ctx);
            if (l10n != null) {
              final backgroundSettings = ctx.watch<SettingsProvider>();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!ctx.mounted) return;
                final coordinator = MobileBackgroundCoordinator.instance;
                unawaited(
                  coordinator.configureFromSettings(
                    backgroundSettings,
                    l10n,
                    overlayProgressColor: appTheme.colorScheme.primary,
                  ),
                );
              });
            }

            final appWithOverlays = LocalSnapshotScheduler(
              child: ExternalBackupAutoScheduler(
                child: AppOverlays(child: SafeLaunchHost(child: child!)),
              ),
            );
            // Enforce app font as a default across the tree for Texts without explicit family
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlay,
              child: effectiveAppFont == null
                  ? appWithOverlays
                  : DefaultTextStyle.merge(
                      style: TextStyle(fontFamily: effectiveAppFont),
                      child: appWithOverlays,
                    ),
            );
          },
        );
      },
    );
  }
}
