import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/settings_provider.dart';
import 'android_text_selection_toolbar.dart';
import 'ios_text_selection_toolbar.dart';

/// Platform selection menus for the app's text editing surfaces.
class AppTextSelectionToolbar extends StatelessWidget {
  const AppTextSelectionToolbar({
    super.key,
    required this.anchors,
    required this.buttonItems,
    required this.selectionContext,
    required this.onDismiss,
    this.keepOpenOnSelectAll = true,
  });

  final TextSelectionToolbarAnchors anchors;
  final List<ContextMenuButtonItem> buttonItems;
  final BuildContext selectionContext;
  final VoidCallback onDismiss;

  /// Whether Android retains the current menu and callbacks for Select All.
  final bool keepOpenOnSelectAll;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.iOS &&
        context.select<SettingsProvider?, bool>(
          (settings) => settings?.iosNativeSelectionMenuEnabled ?? true,
        )) {
      return IosTextSelectionToolbar(
        anchors: anchors,
        buttonItems: buttonItems,
        selectionContext: selectionContext,
        onDismiss: onDismiss,
      );
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return AndroidTextSelectionToolbar(
        anchors: anchors,
        buttonItems: buttonItems,
        selectionContext: selectionContext,
        onDismiss: onDismiss,
        keepOpenOnSelectAll: keepOpenOnSelectAll,
      );
    }
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: anchors,
      buttonItems: buttonItems,
    );
  }
}
