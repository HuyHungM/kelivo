import 'package:Kelivo/features/provider/pages/provider_network_page.dart';
import 'package:Kelivo/features/provider/pages/provider_custom_request_page.dart';
import 'package:Kelivo/features/provider/widgets/oauth_connection_info.dart';
import 'package:Kelivo/features/provider/widgets/provider_prompt_cache_settings.dart';
import 'package:Kelivo/shared/widgets/ios_switch.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:Kelivo/core/services/auth/provider_oauth_service.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:Kelivo/core/models/message_part.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/providers/assistant_provider.dart';
import 'package:Kelivo/features/home/services/app_control_ui.dart';
import 'package:Kelivo/features/provider/pages/oauth_provider_detail_page.dart';
import 'package:Kelivo/features/provider/pages/provider_detail_page.dart';
import 'package:Kelivo/features/provider/pages/providers_page.dart';
import 'package:Kelivo/features/provider/widgets/add_provider_sheet.dart';
import 'package:Kelivo/features/provider/widgets/import_provider_sheet.dart';
import 'package:Kelivo/features/provider/widgets/share_provider_sheet.dart';
import 'package:Kelivo/features/provider/widgets/oauth_account_card.dart';
import 'package:Kelivo/features/provider/widgets/oauth_login_panel.dart';
import 'package:Kelivo/features/provider/widgets/oauth_message_recovery.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import 'package:Kelivo/shared/widgets/ios_tile_button.dart';
import 'package:Kelivo/theme/theme_factory.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../support/business_test_harness.dart';

class _LoginChoiceService extends ProviderOAuthService {
  _LoginChoiceService({this.browserFailure = ProviderOAuthFailure.network});

  final ProviderOAuthFailure? browserFailure;
  final methods = <bool>[];
  final browserCancelled = Completer<void>();
  final browserCleanup = Completer<void>();
  void Function(OAuthLoginPrompt)? browserPrompt;

  @override
  Future<ProviderConfig> login({
    required OAuthProvider provider,
    required OAuthCancellation cancellation,
    required void Function(OAuthLoginPrompt) onPrompt,
    String? providerId,
    bool deviceCode = true,
    Future<bool> Function(Uri)? launcher,
  }) async {
    methods.add(deviceCode);
    if (!deviceCode) {
      if (browserFailure case final failure?) {
        throw ProviderOAuthException(failure);
      }
      browserPrompt = onPrompt;
      onPrompt(
        OAuthLoginPrompt(
          url: Uri.parse('https://auth.openai.com/oauth/authorize'),
          browserAuthorization: true,
        ),
      );
      await cancellation.whenCancelled;
      browserCancelled.complete();
      await browserCleanup.future;
      // A result that arrives after cancellation must not finish the panel.
      return ProviderConfig(
        id: 'old-browser-result',
        name: 'ChatGPT',
        enabled: true,
        apiKey: '',
        baseUrl: OAuthProvider.chatgpt.baseUrl,
        providerType: ProviderKind.openai,
        oauthProvider: OAuthProvider.chatgpt,
      );
    }
    onPrompt(
      OAuthLoginPrompt(
        url: Uri.parse('https://auth.openai.com/codex/device'),
        userCode: 'TEST-CODE',
      ),
    );
    await cancellation.whenCancelled;
    cancellation.check();
    throw StateError('unreachable');
  }
}

class _SavingNousSettings extends Fake implements SettingsProvider {
  final save = Completer<void>();
  @override
  final providerConfigs = {
    nousProviderId: ProviderConfig.defaultsFor(nousProviderId),
  };
  @override
  bool hasPendingProviderAuth(String key) => !save.isCompleted;
  @override
  Future<void> setProviderConfig(String key, ProviderConfig config) async {
    await save.future;
    providerConfigs[key] = config;
  }
}

class _NousLoginService extends ProviderOAuthService {
  _NousLoginService()
    : super(
        clientFactory: (_) => MockClient(
          (request) async => http.Response(
            jsonEncode(
              request.url.path.endsWith('/token')
                  ? {
                      'access_token': 'mock-access',
                      'refresh_token': 'mock-refresh',
                      'expires_in': 3600,
                    }
                  : {
                      'device_code': 'test-device',
                      'user_code': 'TEST-CODE',
                      'verification_uri':
                          'https://portal.nousresearch.com/device',
                      'verification_uri_complete':
                          'https://portal.nousresearch.com/device?user_code=TEST-CODE',
                      'expires_in': 120,
                      'interval': 10,
                    },
            ),
            200,
          ),
        ),
      );

  bool? usedDeviceCode;
  Uri? opened;
  int syncs = 0;

  @override
  Future<void> syncModels(
    String id, {
    bool checkLatestCodexVersion = false,
  }) async {
    syncs++;
  }

  @override
  Future<ProviderConfig> login({
    required OAuthProvider provider,
    required OAuthCancellation cancellation,
    required void Function(OAuthLoginPrompt) onPrompt,
    String? providerId,
    bool deviceCode = true,
    Future<bool> Function(Uri)? launcher,
  }) {
    usedDeviceCode = deviceCode;
    return super.login(
      provider: provider,
      providerId: providerId,
      cancellation: cancellation,
      onPrompt: onPrompt,
      deviceCode: deviceCode,
      launcher: (uri) async {
        opened = uri;
        return true;
      },
    );
  }
}

class _DetailService extends ProviderOAuthService {
  final usage = ProviderUsageSnapshot(
    windows: const [
      ProviderUsageWindow(id: 'weekly', label: 'Weekly window', usedPercent: 6),
    ],
    fetchedAt: DateTime(2026, 9, 14, 10, 30),
  );
  int syncCalls = 0;
  Completer<void>? syncGate;
  @override
  Future<ProviderUsageSnapshot> fetchUsage(ProviderConfig original) async =>
      usage;
  @override
  ProviderUsageSnapshot? cachedUsage(ProviderConfig config) => usage;
  @override
  Future<void> syncModels(
    String id, {
    bool checkLatestCodexVersion = false,
  }) async {
    syncCalls++;
    await syncGate?.future;
  }
}

class _SavingLoginService extends _DetailService {
  var save = Completer<ProviderConfig>();

  @override
  Future<ProviderConfig> login({
    required OAuthProvider provider,
    required OAuthCancellation cancellation,
    required void Function(OAuthLoginPrompt) onPrompt,
    String? providerId,
    bool deviceCode = true,
    Future<bool> Function(Uri)? launcher,
  }) => save.future;
}

class _ClaudeLoginService extends _DetailService {
  final submitted = <String>[];
  final completed = Completer<void>();

  @override
  Future<ProviderConfig> login({
    required OAuthProvider provider,
    required OAuthCancellation cancellation,
    required void Function(OAuthLoginPrompt) onPrompt,
    String? providerId,
    bool deviceCode = true,
    Future<bool> Function(Uri)? launcher,
  }) async {
    expect(provider, OAuthProvider.claude);
    expect(deviceCode, isFalse);
    onPrompt(
      OAuthLoginPrompt(
        url: Uri.parse('https://claude.ai/oauth/authorize'),
        browserAuthorization: true,
        submitAuthorizationCode: (value) {
          submitted.add(value);
          if (value != 'valid-code') return false;
          completed.complete();
          return true;
        },
      ),
    );
    await completed.future;
    return ProviderConfig(
      id: 'claude-new',
      name: 'Claude',
      enabled: true,
      apiKey: '',
      baseUrl: OAuthProvider.claude.baseUrl,
      providerType: ProviderKind.claude,
      oauthProvider: provider,
      oauthCredentials: ProviderOAuthCredentials(
        accessToken: 'token',
        refreshToken: 'refresh',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
        sessionId: 'session',
        email: 'claude@example.com',
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SettingsProvider settings;
  setUp(() async {
    settings = SettingsProvider(createBusinessTestPreferences());
    await settings.loaded;
    await settings.setProviderConfig(
      'oauth-test',
      ProviderConfig(
        id: 'oauth-test',
        name: 'ChatGPT',
        enabled: true,
        apiKey: '',
        baseUrl: OAuthProvider.chatgpt.baseUrl,
        oauthProvider: OAuthProvider.chatgpt,
        providerType: ProviderKind.openai,
      ),
    );
  });
  tearDown(() => settings.dispose());

  Widget app(Widget child, {Brightness brightness = Brightness.light}) {
    final theme = brightness == Brightness.dark
        ? buildDarkTheme(null)
        : buildLightTheme(null);
    return ChangeNotifierProvider.value(
      value: settings,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme.copyWith(
          textTheme: theme.textTheme.apply(fontFamily: 'OAuth QA'),
          appBarTheme: theme.appBarTheme.copyWith(
            titleTextStyle:
                (theme.appBarTheme.titleTextStyle ??
                        theme.textTheme.titleLarge!)
                    .copyWith(fontFamily: 'OAuth QA'),
          ),
        ),
        home: Scaffold(body: child),
      ),
    );
  }

  Future<void> snapshot(WidgetTester tester, GlobalKey key, String name) async {
    const directory = String.fromEnvironment('OAUTH_QA_DIR');
    if (directory.isEmpty) return;
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await Directory(directory).create(recursive: true);
      await File(
        '$directory/$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'account usage renders on narrow screens in ${brightness.name}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        const directory = String.fromEnvironment('OAUTH_QA_DIR');
        if (directory.isNotEmpty) {
          await tester.runAsync(() async {
            final icons = FontLoader('packages/lucide_icons_flutter/Lucide')
              ..addFont(
                rootBundle.load(
                  'packages/lucide_icons_flutter/assets/lucide.ttf',
                ),
              );
            await icons.load();
            final font = File('/System/Library/Fonts/Supplemental/Arial.ttf');
            if (await font.exists()) {
              final loader = FontLoader('OAuth QA')
                ..addFont(
                  font.readAsBytes().then((data) => ByteData.sublistView(data)),
                );
              await loader.load();
            }
          });
        }
        final key = GlobalKey();
        var expanded = false;
        await tester.pumpWidget(
          app(
            RepaintBoundary(
              key: key,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: StatefulBuilder(
                  builder: (context, setState) => OAuthAccountCard(
                    avatar: const Icon(LucideIcons.bot, size: 40),
                    name: 'ChatGPT',
                    email: 'a.long.account.name@example.com',
                    plan: 'ChatGPT Plus',
                    usage: ProviderUsageSnapshot(
                      fetchedAt: DateTime(2026, 9, 13, 12),
                      allowed: true,
                      limitReached: false,
                      resetCredits: 2,
                      windows: [
                        ProviderUsageWindow(
                          id: 'primary',
                          duration: const Duration(hours: 5),
                          usedPercent: 62,
                          resetsAt: DateTime(2026, 9, 14, 5),
                        ),
                        const ProviderUsageWindow(
                          id: 'secondary',
                          duration: Duration(days: 7),
                        ),
                      ],
                    ),
                    showDetails: expanded,
                    onRefresh: () {},
                    onDetails: () => setState(() => expanded = !expanded),
                  ),
                ),
              ),
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Used 62%'), findsOneWidget);
        expect(find.text('Available usage resets: 2'), findsOneWidget);
        expect(find.text('—'), findsOneWidget);
        await tester.tap(find.text('Usage details'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Resets'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await snapshot(tester, key, 'oauth-account-${brightness.name}');
      },
    );
  }

  testWidgets(
    'Kimi quota failure keeps the account connected and displays the server reason',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cfg = settings.providerConfigs['oauth-test']!.copyWith(
        name: 'Kimi Code',
        oauthProvider: OAuthProvider.kimi,
        oauthCredentials: ProviderOAuthCredentials(
          accessToken: 'access',
          refreshToken: 'refresh',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
          sessionId: 'session',
        ),
      );
      await tester.runAsync(() => settings.setProviderConfig(cfg.id, cfg));
      var calls = 0;
      final service = ProviderOAuthService(
        clientFactory: (_) => MockClient((_) async {
          calls++;
          return http.Response(
            jsonEncode({
              'code': 'resource_exhausted',
              'message': 'insufficient balance',
              'details': [
                {
                  'debug': {
                    'reason': 'REASON_QUOTA_EXCEEDED',
                    'localizedMessage': {'message': 'Credits used up.'},
                  },
                },
              ],
            }),
            429,
          );
        }),
      )..bind(settings);
      await tester.pumpWidget(
        app(OAuthProviderDetailPage(providerId: cfg.id, service: service)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Connected'), findsOneWidget);
      expect(
        find.textContaining('This account has no available quota.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('HTTP 429 / resource_exhausted'),
        findsOneWidget,
      );
      expect(find.textContaining('insufficient balance'), findsOneWidget);
      expect(find.textContaining('Check your network'), findsNothing);
      expect(calls, 1);
      expect(
        settings.providerConfigs[cfg.id]!.oauthCredentials!.requiresLogin,
        false,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'account login is the fourth add tab and offers all five providers',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: app(
            Builder(
              builder: (context) => Center(
                child: IosTileButton(
                  label: 'Add',
                  icon: LucideIcons.plus,
                  onTap: () => showAddProviderSheet(context),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('OpenAI'), findsWidgets);
      await tester.tap(find.text('Accounts'));
      await tester.pumpAndSettle();
      expect(find.text('ChatGPT'), findsOneWidget);
      expect(find.text('Grok'), findsOneWidget);
      expect(find.text('Kimi Code'), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byType(OAuthLoginPanel),
          matching: find.text('Claude'),
        ),
        findsOneWidget,
      );
      expect(find.text('Nous Research'), findsOneWidget);
      expect(find.text('Hermes'), findsOneWidget);
      expect(find.text('Log in'), findsNWidgets(5));
      expect(find.text('Use device code'), findsNothing);
      expect(find.text('API Key'), findsNothing);
      expect(tester.takeException(), isNull);
      await snapshot(tester, key, 'oauth-add-accounts');
    },
  );

  testWidgets(
    'Nous opens the complete device URL and shows the manual URL and code',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final service = _NousLoginService()..bind(settings);
      addTearDown(service.dispose);
      await tester.pumpWidget(
        app(OAuthLoginPanel(provider: OAuthProvider.nous, service: service)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(service.usedDeviceCode, isTrue);
      expect(
        service.opened.toString(),
        'https://portal.nousresearch.com/device?user_code=TEST-CODE',
      );
      expect(
        find.text('https://portal.nousresearch.com/device'),
        findsOneWidget,
      );
      expect(find.text('TEST-CODE'), findsOneWidget);
      expect(find.text('Open authorization page'), findsOneWidget);
      expect(find.text('Use device code'), findsNothing);
      await tester.tap(find.text('Cancel authorization'));
      await tester.pumpAndSettle();
      expect(find.text('TEST-CODE'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final fail in [false, true]) {
    testWidgets(
      'Nous stops offering cancel once the grant save starts, failed=$fail',
      (tester) async {
        final paused = _SavingNousSettings();
        final service = _NousLoginService()..bind(paused);
        addTearDown(service.dispose);
        final connected = <String>[];
        await tester.pumpWidget(
          app(
            OAuthLoginPanel(
              provider: OAuthProvider.nous,
              providerId: nousProviderId,
              service: service,
              onConnected: (config) => connected.add(config.id),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(OAuthLoginPanel)),
        )!;
        await tester.tap(find.text(l.oauthRelogin));
        await tester.pumpAndSettle();
        expect(find.text(l.oauthCancel), findsOneWidget);
        await tester.pump(const Duration(seconds: 10));
        await tester.pump();
        expect(find.text(l.oauthCancel), findsNothing);
        expect(find.text(l.oauthSaving), findsOneWidget);
        expect(find.text('TEST-CODE'), findsNothing);
        expect(connected, isEmpty);
        expect(service.syncs, 0);
        if (fail) {
          paused.save.completeError(StateError('save failed'));
        } else {
          paused.save.complete();
        }
        await tester.pumpAndSettle();
        expect(find.text(l.oauthSaving), findsNothing);
        expect(
          find.text(fail ? l.oauthNetworkError : l.oauthConnected),
          findsOneWidget,
        );
        expect(connected, fail ? isEmpty : [nousProviderId]);
        expect(service.syncs, fail ? 0 : 1);
      },
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'browser failure can switch to device code in ${brightness.name}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final service = _LoginChoiceService();
        addTearDown(service.dispose);
        final key = GlobalKey();
        await tester.pumpWidget(
          app(
            RepaintBoundary(
              key: key,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: OAuthLoginPanel(
                  provider: OAuthProvider.chatgpt,
                  service: service,
                ),
              ),
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Use device code'), findsNothing);
        await tester.tap(find.text('Log in'));
        await tester.pumpAndSettle();
        expect(service.methods, [false]);
        expect(find.text('Use device code'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await snapshot(
          tester,
          key,
          'oauth-browser-fallback-${brightness.name}',
        );
        await tester.tap(find.text('Use device code'));
        await tester.pumpAndSettle();
        expect(service.methods, [false, true]);
        expect(find.text('TEST-CODE'), findsOneWidget);
        await tester.tap(find.text('Cancel authorization'));
        await tester.pumpAndSettle();
        expect(find.text('Use device code'), findsNothing);
        expect(find.text('TEST-CODE'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'waiting browser login switches only after cancellation settles and ignores its late result',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _LoginChoiceService(browserFailure: null);
      addTearDown(service.dispose);
      var connected = 0;
      final key = GlobalKey();
      await tester.pumpWidget(
        app(
          RepaintBoundary(
            key: key,
            child: OAuthLoginPanel(
              provider: OAuthProvider.chatgpt,
              service: service,
              onConnected: (_) => connected++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Use device code'), findsOneWidget);
      await snapshot(tester, key, 'oauth-browser-waiting');
      await tester.tap(find.text('Use device code'));
      await tester.pumpAndSettle();
      expect(service.browserCancelled.isCompleted, true);
      expect(service.methods, [false]);
      await tester.tap(find.text('Use device code'));
      await tester.pumpAndSettle();
      expect(service.methods, [false]);

      service.browserCleanup.complete();
      await tester.pumpAndSettle();
      expect(service.methods, [false, true]);
      expect(find.text('TEST-CODE'), findsOneWidget);
      expect(find.text('Use device code'), findsNothing);
      expect(connected, 0);
      service.browserPrompt!(
        OAuthLoginPrompt(
          url: Uri.parse('https://auth.openai.com/oauth/authorize'),
          userCode: 'OLD-CODE',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('TEST-CODE'), findsOneWidget);
      expect(find.text('OLD-CODE'), findsNothing);
      await tester.tap(find.text('Cancel authorization'));
      await tester.pumpAndSettle();
      expect(find.text('Use device code'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final leavePage in [false, true]) {
    testWidgets(
      '${leavePage ? 'leaving the page' : 'cancelling'} while switching does not start device login',
      (tester) async {
        final service = _LoginChoiceService(browserFailure: null);
        addTearDown(service.dispose);
        await tester.pumpWidget(
          app(
            OAuthLoginPanel(provider: OAuthProvider.chatgpt, service: service),
          ),
        );
        await tester.tap(find.text('Log in'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Use device code'));
        await tester.pumpAndSettle();
        if (leavePage) {
          await tester.pumpWidget(app(const SizedBox.shrink()));
        } else {
          await tester.tap(find.text('Cancel authorization'));
        }
        service.browserCleanup.complete();
        await tester.pumpAndSettle();
        expect(service.methods, [false]);
        expect(find.text('TEST-CODE'), findsNothing);
        expect(find.text('Use device code'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('closing the native browser still offers device login', (
    tester,
  ) async {
    final service = _LoginChoiceService(
      browserFailure: ProviderOAuthFailure.cancelled,
    );
    addTearDown(service.dispose);
    await tester.pumpWidget(
      app(OAuthLoginPanel(provider: OAuthProvider.chatgpt, service: service)),
    );
    expect(find.text('Use device code'), findsNothing);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Use device code'), findsOneWidget);
    await tester.tap(find.text('Use device code'));
    await tester.pumpAndSettle();
    expect(service.methods, [false, true]);
    expect(find.text('TEST-CODE'), findsOneWidget);
    await tester.tap(find.text('Cancel authorization'));
    await tester.pumpAndSettle();
    expect(find.text('Use device code'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final outcome in ['success', 'rollback', 'late rollback']) {
    testWidgets('Nous first login waits for the save: $outcome', (
      tester,
    ) async {
      const id = 'Nous Research';
      final service = _SavingLoginService();
      addTearDown(service.dispose);
      await tester.pumpWidget(
        app(OAuthProviderDetailPage(providerId: id, service: service)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log in again'));
      // Publish the optimistic settings snapshot while login awaits persistence.
      final before = settings.getProviderConfig(id);
      final connected = before.copyWith(
        oauthCredentials: ProviderOAuthCredentials(
          accessToken: 'test-access',
          refreshToken: 'test-refresh',
          expiresAt: DateTime.utc(2100),
          sessionId: 'test-session',
        ),
      );
      await tester.runAsync(() => settings.setProviderConfig(id, connected));
      await tester.pumpAndSettle();
      expect(settings.getProviderConfig(id).oauthCredentials, isNotNull);
      expect(service.syncCalls, 0);
      expect(find.byType(OAuthLoginPanel), findsOneWidget);
      final l = AppLocalizations.of(
        tester.element(find.byType(OAuthProviderDetailPage)),
      )!;
      if (outcome == 'success') {
        service.save.complete(connected);
      } else {
        if (outcome == 'rollback') {
          await tester.runAsync(() => settings.setProviderConfig(id, before));
        }
        service.save.completeError(StateError('save failed'));
        if (outcome == 'late rollback') {
          // Another provider write can keep the optimistic credentials visible.
          await tester.pumpAndSettle();
          expect(settings.getProviderConfig(id).oauthCredentials, isNotNull);
          expect(find.text(l.oauthNetworkError), findsOneWidget);
          expect(find.byType(OAuthAccountCard), findsNothing);
          expect(service.syncCalls, 0);
          await tester.runAsync(() => settings.setProviderConfig(id, before));
        }
      }
      await tester.pumpAndSettle();
      if (outcome == 'success') {
        expect(service.syncCalls, 1);
        expect(find.byType(OAuthAccountCard), findsOneWidget);
      } else {
        expect(settings.getProviderConfig(id).oauthCredentials, isNull);
        expect(service.syncCalls, 0);
        expect(find.text(l.oauthNetworkError), findsOneWidget);
      }
      if (outcome == 'late rollback') {
        service.save = Completer<ProviderConfig>();
        await tester.tap(find.text(l.oauthRelogin));
        await tester.pump();
        expect(find.text(l.oauthNetworkError), findsNothing);
        await tester.runAsync(() => settings.setProviderConfig(id, connected));
        service.save.complete(connected);
        await tester.pumpAndSettle();
        expect(service.syncCalls, 1);
        expect(find.byType(OAuthAccountCard), findsOneWidget);
      }
    });
  }

  testWidgets(
    'Nous app-control navigation opens the OAuth page, including old key actions',
    (tester) async {
      await tester.pumpWidget(app(const Text('home')));
      openAppControlPage(
        tester.element(find.text('home')),
        'providers',
        providerId: 'Nous Research',
      );
      await tester.pumpAndSettle();
      expect(find.byType(OAuthProviderDetailPage), findsOneWidget);
      expect(find.byType(ProviderDetailPage), findsNothing);
      expect(find.text('Log in again'), findsOneWidget);
    },
  );

  testWidgets(
    'Nous conflicts offer neither API key nor OAuth login via provider settings',
    (tester) async {
      for (final (id, config) in [
        ('Nous Research', ProviderConfig.defaultsFor('OpenAI Custom')),
        ('OpenCode Free', ProviderConfig.defaultsFor('Nous Research')),
      ]) {
        await tester.runAsync(
          () => settings.setProviderConfig(
            id,
            config.copyWith(id: id, name: id, enabled: true),
          ),
        );
        await tester.pumpWidget(app(const ProvidersPage()));
        await tester.pumpAndSettle();
        final row = find
            .ancestor(of: find.text(id).first, matching: find.byType(Row))
            .first;
        expect(
          find.descendant(of: row, matching: find.text('ON')),
          findsOneWidget,
        );
        await tester.tap(find.text(id).first);
        await tester.pumpAndSettle();
        expect(find.byType(ProviderDetailPage), findsNothing);
        expect(find.byType(OAuthLoginPanel), findsNothing);
        expect(find.text('API Key'), findsNothing);
        expect(find.byType(IosSwitch), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets(
    'Nous conflict can only be disabled on Android and clears its own selections',
    (tester) async {
      const id = 'Nous Research';
      final account = ProviderConfig.defaultsFor(
        id,
      ).copyWith(id: 'oauth_nous_saved', enabled: true, models: ['hermes']);
      final assistants = (await tester.runAsync(() async {
        await settings.setProviderConfig(account.id, account);
        await settings.setProviderConfig(id, account);
        await settings.setCurrentModel(id, 'hermes');
        final provider = AssistantProvider(
          preferences: createBusinessTestPreferences(),
        );
        await provider.loaded;
        final aid = await provider.addAssistant(name: 'Assistant');
        await provider.updateAssistant(
          provider
              .getById(aid)!
              .copyWith(chatModelProvider: id, chatModelId: 'hermes'),
        );
        return provider;
      }))!;
      addTearDown(assistants.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: assistants,
          child: app(
            const OAuthMessageRecovery(
              error: ProviderAuthErrorPart(providerId: id),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Log in again'), findsNothing);
      await tester.tap(find.text('View account details'));
      await tester.pumpAndSettle();
      final toggle = find.byType(IosSwitch);
      expect(find.byType(OAuthLoginPanel), findsNothing);
      expect(find.byType(OAuthAccountCard), findsNothing);
      expect(find.byType(OAuthConnectionInfo), findsNothing);
      expect(find.byType(EditableText), findsNothing);
      expect(tester.widget<IosSwitch>(toggle).value, isTrue);
      await tester.runAsync(() async {
        final cleared = Completer<void>();
        void onCleared() {
          if (!cleared.isCompleted &&
              !assistants.assistants.any((a) => a.chatModelProvider == id)) {
            cleared.complete();
          }
        }

        assistants.addListener(onCleared);
        try {
          await tester.tap(toggle);
          await cleared.future.timeout(const Duration(seconds: 5));
        } finally {
          assistants.removeListener(onCleared);
        }
      });
      await tester.pumpAndSettle();
      expect(settings.currentModelKey, isNull);
      expect(settings.getProviderConfig(id).enabled, isFalse);
      expect(settings.getProviderConfig(id).models, isEmpty);
      expect(settings.getProviderConfig(id).toJson()['models'], ['hermes']);
      expect(settings.getProviderConfig(account.id).toJson(), account.toJson());
      expect(tester.widget<IosSwitch>(toggle).value, isFalse);
      expect(tester.widget<IosSwitch>(toggle).onChanged, isNull);
      expect(find.byType(OAuthLoginPanel), findsNothing);
    },
  );

  testWidgets(
    'Nous share import rejects an incompatible ID before assigning a new ID',
    (tester) async {
      await tester.pumpWidget(app(const Text('home')));
      final context = tester.element(find.text('home'));
      final nous = ProviderConfig.defaultsFor('Nous Research');
      final conflict = encodeProviderConfig(nous.copyWith(id: 'OpenCode Free'));
      await tester.runAsync(
        () => expectLater(
          importProvidersFromText(context, conflict),
          throwsFormatException,
        ),
      );
      final added = await tester.runAsync(
        () => importProvidersFromText(context, encodeProviderConfig(nous)),
      );
      expect(added!.single, startsWith('oauth_nous_'));
      expect(
        settings.getProviderConfig(added.single).oauthProvider,
        OAuthProvider.nous,
      );
    },
  );

  testWidgets(
    'Nous connection details show only the validated, read-only endpoint',
    (tester) async {
      final config = settings.getProviderConfig('Nous Research');
      const welcome = 'https://welcome-api.nousresearch.com/v1';
      for (final (saved, displayed) in [
        ('$welcome/', welcome),
        ('https://other.example/v1', OAuthProvider.nous.baseUrl),
      ]) {
        await tester.pumpWidget(
          app(OAuthConnectionInfo(config: config.copyWith(baseUrl: saved))),
        );
        expect(find.text(displayed), findsOneWidget);
        expect(find.byType(EditableText), findsNothing);
      }
    },
  );

  testWidgets(
    'OAuth detail is separate from API key forms and reveals a copyable endpoint',
    (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => IosTileButton(
              label: 'Open',
              icon: LucideIcons.user,
              onTap: () => showOAuthProviderDetails(context, 'oauth-test'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('API Key'), findsNothing);
      expect(find.text('Log in'), findsNothing);
      expect(find.text('Log in again'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Connection details'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Connection details'));
      await tester.pumpAndSettle();
      expect(find.text(OAuthProvider.chatgpt.baseUrl), findsOneWidget);
      expect(find.text('Log out'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(LucideIcons.pencil));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(TextField),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(find.byType(TextField), 'My account');
      await tester.pumpAndSettle();
      expect(settings.providerConfigs['oauth-test']!.name, 'My account');
      expect(tester.takeException(), isNull);
    },
  );

  for (final wide in [false]) {
    testWidgets('connected account detail layout wide=$wide', (tester) async {
      tester.view.physicalSize = wide
          ? const Size(800, 760)
          : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cfg = settings.providerConfigs['oauth-test']!.copyWith(
        models: ['gpt-5.4', 'gpt-5.4-mini'],
        oauthCredentials: ProviderOAuthCredentials(
          accessToken: 'access',
          refreshToken: 'refresh',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
          sessionId: 'session',
          accountId: 'workspace',
          email: 'account@example.com',
          plan: 'Plus',
        ),
      );
      await tester.runAsync(() => settings.setProviderConfig(cfg.id, cfg));
      final service = ProviderOAuthService(
        clientFactory: (_) => MockClient(
          (_) async => http.Response(
            jsonEncode({
              'rate_limit': {
                'primary_window': {
                  'used_percent': 62,
                  'limit_window_seconds': 18000,
                },
                'secondary_window': {
                  'used_percent': 41,
                  'limit_window_seconds': 604800,
                },
              },
            }),
            200,
          ),
        ),
      )..bind(settings);
      final key = GlobalKey();
      await tester.pumpWidget(
        app(
          RepaintBoundary(
            key: key,
            child: OAuthProviderDetailPage(
              providerId: cfg.id,
              service: service,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('account@example.com'), findsOneWidget);
      expect(find.text('Used 62%'), findsOneWidget);
      expect(find.text('API Key'), findsNothing);
      expect(tester.takeException(), isNull);
      await snapshot(
        tester,
        key,
        wide ? 'oauth-wide-detail' : 'oauth-mobile-detail',
      );
    });
  }

  Future<ProviderConfig> connectedDetail(WidgetTester tester) async {
    final config = settings.providerConfigs['oauth-test']!.copyWith(
      name: 'Grok',
      oauthProvider: OAuthProvider.grok,
      baseUrl: OAuthProvider.grok.baseUrl,
      proxyEnabled: true,
      proxyHost: '127.0.0.1',
      proxyPort: '8080',
      customHeaders: [
        {'name': 'X-Region', 'value': 'local'},
      ],
      models: ['grok-4.20-0309-reasoning', 'grok-4.20-0309-non-reasoning'],
      modelOverrides: {
        'grok-4.20-0309-reasoning': {
          'oauthProtocol': 'openai',
          'abilities': ['tool', 'reasoning'],
          'reasoning': {
            'dialect': 'openaiResponsesReasoning',
            'levels': ['low', 'high'],
          },
        },
      },
      oauthCredentials: ProviderOAuthCredentials(
        accessToken: 'access-secret',
        refreshToken: 'refresh-secret',
        expiresAt: DateTime(2030),
        sessionId: 'session',
        accountId: 'account-id',
        email: 'account@example.com',
      ),
    );
    await tester.runAsync(() => settings.setProviderConfig(config.id, config));
    return config;
  }

  for (final (label, width, scale) in [
    ('phone', 390.0, 1.0),
    ('tablet', 1400.0, 2.0),
  ]) {
    testWidgets('OAuth model switches retain the catalog on Android $label', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width * scale, 844 * scale);
      tester.view.devicePixelRatio = scale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final config = (await connectedDetail(tester)).copyWith(
        name: 'ChatGPT',
        oauthProvider: OAuthProvider.chatgpt,
        models: ['gpt-6-sol', 'gpt-6.1-sol'],
      );
      await tester.runAsync(() async {
        await settings.setProviderConfig(config.id, config);
        await settings.setCurrentModel(config.id, 'gpt-6-sol');
      });
      final assistants = (await tester.runAsync(() async {
        final assistantPreferences = createBusinessTestPreferences();
        await assistantPreferences.load();
        await assistantPreferences.setString(
          'assistants_v1',
          jsonEncode([
            {
              'id': 'a',
              'name': 'Assistant',
              'chatModelProvider': config.id,
              'chatModelId': 'gpt-6-sol',
            },
            {
              'id': 'b',
              'name': 'Other assistant',
              'chatModelProvider': config.id,
              'chatModelId': 'gpt-6.1-sol',
            },
          ]),
        );
        final provider = AssistantProvider(preferences: assistantPreferences);
        await provider.loaded;
        return provider;
      }))!;
      addTearDown(assistants.dispose);
      final service = _DetailService();
      addTearDown(service.dispose);
      final key = GlobalKey();
      Widget detail() => ChangeNotifierProvider<AssistantProvider>.value(
        value: assistants,
        child: app(
          RepaintBoundary(
            key: key,
            child: OAuthProviderDetailPage(
              providerId: config.id,
              service: service,
            ),
          ),
        ),
      );
      await tester.pumpWidget(detail());
      await tester.pumpAndSettle();
      final toggle = find.byKey(
        const ValueKey('oauth-model-enabled-gpt-6-sol'),
      );
      await tester.ensureVisible(toggle);
      await tester.runAsync(() async {
        final cleared = Completer<void>();
        void onCleared() {
          if (assistants.getById('a')!.chatModelId == null &&
              !cleared.isCompleted) {
            cleared.complete();
          }
        }

        assistants.addListener(onCleared);
        try {
          await tester.tap(toggle);
          await cleared.future.timeout(const Duration(seconds: 5));
        } finally {
          assistants.removeListener(onCleared);
        }
      });
      await tester.pumpAndSettle();
      expect(settings.getProviderConfig(config.id).enabledModels, [
        'gpt-6.1-sol',
      ]);
      expect(settings.currentModelId, isNull);
      expect(assistants.getById('a')!.chatModelId, isNull);
      expect(assistants.getById('b')!.chatModelId, 'gpt-6.1-sol');
      expect(find.text('gpt-6-sol'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(tester.widget<IosSwitch>(toggle).value, isFalse);
      await snapshot(tester, key, 'oauth-model-selection-$label');

      // Reopening the real detail page must still expose the disabled model.
      await tester.pumpWidget(app(const SizedBox()));
      await tester.pumpWidget(detail());
      await tester.pumpAndSettle();
      expect(tester.widget<IosSwitch>(toggle).value, isFalse);
      await tester.ensureVisible(toggle);
      await tester.runAsync(() => tester.tap(toggle));
      await tester.pumpAndSettle();
      expect(
        settings.getProviderConfig(config.id).enabledModels,
        config.models,
      );
      expect(find.text('2/2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'mobile OAuth opens network and custom request pages through More ${brightness.name}',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final config = await connectedDetail(tester);
        final service = _DetailService();
        addTearDown(service.dispose);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: app(
              OAuthProviderDetailPage(providerId: config.id, service: service),
              brightness: brightness,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(OAuthProviderDetailPage)),
        )!;
        expect(find.byType(TabBar), findsNothing);
        expect(find.byIcon(LucideIcons.arrowLeft), findsOneWidget);
        expect(
          tester.widget<Text>(find.text('Grok').first).style!.fontSize,
          16,
        );
        expect(find.byKey(const ValueKey('oauth-sync-models')), findsOneWidget);
        final syncIcon = tester.widget<Icon>(
          find.descendant(
            of: find.byKey(const ValueKey('oauth-sync-models')),
            matching: find.byType(Icon),
          ),
        );
        expect(syncIcon.icon, LucideIcons.refreshCw);
        expect(
          tester.widget<Icon>(find.byIcon(LucideIcons.chevronDown)).color,
          tester
              .widget<Icon>(find.byIcon(LucideIcons.chevronRight).first)
              .color,
        );
        await snapshot(tester, key, 'oauth-mobile-unified-${brightness.name}');
        final more = find.text(l.providerDetailPageMore);
        await tester.scrollUntilVisible(more, 200);
        final network = find.text(l.providerDetailPageNetworkTab);
        expect(network, findsNothing);
        expect(find.text(l.providerDetailPageCustomRequestTitle), findsNothing);
        await tester.tap(more);
        await tester.pumpAndSettle();
        expect(find.text(l.requestBudgetTitle), findsOneWidget);
        expect(find.text(l.providerPricingEntry), findsOneWidget);
        await tester.tap(network);
        await tester.pumpAndSettle();
        expect(find.byType(ProviderNetworkPage), findsOneWidget);
        expect(find.byIcon(LucideIcons.arrowLeft), findsOneWidget);
        final port = find.byWidgetPredicate(
          (widget) => widget is TextField && widget.controller?.text == '8080',
        );
        await tester.enterText(port, '7891');
        await tester.pumpAndSettle();
        expect(settings.providerConfigs[config.id]!.proxyPort, '7891');
        await snapshot(tester, key, 'oauth-mobile-network-${brightness.name}');
        await tester.tap(find.byIcon(LucideIcons.arrowLeft));
        await tester.pumpAndSettle();
        final custom = find.text(l.providerDetailPageCustomRequestTitle);
        await tester.tap(custom);
        await tester.pumpAndSettle();
        expect(find.byType(ProviderCustomRequestPage), findsOneWidget);
        await tester.enterText(
          find.byKey(const ValueKey('provider-custom-header-value-0')),
          'mobile',
        );
        await tester.pumpAndSettle();
        final saved = settings.providerConfigs[config.id]!;
        expect(saved.customHeaders.single['value'], 'mobile');
        expect(
          saved.oauthCredentials!.sessionId,
          config.oauthCredentials!.sessionId,
        );
        expect(saved.modelOverrides, config.modelOverrides);
        await snapshot(tester, key, 'oauth-mobile-custom-${brightness.name}');
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final wide in [false]) {
    testWidgets(
      'OAuth sync action cannot start overlapping requests wide=$wide',
      (tester) async {
        tester.view.physicalSize = wide
            ? const Size(1280, 900)
            : const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final config = await connectedDetail(tester);
        final service = _DetailService()..syncGate = Completer<void>();
        addTearDown(service.dispose);
        await tester.pumpWidget(
          app(OAuthProviderDetailPage(providerId: config.id, service: service)),
        );
        await tester.pumpAndSettle();
        final sync = find.byKey(const ValueKey('oauth-sync-models'));
        await tester.ensureVisible(sync);
        await tester.tap(sync);
        await tester.pump();
        expect(service.syncCalls, 1);
        final pending = find.byKey(const ValueKey('oauth-sync-models'));
        await tester.tap(pending);
        await tester.pump();
        expect(service.syncCalls, 1);
        service.syncGate!.complete();
        await tester.pumpAndSettle();
        expect(sync, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  Future<void> openModelEditor(
    WidgetTester tester, {
    required bool wide,
    required Map<String, dynamic> metadata,
  }) async {
    tester.view.physicalSize = wide
        ? const Size(1280, 900)
        : const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final config = settings.providerConfigs['oauth-test']!.copyWith(
      name: 'Kimi Code',
      baseUrl: OAuthProvider.kimi.baseUrl,
      oauthProvider: OAuthProvider.kimi,
      models: ['kimi-test-alias'],
      modelOverrides: {
        'kimi-test-alias': {
          'apiModelId': 'k3',
          'name': 'Synced Kimi',
          'type': 'chat',
          'input': ['text'],
          'output': ['text'],
          'abilities': ['tool', 'reasoning'],
          'builtInTools': ['image_generation'],
          ...metadata,
        },
      },
    );
    await tester.runAsync(() => settings.setProviderConfig(config.id, config));
    await tester.pumpWidget(
      app(OAuthProviderDetailPage(providerId: config.id)),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Synced Kimi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Synced Kimi'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('model-spec-save')), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  }

  Future<void> confirmModelEditor(
    WidgetTester tester, {
    required bool wide,
  }) async {
    await tester.tap(find.byKey(const ValueKey('model-spec-save')));
    await tester.pumpAndSettle();
  }

  const anthropicMetadata = <String, dynamic>{
    'oauthProtocol': 'anthropic',
    'reasoning': {
      'dialect': 'anthropicBudget',
      'levels': ['low', 'medium', 'high'],
      'canDisable': false,
    },
  };
  const openaiMetadata = <String, dynamic>{
    'oauthProtocol': 'openai',
    'reasoning': {
      'dialect': 'kimiThinking',
      'levels': ['low', 'high'],
      'canDisable': true,
      'defaultLevel': 'high',
    },
  };

  void expectMetadata(Map saved, Map<String, dynamic> metadata) {
    for (final entry in metadata.entries) {
      expect(saved, containsPair(entry.key, entry.value));
    }
  }

  for (final wide in [false]) {
    for (final metadata in [anthropicMetadata, openaiMetadata]) {
      testWidgets(
        'model Confirm preserves ${metadata['oauthProtocol']} OAuth metadata wide=$wide',
        (tester) async {
          await openModelEditor(tester, wide: wide, metadata: metadata);
          await confirmModelEditor(tester, wide: wide);

          final config = settings.providerConfigs['oauth-test']!;
          final saved = config.modelOverrides['kimi-test-alias'] as Map;
          expectMetadata(saved, metadata);
          expect(config.models, ['kimi-test-alias']);
          expect(saved['apiModelId'], 'k3');
          expect(saved['name'], 'Synced Kimi');
          expect(saved['abilities'], unorderedEquals(['tool', 'reasoning']));
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'model edits preserve metadata refreshed while the editor is open wide=$wide',
      (tester) async {
        await openModelEditor(tester, wide: wide, metadata: anthropicMetadata);
        await tester.enterText(find.byType(TextField).at(1), 'My Kimi');
        final current = settings.providerConfigs['oauth-test']!;
        await tester.runAsync(
          () => settings.setProviderConfig(
            current.id,
            current.copyWith(
              modelOverrides: {
                ...current.modelOverrides,
                'kimi-test-alias': {
                  ...(current.modelOverrides['kimi-test-alias'] as Map),
                  ...openaiMetadata,
                },
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        await confirmModelEditor(tester, wide: wide);

        final saved =
            settings
                    .providerConfigs['oauth-test']!
                    .modelOverrides['kimi-test-alias']
                as Map;
        expectMetadata(saved, openaiMetadata);
        expect(saved['name'], 'My Kimi');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'model type edits still clear chat fields while preserving OAuth metadata wide=$wide',
      (tester) async {
        await openModelEditor(tester, wide: wide, metadata: openaiMetadata);
        await tester.ensureVisible(find.text('Embedding'));
        await tester.tap(find.text('Embedding'));
        await tester.pumpAndSettle();
        await confirmModelEditor(tester, wide: wide);

        final saved =
            settings
                    .providerConfigs['oauth-test']!
                    .modelOverrides['kimi-test-alias']
                as Map;
        expectMetadata(saved, openaiMetadata);
        expect(saved['type'], 'embedding');
        expect(saved, isNot(contains('output')));
        expect(saved, isNot(contains('abilities')));
        expect(saved, isNot(contains('builtInTools')));
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final wide in [false]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'Claude OAuth TTL saves through the real detail page wide=$wide theme=${brightness.name}',
        (tester) async {
          tester.view.physicalSize = wide
              ? const Size(1280, 900)
              : const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final config = settings
              .getProviderConfig('oauth-test')
              .copyWith(
                name: 'Claude',
                oauthProvider: OAuthProvider.claude,
                providerType: ProviderKind.claude,
                baseUrl: OAuthProvider.claude.baseUrl,
                claudePromptCachingEnabled: true,
                claudePromptCachingTtl: '1h',
              );
          await tester.runAsync(
            () => settings.setProviderConfig(config.id, config),
          );
          final key = GlobalKey();
          await tester.pumpWidget(
            app(
              RepaintBoundary(
                key: key,
                child: OAuthProviderDetailPage(
                  providerId: config.id,
                  service: _DetailService(),
                ),
              ),
              brightness: brightness,
            ),
          );
          await tester.pumpAndSettle();
          final controls = find.byType(ProviderPromptCacheSettings);
          expect(controls, findsOneWidget);
          await tester.ensureVisible(
            find.descendant(of: controls, matching: find.text('1 hour')),
          );
          await tester.tap(find.text('5 min'));
          await tester.pumpAndSettle();
          expect(
            settings.getProviderConfig(config.id).claudePromptCachingTtl,
            '5m',
          );
          expect(tester.takeException(), isNull);
          await snapshot(
            tester,
            key,
            'claude-cache-${wide ? 'wide' : 'mobile'}-${brightness.name}',
          );
          final toggle = find.descendant(
            of: controls,
            matching: find.byType(IosSwitch),
          );
          await tester.ensureVisible(toggle);
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(
            settings.getProviderConfig(config.id).claudePromptCachingEnabled,
            isFalse,
          );
          expect(
            find.descendant(of: controls, matching: find.text('5 min')),
            findsNothing,
          );
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          final restored = ProviderConfig.fromJson(
            settings.getProviderConfig(config.id).toJson(),
          );
          expect(restored.claudePromptCachingEnabled, isTrue);
          expect(restored.claudePromptCachingTtl, '5m');
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'Claude login accepts a pasted authorization code using app controls',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _ClaudeLoginService();
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            child: OAuthLoginPanel(
              provider: OAuthProvider.claude,
              service: service,
              autoStart: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Use device code'), findsNothing);
      await tester.tap(find.text('Complete login'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter the code or callback URL from this login attempt.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'valid-code');
      await tester.tap(find.text('Complete login'));
      await tester.pumpAndSettle();
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('claude@example.com'), findsOneWidget);
      expect(service.submitted, ['', 'valid-code']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Claude extra usage renders dollars without a fabricated unlimited percentage',
    (tester) async {
      await tester.pumpWidget(
        app(
          OAuthAccountCard(
            avatar: const SizedBox(),
            name: 'Claude',
            usage: ProviderUsageSnapshot(
              fetchedAt: DateTime(2026, 9, 15),
              windows: const [
                ProviderUsageWindow(id: 'extra', unit: 'usd', used: 2.49),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Extra usage'), findsOneWidget);
      expect(find.text('Used \$2.49'), findsOneWidget);
      expect(find.text('0%'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'OAuth quotas display credit amounts, monthly labels and advisory state',
    (tester) async {
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            child: OAuthAccountCard(
              avatar: const SizedBox(),
              name: 'Account',
              showDetails: true,
              usage: ProviderUsageSnapshot(
                fetchedAt: DateTime(2026, 10, 30),
                windows: const [
                  ProviderUsageWindow(
                    id: 'spend-cap',
                    unit: 'credits',
                    used: 3.25,
                    limit: 100,
                    usedPercent: 3.25,
                  ),
                  ProviderUsageWindow(id: 'limit_month_total', usedPercent: 8),
                  ProviderUsageWindow(id: 'limit_month_code', usedPercent: 0),
                  ProviderUsageWindow(id: 'on-demand', usedPercent: 40),
                  ProviderUsageWindow(
                    id: 'monthly',
                    usedPercent: 100,
                    advisory: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Credit spend cap'), findsOneWidget);
      expect(find.text('Used 3.25 / 100.00 credits'), findsOneWidget);
      expect(find.text('Monthly total'), findsOneWidget);
      expect(find.text('Monthly code'), findsOneWidget);
      expect(find.text('On-demand quota'), findsOneWidget);
      expect(find.textContaining('For reference only:'), findsOneWidget);
      expect(find.text('This account has no available quota.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'OAuth credit-only remaining amount never fabricates used credits',
    (tester) async {
      await tester.pumpWidget(
        app(
          OAuthAccountCard(
            avatar: const SizedBox(),
            name: 'Account',
            usage: ProviderUsageSnapshot(
              fetchedAt: DateTime(2026, 10, 30),
              windows: const [
                ProviderUsageWindow(
                  id: 'spend-cap',
                  unit: 'credits',
                  remaining: 12.5,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Remaining 12.50 credits'), findsOneWidget);
      expect(find.textContaining('Used '), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        app(
          OAuthAccountCard(
            avatar: const SizedBox(),
            name: 'Account',
            usage: ProviderUsageSnapshot(
              fetchedAt: DateTime(2026, 10, 30),
              windows: const [
                ProviderUsageWindow(
                  id: 'spend-cap',
                  unit: 'credits',
                  limit: 100,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Used — / 100.00 credits'), findsOneWidget);
      expect(find.text('Used 0%'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('expired chat recovery becomes a confirmation after login', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const OAuthMessageRecovery(
          error: ProviderAuthErrorPart(providerId: 'oauth-test'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ChatGPT login has expired'), findsOneWidget);
    final config = settings.providerConfigs['oauth-test']!;
    await tester.runAsync(
      () => settings.setProviderConfig(
        config.id,
        config.copyWith(
          oauthCredentials: ProviderOAuthCredentials(
            accessToken: 'secret',
            refreshToken: 'refresh',
            expiresAt: DateTime.now().add(const Duration(hours: 1)),
            sessionId: 'new',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Use the message retry button'), findsOneWidget);
    expect(find.text('Log in again'), findsNothing);
    expect(find.text('secret'), findsNothing);
  });
}
