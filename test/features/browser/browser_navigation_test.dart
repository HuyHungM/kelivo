import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/browser/browser_service.dart';
import 'package:Kelivo/features/browser/browser_navigation.dart';
import 'package:Kelivo/features/browser/pages/browser_page.dart';
import 'package:Kelivo/l10n/app_localizations.dart';
import '../../support/business_test_harness.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationSupportPath() async => path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

// Store writes started by a pumped debounce timer continue in the fake zone.
// Let real I/O finish AND pump those continuations instead of awaiting their
// queue from runAsync, which cannot drain the fake zone while it is blocked.
Future<void> _flushBrowser(WidgetTester tester, BrowserService browser) async {
  var done = false;
  final pending = browser.flush().whenComplete(() => done = true);
  pending.ignore();
  for (var i = 0; i < 400 && !done; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(done, isTrue, reason: 'Browser state writes must finish');
  await pending;
}

Future<void> _settleRoute(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 10)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _awaitColdInitialization(
  WidgetTester tester,
  BrowserService browser,
) async {
  for (var i = 0; i < 400 && !browser.isInitialized; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(browser.isInitialized, isTrue);
}

void main() {
  testWidgets('Android route selects live tabs and ignores closed tabs', (
    tester,
  ) async {
    final oldPaths = PathProviderPlatform.instance;
    final directory = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('browser-card-navigation'),
    ))!;
    PathProviderPlatform.instance = _Paths(directory.path);
    final settings = SettingsProvider(createBusinessTestPreferences());
    await settings.loaded;
    final browser = BrowserService.instance;
    expect(browser.isInitialized, isFalse);
    addTearDown(() async {
      await _flushBrowser(tester, browser);
      await tester.runAsync(() async {
        browser.dispose();
        settings.dispose();
        PathProviderPlatform.instance = oldPaths;
        await directory.delete(recursive: true);
      });
    });

    late BuildContext entry;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              entry = context;
              return const Scaffold(body: Text('Chat'));
            },
          ),
        ),
      ),
    );

    final coldRoute = openBrowserPage(
      entry,
      conversationId: 'chat',
      tabId: 'not-restored',
    );
    await tester.pump();
    await _awaitColdInitialization(tester, browser);
    await _settleRoute(tester);
    expect(
      tester.widget<BrowserPage>(find.byType(BrowserPage)).initialTabId,
      isNull,
    );
    expect(browser.isInitialized, isTrue);
    Navigator.of(entry).pop();
    await _settleRoute(tester);
    await coldRoute;

    final first = (await tester.runAsync(
      () => browser.createTab(ownerSessionId: 'chat'),
    ))!;
    final second = (await tester.runAsync(
      () => browser.createTab(ownerSessionId: 'chat'),
    ))!;
    final firstRoute = openBrowserPage(
      entry,
      conversationId: 'chat',
      tabId: first.id,
    );
    await _settleRoute(tester);
    expect(browser.activeTabId, first.id);
    expect(
      tester.widget<BrowserPage>(find.byType(BrowserPage)).initialTabId,
      first.id,
    );
    Navigator.of(entry).pop();
    await _settleRoute(tester);
    await firstRoute;

    await tester.runAsync(() => browser.closeTab(second.id));
    final closedRoute = openBrowserPage(
      entry,
      conversationId: 'chat',
      tabId: second.id,
    );
    await _settleRoute(tester);
    expect(
      tester.widget<BrowserPage>(find.byType(BrowserPage)).initialTabId,
      isNull,
    );
    expect(browser.activeTabId, first.id);
    Navigator.of(entry).pop();
    await _settleRoute(tester);
    await closedRoute;

    // Opening this conversation must not inherit another chat's active tab.
    final other = (await tester.runAsync(
      () => browser.createTab(ownerSessionId: 'other-chat'),
    ))!;
    await tester.runAsync(() => browser.selectTab(other.id));
    final ownRoute = openBrowserPage(entry, conversationId: 'chat');
    await _settleRoute(tester);
    expect(
      tester.widget<BrowserPage>(find.byType(BrowserPage)).initialTabId,
      isNull,
    );
    final expectedActiveTabId = browser.isSupported ? first.id : other.id;
    expect(browser.activeTabId, expectedActiveTabId);
    if (!browser.isSupported) {
      final l = AppLocalizations.of(tester.element(find.byType(BrowserPage)))!;
      expect(find.text(l.browserUnsupported), findsOneWidget);
    }
    Navigator.of(entry).pop();
    await _settleRoute(tester);
    await ownRoute;
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await _flushBrowser(tester, browser);
    final saved =
        (await tester.runAsync(
              () async => jsonDecode(
                await File(
                  '${directory.path}/browser/state.json',
                ).readAsString(),
              ),
            ))
            as Map;
    expect(saved['activeTabId'], expectedActiveTabId);
    expect((saved['lastTabBySession'] as Map)['chat'], first.id);
  });
}
