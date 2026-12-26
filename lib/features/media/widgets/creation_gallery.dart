import 'package:flutter/services.dart';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/media_creation.dart';
import '../../../core/services/chat/chat_service.dart';
import '../../home/services/chat_action_bus.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/ios_tactile.dart';
import '../../../shared/widgets/sliding_segmented_tabs.dart';
import '../providers/media_creation_controller.dart';
import 'creation_lightbox.dart';
import 'creation_controls.dart';
import '../../../theme/app_semantic_colors.dart';

class CreationGallery extends StatefulWidget {
  const CreationGallery({
    super.key,
    required this.onOpenTopic,
    this.mobileQuery = '',
    this.artworkRequest,
    this.onArtworkOpened,
  });

  final String mobileQuery;
  final OpenCreationTopic onOpenTopic;
  final OpenCreationArtwork? artworkRequest;
  final VoidCallback? onArtworkOpened;

  @override
  State<CreationGallery> createState() => _CreationGalleryState();
}

class _CreationGalleryState extends State<CreationGallery> {
  CreationGalleryFilter _filter = CreationGalleryFilter.all;
  OpenCreationArtwork? _opened;

  @override
  void didUpdateWidget(covariant CreationGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.artworkRequest != null &&
        widget.artworkRequest != oldWidget.artworkRequest) {
      _filter = CreationGalleryFilter.all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final galleryContext = context;
    final media = context.watch<MediaCreationController>();
    final l10n = AppLocalizations.of(context)!;
    final query = widget.mobileQuery;
    final chat = context.read<ChatService?>();
    String? conversationTitle(String id) => chat?.getConversation(id)?.title;
    final items = media.galleryItems(
      _filter,
      query,
      conversationTitle: conversationTitle,
    );
    if (widget.artworkRequest case final request? when request != _opened) {
      final item = media.item(request.itemId);
      if (item != null) {
        _opened = request;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || widget.artworkRequest != request) return;
          widget.onArtworkOpened?.call();
          showCreationLightbox(
            galleryContext,
            item,
            gallery: items,
            onOpenTopic: widget.onOpenTopic,
          );
        });
      }
    }
    final colors = Theme.of(context).colorScheme;
    final labels = [
      l10n.creationFilterAll,
      l10n.creationFilterImages,
      l10n.creationFilterVideos,
      l10n.creationFilterFavorites,
    ];
    void setFilter(int index) =>
        setState(() => _filter = CreationGalleryFilter.values[index]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              for (final (i, label) in labels.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Semantics(
                    selected: _filter.index == i,
                    button: true,
                    child: IosCardPress(
                      baseColor: _filter.index == i
                          ? colors.onSurface
                          : context.appColors.surfaceFill,
                      duration: handoffDuration(context, 160),
                      focusable: true,
                      borderRadius: BorderRadius.circular(16),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      onTap: () => setFilter(i),
                      child: SizedBox(
                        height: 32,
                        child: Row(
                          children: [
                            if (i == 3) ...[
                              Icon(
                                LucideIcons.star,
                                size: 13,
                                color: _filter.index == i
                                    ? colors.surface
                                    : colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 5),
                            ],
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: _filter.index == i
                                    ? colors.surface
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? SingleChildScrollView(
                  padding: EdgeInsets.only(
                    top: 48,
                    bottom: CreationDockInset.bottomOf(context, 140),
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _filter == CreationGalleryFilter.favorites
                              ? LucideIcons.star300
                              : LucideIcons.images300,
                          color: colors.onSurface.withValues(alpha: .42),
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          query.trim().isNotEmpty
                              ? l10n.creationGalleryNoResults
                              : _filter == CreationGalleryFilter.favorites
                              ? l10n.creationFavoritesEmpty
                              : media.galleryCount == 0
                              ? l10n.creationGalleryEmpty
                              : l10n.creationGalleryNoResults,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    return GridView.builder(
                      key: ValueKey((_filter, query)),
                      padding: EdgeInsets.fromLTRB(
                        10,
                        0,
                        10,
                        CreationDockInset.bottomOf(context, 168),
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                          ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final batch = media.batch(item.batchId);
                        final conversationId = batch?.conversationId;
                        final title = conversationId == null
                            ? null
                            : conversationTitle(conversationId);
                        return CreationArtworkTile(
                          item: item,
                          galleryTile: true,
                          showSource: batch?.source == GenerationSource.chat,
                          sourceLabel: batch?.topicId == null
                              ? title != null && title.trim().isNotEmpty
                                    ? l10n.creationChatSource(title)
                                    : l10n.creationRecentChat
                              : media.topic(batch!.topicId!)?.title,
                          onMenu: (anchor) => showCreationArtworkMenu(
                            galleryContext,
                            item,
                            gallery: items,
                            onOpenTopic: widget.onOpenTopic,
                          ),
                          onOpen: () => showCreationLightbox(
                            galleryContext,
                            item,
                            gallery: items,
                            onOpenTopic: widget.onOpenTopic,
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class CreationArtworkTile extends StatefulWidget {
  const CreationArtworkTile({
    super.key,
    required this.item,
    this.galleryTile = false,
    required this.onOpen,
    this.sourceLabel,
    this.draftTopicId,
    this.onMenu,
    this.showSource = false,
  });

  final GenerationItemRow item;
  final bool galleryTile;
  final VoidCallback onOpen;
  final String? sourceLabel, draftTopicId;
  final ValueChanged<Rect?>? onMenu;
  final bool showSource;

  @override
  State<CreationArtworkTile> createState() => _CreationArtworkTileState();
}

class _CreationArtworkTileState extends State<CreationArtworkTile> {
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    void openMenu([Rect? anchor]) {
      if (widget.onMenu case final callback?) {
        callback(anchor);
      } else {
        showCreationArtworkMenu(
          context,
          item,
          draftTopicId: widget.draftTopicId,
        );
      }
    }

    return Focus(
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (!node.hasPrimaryFocus ||
            event is! KeyDownEvent ||
            (event.logicalKey != LogicalKeyboardKey.enter &&
                event.logicalKey != LogicalKeyboardKey.space)) {
          return KeyEventResult.ignored;
        }
        widget.onOpen();
        return KeyEventResult.handled;
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onOpen,
          onLongPress: openMenu,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.galleryTile ? 8 : 16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CreationMediaCover(item, thumbnail: widget.galleryTile),
                if (widget.showSource && widget.sourceLabel != null)
                  PositionedDirectional(
                    start: 6,
                    end: 6,
                    bottom: 6,
                    child: CreationHoverActions(
                      visible: true,
                      child: Text(
                        widget.sourceLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          shadows: [Shadow(blurRadius: 6, color: Colors.black)],
                        ),
                      ),
                    ),
                  ),
                if (item.favorite)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: CreationHoverActions(
                      visible: true,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(
                            LucideIcons.star,
                            color: Color(0xffffd86b),
                            size: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
