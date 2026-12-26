import 'creation_controls.dart';
import 'creation_picker.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/media_creation.dart';
import '../../../icons/lucide_adapter.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/action_sheet.dart';
import '../../../shared/widgets/ios_tactile.dart';
import '../../../shared/widgets/sliding_segmented_tabs.dart'
    show handoffCurve, handoffDuration;
import '../../../shared/widgets/snackbar.dart';
import '../../../theme/app_font_weights.dart';
import '../../../theme/app_semantic_colors.dart';
import '../providers/media_creation_controller.dart';
import 'creation_lightbox.dart';
import 'creation_waiting_card.dart';

/// Sizes square covers and their two caption lines independently at every text scale.
class CreationTopicGrid extends StatelessWidget {
  const CreationTopicGrid({
    super.key,
    required this.covers,
    required this.itemCount,
    required this.itemBuilder,
  });
  final bool covers;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    final columns = covers ? 3 : 2;
    final gap = covers ? 8.0 : 12.0;
    final captions = covers
        ? 0.0
        : 7.0 +
              (scale.scale(13.5) * 1.35).ceil() +
              2.0 +
              (scale.scale(11.5) * 1.35).ceil();
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.crossAxisExtent - gap * (columns - 1)) / columns;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: gap,
            mainAxisSpacing: covers ? gap : 18,
            mainAxisExtent: width + captions,
          ),
          itemCount: itemCount,
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}

class CreationTopicCard extends StatefulWidget {
  const CreationTopicCard({
    super.key,
    required this.topic,
    required this.onOpen,
    this.selected = false,
    this.wide = false,
  });

  final GenerationTopicRow topic;
  final VoidCallback onOpen;
  final bool selected, wide;

  @override
  State<CreationTopicCard> createState() => _CreationTopicCardState();
}

class _CreationTopicCardState extends State<CreationTopicCard> {
  @override
  Widget build(BuildContext context) {
    final media = context.watch<MediaCreationController>();
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final topic = widget.topic;
    final active = widget.selected;
    final mode = media.topicView;
    final list = mode == CreationTopicView.list;
    final batches = media.batchesFor(topic.id);
    final status = batches.lastOrNull?.status;
    final running = batches.any((batch) => batch.status.isActive);
    final allCells = media.coverCells(topic.id);
    final radius = BorderRadius.circular(
      widget.wide
          ? 16
          : mode == CreationTopicView.covers
          ? 10
          : 12,
    );
    final title = media.namingTopic(topic.id)
        ? l10n.creationNaming
        : topic.title;
    final text = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: list ? 15 : (widget.wide ? 15 : 13.5),
        height: 1.35,
        fontWeight: list && !active
            ? AppFontWeights.medium
            : AppFontWeights.semibold,
        color: active ? cs.primary : cs.onSurface,
      ),
    );
    final count = l10n.creationGenerationCount(batches.length);
    final subtitle = Text(
      running
          ? (batches.lastOrNull?.mode == MediaMode.video
                ? l10n.creationWaitingVideo
                : l10n.creationWaitingImage)
          : count,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: cs.onSurface.withValues(alpha: .58),
        fontSize: list ? 12 : (widget.wide ? 12 : 11.5),
        height: 1.35,
      ),
    );

    void menu([Rect? anchor]) => showCreationTopicMenu(context, topic);

    Widget cover(List<GenerationItemRow?> cells, {bool compact = false}) =>
        ColoredBox(
          color: context.appColors.surfaceFill,
          child: _CoverMosaic(cells: cells, status: status, compact: compact),
        );

    const inset = 0.0;
    final innerRadius = BorderRadius.circular(radius.topLeft.x - inset);
    final topicCover = AspectRatio(
      aspectRatio: widget.wide ? 1.6 : 1,
      child: AnimatedContainer(
        duration: handoffDuration(context, 140),
        curve: handoffCurve,
        padding: EdgeInsets.all(inset),
        decoration: BoxDecoration(borderRadius: radius),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: active
                ? cs.primary.withValues(alpha: .76)
                : Colors.transparent,
            width: active ? 1.5 : .5,
          ),
        ),
        child: ClipRRect(
          borderRadius: innerRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              cover(allCells),
              if (running)
                PositionedDirectional(
                  start: 5,
                  top: 5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cs.surface.withValues(alpha: .86),
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: SizedBox.square(
                        dimension: 11,
                        child: CreationSpinner(radius: 6, color: cs.primary),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Focus(
      canRequestFocus: false,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          child: Semantics(
            label: mode == CreationTopicView.covers ? title : null,
            child: IosCardPress(
              focusable: true,
              baseColor: active && mode == CreationTopicView.list
                  ? cs.primary.withValues(alpha: .09)
                  : Colors.transparent,
              borderRadius: radius,
              onTap: widget.onOpen,
              onLongPress: menu,
              child: switch (mode) {
                CreationTopicView.covers => topicCover,
                CreationTopicView.coverAndTitle => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    topicCover,
                    const SizedBox(height: 7),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [text, const SizedBox(height: 2), subtitle],
                      ),
                    ),
                  ],
                ),
                CreationTopicView.list => CreationTopicListRow(
                  thumbnail: cover(allCells.take(1).toList(), compact: true),
                  title: text,
                  subtitle: subtitle,
                  trailing: running
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CreationSpinner(radius: 6),
                        )
                      : null,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class CreationTopicListRow extends StatelessWidget {
  const CreationTopicListRow({
    super.key,
    required this.thumbnail,
    required this.title,
    required this.subtitle,
    this.trailing,
  });
  final Widget thumbnail, title, subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 48,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: thumbnail,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 2), subtitle],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 4), trailing!],
      ],
    ),
  );
}

class _CoverMosaic extends StatelessWidget {
  const _CoverMosaic({
    required this.cells,
    required this.status,
    required this.compact,
  });
  final bool compact;

  final List<GenerationItemRow?> cells;
  final GenerationStatus? status;

  @override
  Widget build(BuildContext context) {
    if (cells.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      final label = switch (status) {
        GenerationStatus.failed => l10n.creationFailed,
        GenerationStatus.interrupted => l10n.creationInterrupted,
        GenerationStatus.cancelled => l10n.creationCancelled,
        _ => null,
      };
      return Semantics(
        label: compact ? label : null,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                label == null ? Lucide.Image : Lucide.CircleAlert,
                size: 22,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              if (label != null && !compact)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    Widget cell(int index) {
      final item = cells[index];
      return Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item == null)
              const CreationDotField(progress: .4, thumbnail: true)
            else
              CreationMediaCover(item, playOverlay: false, thumbnail: true),
            if (index == 3 && cells.length > 4)
              ColoredBox(
                color: Colors.black.withValues(alpha: .42),
                child: Center(
                  child: Text(
                    '+${cells.length - 4}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: AppFontWeights.emphasis,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    Widget row(int first, int second) =>
        Row(children: [cell(first), const SizedBox(width: 2), cell(second)]);
    return switch (cells.length) {
      1 => Row(children: [cell(0)]),
      2 => row(0, 1),
      3 => Row(
        children: [
          cell(0),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              children: [cell(1), const SizedBox(height: 2), cell(2)],
            ),
          ),
        ],
      ),
      _ => Column(
        children: [
          Expanded(child: row(0, 1)),
          const SizedBox(height: 2),
          Expanded(child: row(2, 3)),
        ],
      ),
    };
  }
}

Future<void> showCreationTopicMenu(
  BuildContext context,
  GenerationTopicRow topic, {
  VoidCallback? onRename,
  VoidCallback? onDeleted,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final actions = [
    ActionSheetItem(
      icon: Lucide.Pencil,
      label: l10n.creationRenameTopic,
      onTap: onRename ?? () => unawaited(renameCreationTopic(context, topic)),
    ),
    ActionSheetItem(
      icon: Lucide.Trash2,
      label: l10n.creationDeleteTopic,
      destructive: true,
      onTap: () async {
        final media = context.read<MediaCreationController>();
        final confirmed = await showCreationDialog<bool>(
          context,
          maxWidth: 380,
          child: Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.creationDeleteTopic,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.creationDeleteTopicBody),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CreationAction(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(
                          MaterialLocalizations.of(context).cancelButtonLabel,
                        ),
                      ),
                      CreationAction(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text(l10n.chatHistoryPageDelete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        if (confirmed != true || !context.mounted) return;
        try {
          await media.deleteTopic(topic.id);
          if (context.mounted) onDeleted?.call();
        } catch (_) {
          if (context.mounted) {
            showAppSnackBar(
              context,
              type: NotificationType.error,
              message: l10n.creationActionFailed,
            );
          }
        }
      },
    ),
  ];
  await showCreationActions(context, title: topic.title, items: actions);
}

Future<void> renameCreationTopic(
  BuildContext context,
  GenerationTopicRow topic,
) async {
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  final media = context.read<MediaCreationController>();
  final selected = await showCreationTextDialog(
    context,
    title: l10n.creationRenameTopic,
    initialValue: TextEditingValue(text: topic.title),
  );
  if (selected != null && context.mounted) {
    await media.renameTopic(topic.id, selected);
  }
}
