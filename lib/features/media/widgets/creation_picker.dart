import 'dart:math' as math;
import 'creation_controls.dart';
import '../../../shared/widgets/plain_text_input.dart';

import 'package:flutter/material.dart';
import '../../../shared/widgets/sliding_segmented_tabs.dart';
import '../../../theme/app_semantic_colors.dart';
import '../../../shared/widgets/action_sheet.dart' show ActionSheetItem;
import '../../../shared/widgets/ios_tactile.dart';
import '../../../icons/lucide_adapter.dart';

/// Parameter controls use the mobile bottom sheet on every surface.
Future<T?> showCreationPicker<T>(
  BuildContext anchor, {
  required String title,
  required WidgetBuilder builder,
  bool scroll = true,
  bool scrollTitle = false,
  bool darkSheet = false,
}) {
  Widget buildPanel(BuildContext context, ColorScheme cs) {
    final content = builder(context);
    final heading = Text(
      title,
      style: TextStyle(
        color: cs.onSurface,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
    Widget buildSection({double? maxTitleHeight}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
            child: maxTitleHeight == null
                ? heading
                : ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxTitleHeight),
                    child: SingleChildScrollView(
                      primary: false,
                      child: heading,
                    ),
                  ),
          ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: scroll
                ? SingleChildScrollView(primary: false, child: content)
                : content,
          ),
        ),
      ],
    );
    return Material(
      type: MaterialType.transparency,
      textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: cs.onSurface,
        fontSize: 13.5,
        letterSpacing: 0,
        decoration: TextDecoration.none,
      ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final gripHeight = math.min(26.0, bounds.maxHeight);
          final available = bounds.maxHeight - gripHeight;
          final minimum = 180 * MediaQuery.textScalerOf(context).scale(14) / 14;
          // Keep the search field mounted through keyboard changes. In a short
          // viewport the section can scroll, while the grip always drags the route.
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: gripHeight,
                child: Center(
                  child: Container(
                    height: 4,
                    width: 36,
                    decoration: BoxDecoration(
                      color: cs.onSurface.withValues(alpha: .20),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  physics: available < minimum
                      ? null
                      : const NeverScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(available, minimum),
                    ),
                    child: buildSection(
                      maxTitleHeight: scrollTitle ? available / 3 : null,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: anchor,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: .32),
    constraints: const BoxConstraints(maxWidth: double.infinity),
    sheetAnimationStyle: AnimationStyle(
      duration: handoffDuration(anchor, 280),
      reverseDuration: handoffDuration(anchor, 220),
    ),
    builder: (context) {
      final cs = darkSheet
          ? const ColorScheme.dark(surface: Color(0xff1c1c1e))
          : Theme.of(context).colorScheme;
      final surface = darkSheet
          ? cs.surface
          : cs.brightness == Brightness.dark
          ? Color.alphaBlend(cs.onSurface.withValues(alpha: .055), cs.surface)
          : context.appColors.surfaceCard;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final height = bounds.maxHeight;
            final short =
                height < 220 * MediaQuery.textScalerOf(context).scale(14) / 14;
            return Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: short ? height : height * .92,
              ),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
              ),
              child: SafeArea(top: false, child: buildPanel(context, cs)),
            );
          },
        ),
      );
    },
  );
}

Future<T?> showCreationDialog<T>(
  BuildContext context, {
  required Widget child,
  double maxWidth = 420,
}) {
  final duration = handoffDuration(context, 220);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: .32),
    transitionDuration: duration,
    pageBuilder: (ctx, _, _) {
      final cs = Theme.of(ctx).colorScheme;
      final radius = BorderRadius.circular(18);
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
                maxHeight: MediaQuery.sizeOf(ctx).height * .86,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ctx.appColors.surfaceCard,
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .24),
                      offset: const Offset(0, 24),
                      blurRadius: 64,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Material(
                    type: MaterialType.transparency,
                    textStyle: Theme.of(ctx).textTheme.bodyMedium!.copyWith(
                      color: cs.onSurface,
                      letterSpacing: 0,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curve = animation.drive(CurveTween(curve: handoffCurve));
      return FadeTransition(
        opacity: curve,
        child: ScaleTransition(
          scale: Tween(begin: .98, end: 1.0).animate(curve),
          child: child,
        ),
      );
    },
  );
}

/// The creation page's single-field dialog, also used by desktop number settings.
Future<String?> showCreationTextDialog(
  BuildContext context, {
  required String title,
  required TextEditingValue initialValue,
  String? hint,
  TextInputType? keyboardType,
  bool Function(String)? isValid,
  String? clearLabel,
}) => showCreationDialog<String>(
  context,
  maxWidth: 380,
  child: _CreationTextForm(
    title: title,
    initialValue: initialValue,
    hint: hint,
    keyboardType: keyboardType,
    isValid: isValid,
    clearLabel: clearLabel,
  ),
);

class _CreationTextForm extends StatefulWidget {
  const _CreationTextForm({
    required this.title,
    required this.initialValue,
    this.hint,
    this.keyboardType,
    this.isValid,
    this.clearLabel,
  });
  final String title;
  final TextEditingValue initialValue;
  final String? hint, clearLabel;
  final TextInputType? keyboardType;
  final bool Function(String)? isValid;
  @override
  State<_CreationTextForm> createState() => _CreationTextFormState();
}

class _CreationTextFormState extends State<_CreationTextForm> {
  late final _text = TextEditingController.fromValue(widget.initialValue);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit(String value) {
    if (widget.isValid?.call(value) ?? true) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l = MaterialLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          PlainTextInput(
            controller: _text,
            autofocus: true,
            placeholder: widget.hint,
            keyboardType: widget.keyboardType,
            textInputAction: TextInputAction.done,
            onSubmitted: _submit,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.appColors.surfaceFill,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              if (widget.clearLabel case final clear?)
                CreationAction(
                  onPressed: () => Navigator.of(context).pop(''),
                  child: Text(clear),
                ),
              CreationAction(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.cancelButtonLabel),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _text,
                builder: (_, value, label) => CreationAction(
                  tone: CreationActionTone.primary,
                  onPressed: (widget.isValid?.call(value.text) ?? true)
                      ? () => _submit(value.text)
                      : null,
                  child: label!,
                ),
                child: Text(l.saveButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> showCreationActions(
  BuildContext context, {
  String? title,
  bool scrollTitle = false,
  required List<ActionSheetItem> items,
  bool darkSheet = false,
}) async {
  final selected = await showCreationPicker<ActionSheetItem>(
    context,
    title: title ?? '',
    scrollTitle: scrollTitle,
    darkSheet: darkSheet,
    builder: (sheet) {
      final cs = darkSheet
          ? const ColorScheme.dark()
          : Theme.of(sheet).colorScheme;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items) ...[
            if (item.startsGroup) const SizedBox(height: 9),
            if (item.groupLabel case final label?)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            Semantics(
              selected: item.checked,
              button: true,
              child: IosCardPress(
                key: item.key,
                focusable: true,
                onTap: () => Navigator.of(sheet).pop(item),
                baseColor: Colors.transparent,
                pressedBlendStrength: .055,
                borderRadius: BorderRadius.circular(12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 42),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        size: 18,
                        color: item.destructive
                            ? cs.error
                            : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: item.checked
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: item.destructive
                                    ? cs.error
                                    : cs.onSurface,
                              ),
                            ),
                            if (item.subtitle case final subtitle?) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (item.checked)
                        Icon(Lucide.Check, size: 17, color: cs.primary),
                    ],
                  ),
                ),
              ),
            ),
            if (!identical(item, items.last)) const SizedBox(height: 3),
          ],
        ],
      );
    },
  );
  if (context.mounted) selected?.onTap();
}
