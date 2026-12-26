import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/models/quote_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/ios_text_button.dart';
import 'selection_panel.dart';
import 'quote_interaction_scope.dart';

String quotePreview(String text, {double width = 11}) {
  final source = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  var used = 0.0;
  final result = StringBuffer();
  for (final character in source.characters) {
    final rune = character.runes.first;
    final cjk =
        (rune >= 0x2e80 && rune <= 0x9fff) ||
        (rune >= 0xac00 && rune <= 0xd7af) ||
        (rune >= 0xf900 && rune <= 0xfaff) ||
        (rune >= 0x20000 && rune <= 0x323af);
    used += cjk ? 1 : .55;
    if (used > width) return '$result…';
    result.write(character);
  }
  return result.toString();
}

/// One visual token for the composer's single U+FFFC and for sent messages.
class QuoteChip extends StatefulWidget {
  const QuoteChip({
    super.key,
    required this.quote,
    this.style,
    this.onRemove,
    this.selected = false,
    this.flashRevision = 0,
  });
  final QuoteRef quote;
  final TextStyle? style;
  final VoidCallback? onRemove;
  final bool selected;
  final int flashRevision;
  @override
  State<QuoteChip> createState() => _QuoteChipState();
}

class _QuoteChipState extends State<QuoteChip> {
  Timer? _flashTimer;
  QuoteInteractionController? _actions;
  int _sourceRevision = -1, _sourceCheck = 0;
  bool _missing = false, _flash = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final actions = QuoteInteractionScope.maybeOf(context);
    if (_actions != actions || _sourceRevision != actions?.sourceRevision) {
      _actions = actions;
      _sourceRevision = actions?.sourceRevision ?? -1;
      unawaited(_checkSource());
    }
  }

  Future<void> _checkSource() async {
    final check = ++_sourceCheck;
    if (!widget.quote.hasSourceRange) {
      if (_missing) setState(() => _missing = false);
      return;
    }
    final actions = _actions;
    if (actions == null) return;
    final id = widget.quote.messageId;
    final exists = await actions.sourceExists(id);
    if (mounted &&
        check == _sourceCheck &&
        id == widget.quote.messageId &&
        _missing == exists) {
      setState(() => _missing = !exists);
    }
  }

  @override
  void didUpdateWidget(QuoteChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quote.messageId != widget.quote.messageId ||
        oldWidget.quote.hasSourceRange != widget.quote.hasSourceRange) {
      unawaited(_checkSource());
    }
    if (oldWidget.flashRevision != widget.flashRevision &&
        widget.flashRevision != 0) {
      _flashTimer?.cancel();
      _flash = true;
      _flashTimer = Timer(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _flash = false);
      });
    }
  }

  // Standalone readers can preview the quote without a conversation to jump in.
  bool get _canJump => widget.quote.hasSourceRange && _actions != null;

  Future<void> _jump() async {
    if (!_canJump) return;
    final found = await _actions?.onJump(widget.quote);
    if (mounted && found != null) setState(() => _missing = !found);
  }

  Widget _preview(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final timestamp = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(widget.quote.createdAt.toLocal()));
    return SelectionPanel(
      title: l10n.selectionQuote,
      onClose: () => Navigator.pop(context),
      actions: Row(
        children: [
          if (_canJump)
            Expanded(
              child: IosTextButton(
                label: l10n.quoteJumpToSource,
                icon: LucideIcons.arrowUpRight,
                onPressed: () {
                  Navigator.pop(context);
                  unawaited(_jump());
                },
              ),
            ),
          if (widget.onRemove != null)
            Expanded(
              child: IosTextButton(
                label: l10n.quoteRemove,
                icon: LucideIcons.x,
                color: cs.onSurfaceVariant,
                onPressed: () {
                  Navigator.pop(context);
                  widget.onRemove!();
                },
              ),
            ),
        ],
      ),
      children: [
        Text(
          [
            widget.quote.model ?? l10n.userProviderDefaultUserName,
            timestamp,
          ].join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SelectableText(
          widget.quote.text,
          style: TextStyle(fontSize: 15, height: 1.6, color: cs.onSurface),
        ),
        if (_missing)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.quoteSourceMissing,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ),
      ],
    );
  }

  Future<void> _tap() async {
    if (_canJump && widget.onRemove == null) {
      await _jump();
      return;
    }
    await _checkSource();
    if (!mounted) return;
    await showSelectionSheet(context, builder: _preview);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final body = DefaultTextStyle.of(context).style.merge(widget.style);
    final size = (body.fontSize ?? 14) * 1.14;
    final color = _missing ? cs.onSurfaceVariant : cs.onSurface;
    final child = ColoredBox(
      color: widget.selected || _flash
          ? cs.primary.withValues(alpha: dark ? .34 : .22)
          : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.only(left: 1, right: 4),
        child: Text.rich(
          TextSpan(
            style: body.copyWith(
              color: color.withValues(alpha: dark ? .95 : .90),
              decoration: _missing ? TextDecoration.lineThrough : null,
            ),
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(
                    LucideIcons.messageCircleMore,
                    size: size,
                    color: color.withValues(alpha: dark ? .88 : .80),
                  ),
                ),
              ),
              const WidgetSpan(child: SizedBox(width: 4)),
              TextSpan(text: '“${quotePreview(widget.quote.text)}”'),
            ],
          ),
          maxLines: 1,
        ),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: Semantics(button: true, label: widget.quote.text, child: child),
    );
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }
}
