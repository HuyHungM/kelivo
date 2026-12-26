import 'package:flutter/material.dart';

import '../../core/services/browser/browser_service.dart';
import '../chat/utils/ensure_conversation.dart';
import 'pages/browser_page.dart';

/// The same conversation identity is used by the visible browser and its tools.
Future<void> openBrowserPage(
  BuildContext context, {
  String? conversationId,
  String? assistantId,
  String? tabId,
  String? url,
}) async {
  final id = await ensureConversationId(
    context,
    conversationId: conversationId,
    assistantId: assistantId,
  );
  if (!context.mounted) return;
  final browser = BrowserService.instance;
  String? selectedTabId;
  // A historical/closed tab falls back to the normal entry path. Let the page
  // own cold initialization (including its existing storage-error UI).
  if (tabId != null && browser.tabs.any((tab) => tab.id == tabId)) {
    selectedTabId = tabId;
    await browser.selectTab(tabId);
    if (!context.mounted) return;
  }
  if (url != null) {
    await browser.initialize();
    final tab = await browser.createTab(ownerSessionId: id);
    selectedTabId = tab.id;
    try {
      if (browser.isSupported) {
        await browser.navigate(url, tabId: tab.id);
      } else {
        await browser.setSavedAddress(tab.id, url);
      }
    } catch (_) {
      await browser.closeTab(tab.id);
      rethrow;
    }
    if (!context.mounted) return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      allowSnapshotting: false,
      builder: (_) =>
          BrowserPage(conversationId: id, initialTabId: selectedTabId),
    ),
  );
}
