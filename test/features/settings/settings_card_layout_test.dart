import 'package:Kelivo/core/providers/external_backup_auto_provider.dart';
import 'dart:io';

import 'package:Kelivo/core/providers/backup_provider.dart';
import 'package:Kelivo/core/providers/backup_reminder_provider.dart';
import 'package:Kelivo/core/providers/local_snapshot_provider.dart';
import 'package:Kelivo/core/providers/s3_backup_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/chat/chat_service.dart';
import 'package:Kelivo/features/backup/pages/backup_page.dart';
import 'package:Kelivo/features/settings/pages/network_proxy_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/theme/palettes.dart';
import 'package:Kelivo/theme/theme_factory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../support/business_test_harness.dart';

Future<SettingsProvider> _pumpPane(
  WidgetTester tester,
  Widget pane,
  Brightness brightness,
) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final business = await createBusinessTestHarness();
  final settings = SettingsProvider(business.preferences);
  await settings.loaded;
  final chat = ChatService();
  addTearDown(chat.close);
  final directory = Directory.systemTemp.createTempSync('settings_layout_');
  addTearDown(() => directory.deleteSync(recursive: true));
  final theme = brightness == Brightness.light
      ? buildLightThemeForScheme(ThemePalettes.defaultPalette.light)
      : buildDarkThemeForScheme(ThemePalettes.defaultPalette.dark);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>(create: (_) => settings),
        ChangeNotifierProvider<BackupProvider>(
          create: (_) => BackupProvider(
            chatService: chat,
            businessRepository: business.repository,
            businessPreferences: business.preferences,
          ),
        ),
        ChangeNotifierProvider<S3BackupProvider>(
          create: (_) => S3BackupProvider(
            chatService: chat,
            businessRepository: business.repository,
            businessPreferences: business.preferences,
          ),
        ),
        ChangeNotifierProvider<BackupReminderProvider>(
          create: (_) => BackupReminderProvider(
            preferences: business.preferences,
            autoLoad: false,
          ),
        ),
        ChangeNotifierProvider<LocalSnapshotProvider>(
          create: (_) => LocalSnapshotProvider(
            appDataDirectory: directory,
            chatService: chat,
            businessRepository: business.repository,
            businessPreferences: business.preferences,
            autoLoad: false,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ExternalBackupAutoProvider(
            preferences: business.preferences,
            settings: ctx.read<SettingsProvider>(),
            reminder: ctx.read<BackupReminderProvider>(),
            webdav: ctx.read<BackupProvider>(),
            s3: ctx.read<S3BackupProvider>(),
          ),
        ),
      ],
      child: MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: pane),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return settings;
}

void main() {
  for (final pane in [const NetworkProxyPage(), const BackupPage()]) {
    testWidgets('360px ${pane.runtimeType} keeps settings reachable', (
      tester,
    ) async {
      await _pumpPane(tester, pane, Brightness.light);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final scrollable = find.byType(Scrollable).first;
      await tester.drag(scrollable, const Offset(0, -420));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(1200, 900);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
