import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'browser_text_field.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../l10n/app_localizations.dart';
import 'browser_glass.dart';
import 'browser_surface_controls.dart';

/// Android browser find controls with separate touch targets.
class BrowserFindBar extends StatelessWidget {
  const BrowserFindBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onPrevious,
    required this.onNext,
    required this.onDone,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged, onSubmitted;
  final VoidCallback onPrevious, onNext, onDone;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final appTextStyle = Theme.of(context).textTheme.bodyMedium!;
    const targetSize = 48.0;
    const gap = 8.0;
    const fontSize = 16.0;
    final field = ConstrainedBox(
      constraints: BoxConstraints(minHeight: targetSize),
      child: BrowserTextField(
        key: const ValueKey('browserFindField'),
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        placeholder: l.browserFindHint,
        style: TextStyle(
          fontFamily: appTextStyle.fontFamily,
          fontFamilyFallback: appTextStyle.fontFamilyFallback,
          fontSize: fontSize,
          height: 1.2,
          color: colors.onSurface,
        ),
        placeholderStyle: TextStyle(
          fontSize: fontSize,
          height: 1.2,
          color: colors.onSurfaceVariant,
        ),
        cursorColor: colors.primary,
        padding: const EdgeInsetsDirectional.only(top: 12, bottom: 12, end: 14),
        prefix: Padding(
          padding: const EdgeInsetsDirectional.only(start: 14, end: 8),
          child: Icon(
            LucideIcons.search,
            size: 19,
            color: colors.onSurfaceVariant,
          ),
        ),
        textInputAction: TextInputAction.search,
        autocorrect: false,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
    final done = BrowserSurfaceIconButton(
      key: const ValueKey('browserFindDone'),
      label: l.browserDone,
      icon: LucideIcons.check,
      size: targetSize,
      iconSize: 23,
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      onPressed: onDone,
    );
    final search = BrowserGlass(
      key: const ValueKey('browserFindSearch'),
      radius: 1000,
      child: field,
    );
    final arrows = ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final enabled = value.text.trim().isNotEmpty;
        final children = [
          BrowserSurfaceIconButton(
            key: const ValueKey('browserFindPrevious'),
            label: l.browserBack,
            icon: LucideIcons.chevronUp,
            size: targetSize,
            iconSize: 22,
            useParentFeedback: true,
            foregroundColor: colors.onSurface.withValues(
              alpha: enabled ? 1 : .28,
            ),
            onPressed: enabled ? onPrevious : null,
          ),
          BrowserSurfaceIconButton(
            key: const ValueKey('browserFindNext'),
            label: l.browserForward,
            icon: LucideIcons.chevronDown,
            size: targetSize,
            iconSize: 22,
            useParentFeedback: true,
            foregroundColor: colors.onSurface.withValues(
              alpha: enabled ? 1 : .28,
            ),
            onPressed: enabled ? onNext : null,
          ),
        ];
        return BrowserSurfaceIconGroup(
          key: const ValueKey('browserFindArrows'),
          children: children,
        );
      },
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final minimumSearchWidth = math.max(
          112.0,
          MediaQuery.textScalerOf(context).scale(fontSize) * 4 + 40,
        );
        final wrap =
            constraints.maxWidth - targetSize * 3 - gap * 2 <
            minimumSearchWidth;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                done,
                SizedBox(width: gap),
                Expanded(child: search),
                if (!wrap) ...[SizedBox(width: gap), arrows],
              ],
            ),
            if (wrap) ...[
              SizedBox(height: gap),
              Align(alignment: AlignmentDirectional.centerEnd, child: arrows),
            ],
          ],
        );
      },
    );
  }
}
