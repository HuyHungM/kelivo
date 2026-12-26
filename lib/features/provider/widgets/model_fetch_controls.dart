part of 'model_fetch_picker.dart';

// A held key performs one discrete action. Consume repeats before they reach
// the default activation shortcuts on MaterialApp.
const _fetchActionShortcuts = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
      ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.enter): DoNothingIntent(),
  SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false):
      ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.numpadEnter): DoNothingIntent(),
  SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
      ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.space): DoNothingIntent(),
};

extension _FetchColors on BuildContext {
  Color get _ink => Theme.of(this).colorScheme.onSurface;
  Color get _accent => Theme.of(this).colorScheme.primary;
  bool get _dark => Theme.of(this).brightness == Brightness.dark;
  Color get _muted => _ink.withValues(alpha: _dark ? .68 : .64);
  Color get _faint => _ink.withValues(alpha: _dark ? .45 : .44);
  Color get _fill => _ink.withValues(alpha: _dark ? .07 : .055);
  Color get _strongFill => _ink.withValues(alpha: _dark ? .16 : .12);
  Color get _accentFill => _accent.withValues(alpha: _dark ? .14 : .10);
}

const _digits = [FontFeature.tabularFigures()];

class _FetchControls extends StatelessWidget {
  const _FetchControls({
    required this.providerKey,
    required this.providerName,
    required this.search,
    required this.focus,
    required this.filter,
    required this.counts,
    required this.loading,
    required this.onSearch,
    required this.onClear,
    required this.onFilter,
    required this.allFolded,
    required this.onFold,
    required this.onRefresh,
  });
  final bool loading, allFolded;
  final String providerKey, providerName;
  final TextEditingController search;
  final FocusNode focus;
  final _FetchFilter filter;
  final Map<_FetchFilter, int> counts;
  final ValueChanged<String> onSearch;
  final ValueChanged<_FetchFilter> onFilter;
  final VoidCallback onClear, onRefresh;
  final VoidCallback? onFold;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const side = 40.0;
    const r = 12.0;
    final title = Text(
      l.modelFetchTitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 15, fontWeight: AppFontWeights.semibold),
    );
    final detail = providerName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 2),
          child: Row(
            children: [
              ProviderAvatar(
                providerKey: providerKey,
                displayName: providerName,
                framed: false,
                size: 18,
                iconScale: 14 / 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Flexible(child: title),
                    if (detail.isNotEmpty) ...[
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: context._faint,
                            fontFamily: null,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IosIconButton(
                icon: LucideIcons.refreshCw,
                tooltip: l.modelFetchRefresh,
                size: 16,
                minSize: 40,
                padding: EdgeInsets.zero,
                borderRadius: 11,
                color: context._muted,
                enabled: !loading,
                onTap: loading ? null : onRefresh,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ListenableBuilder(
                      listenable: focus,
                      builder: (context, _) => AnimatedContainer(
                        duration: handoffDuration(context, 150),
                        height: side,
                        padding: EdgeInsetsDirectional.only(start: 12, end: 4),
                        decoration: BoxDecoration(
                          color: focus.hasFocus
                              ? context._strongFill
                              : context._fill,
                          borderRadius: BorderRadius.circular(r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.search,
                              size: 16,
                              color: context._faint,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: PlainTextInput(
                                controller: search,
                                focusNode: focus,
                                autofocus: false,
                                placeholder: l.modelFetchSearchHint,
                                singleLinePlaceholder: true,
                                style: TextStyle(fontSize: 14),
                                placeholderStyle: TextStyle(
                                  color: context._faint,
                                  fontSize: 14,
                                ),
                                onChanged: onSearch,
                                textInputAction: TextInputAction.search,
                              ),
                            ),
                            if (search.text.isNotEmpty)
                              IosIconButton(
                                icon: LucideIcons.x,
                                size: 15,
                                minSize: 40,
                                padding: EdgeInsets.zero,
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).clearButtonTooltip,
                                color: context._faint,
                                onTap: onClear,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: allFolded ? context._accentFill : context._fill,
                      borderRadius: BorderRadius.circular(r),
                    ),
                    child: IosIconButton(
                      icon: allFolded
                          ? LucideIcons.chevronsUpDown
                          : LucideIcons.chevronsDownUp,
                      minSize: side,
                      size: 17,
                      padding: EdgeInsets.zero,
                      borderRadius: r,
                      color: allFolded ? context._accent : context._muted,
                      enabled: onFold != null,
                      onTap: onFold,
                      tooltip: allFolded
                          ? l.modelSelectSheetExpandAll
                          : l.modelSelectSheetCollapseAll,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: _FilterStrip(
                  filter: filter,
                  counts: counts,
                  onFilter: onFilter,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterStrip extends StatelessWidget {
  const _FilterStrip({
    required this.filter,
    required this.counts,
    required this.onFilter,
  });
  final _FetchFilter filter;
  final Map<_FetchFilter, int> counts;
  final ValueChanged<_FetchFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget chip(_FetchFilter f) {
      final selected = filter == f,
          color = filter == f ? context._accent : context._muted;
      final icon = switch (f) {
        _FetchFilter.reasoning => SvgPicture.asset(
          'assets/icons/deepthink.svg',
          width: 12,
          height: 12,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
        _FetchFilter.vision => Icon(LucideIcons.eye, size: 12, color: color),
        _FetchFilter.embedding => Icon(
          LucideIcons.binary,
          size: 12,
          color: color,
        ),
        _FetchFilter.image => Icon(LucideIcons.image, size: 12, color: color),
        _FetchFilter.video => Icon(LucideIcons.video, size: 12, color: color),
        _FetchFilter.decision => Icon(
          LucideIcons.gitBranch,
          size: 12,
          color: color,
        ),
        _ => null,
      };
      return Semantics(
        button: true,
        selected: selected,
        child: IosCardPress(
          key: ValueKey('fetch-filter-${f.name}'),
          haptics: false,
          onTap: () => onFilter(f),
          baseColor: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 9),
              constraints: const BoxConstraints(minHeight: 28),
              decoration: BoxDecoration(
                color: selected ? context._accentFill : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  ?icon,
                  Text(
                    f.label(l),
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: selected
                          ? AppFontWeights.semibold
                          : AppFontWeights.medium,
                    ),
                  ),
                  Text(
                    '${counts[f]}',
                    style: TextStyle(
                      color: color.withValues(alpha: color.a * .72),
                      fontSize: 11,
                      fontFeatures: _digits,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final chips = [for (final f in _FetchFilter.values) chip(f)];
    final strip = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.only(end: 16),
      child: Row(spacing: 4, children: chips),
    );
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: const [Colors.white, Colors.transparent],
        stops: [(1 - 18 / math.max(1, rect.width)).clamp(0, 1), 1],
      ).createShader(rect, textDirection: Directionality.of(context)),
      child: strip,
    );
  }
}

class _FetchFooter extends StatelessWidget {
  const _FetchFooter({
    required this.filter,
    required this.filtering,
    required this.total,
    required this.added,
    required this.onSelect,
    required this.onInvert,
  });
  final bool filtering;
  final _FetchFilter filter;
  final int total, added;
  final VoidCallback onSelect, onInvert;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final summary = filtering
        ? l.modelFetchFilteredSummary(added, total)
        : l.modelFetchSummary(added, total);
    final onlyRemove = filter == _FetchFilter.added;
    Widget link(String label, bool primary, VoidCallback tap) => IosCardPress(
      baseColor: Colors.transparent,
      onTap: tap,
      focusable: false,
      shortcuts: _fetchActionShortcuts,
      haptics: false,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: primary ? context._accent : context._muted,
                fontWeight: primary
                    ? AppFontWeights.semibold
                    : AppFontWeights.medium,
              ),
            ),
          ),
        ),
      ),
    );
    final spans = <InlineSpan>[];
    var end = 0;
    for (final number in RegExp(r'\d+').allMatches(summary)) {
      spans.add(TextSpan(text: summary.substring(end, number.start)));
      spans.add(
        TextSpan(
          text: number.group(0),
          style: TextStyle(
            color: context._muted,
            fontWeight: AppFontWeights.semibold,
          ),
        ),
      );
      end = number.end;
      if (!filtering) break;
    }
    spans.add(TextSpan(text: summary.substring(end)));
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      child: OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        overflowAlignment: OverflowBarAlignment.start,
        spacing: 4,
        children: [
          Text.rich(
            TextSpan(children: spans),
            style: TextStyle(
              fontSize: 12,
              color: context._faint,
              fontFeatures: _digits,
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              link(
                onlyRemove
                    ? l.modelFetchRemoveAll
                    : added == total
                    ? l.sideDrawerSelectionDeselectAll
                    : l.mcpAssistantSheetSelectAll,
                !onlyRemove,
                onSelect,
              ),
              if (!onlyRemove) ...[
                Container(
                  width: 3,
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.appColors.hairlineStrong,
                  ),
                ),
                link(l.modelFetchInvertTooltip, false, onInvert),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FetchStateView extends StatelessWidget {
  const _FetchStateView({
    required this.action,
    this.error,
    this.filtered = false,
  });
  final String? error;
  final bool filtered;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!, cs = Theme.of(context).colorScheme;
    final hasError = error != null;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: hasError
                    ? cs.error.withValues(alpha: context._dark ? .14 : .10)
                    : context._fill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                hasError ? LucideIcons.circleAlert : LucideIcons.searchX,
                size: 22,
                color: hasError ? cs.error : context._muted,
              ),
            ),
            Text(
              hasError
                  ? l.modelFetchFailed
                  : filtered
                  ? l.modelSelectSheetNoMatches
                  : l.providerDetailPageNoModelsTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: AppFontWeights.semibold,
              ),
            ),
            if (hasError || filtered)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Text(
                  hasError
                      ? l.modelFetchFailureHint
                      : l.modelSelectSheetNoMatchesHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 18 / 12.5,
                    color: context._muted,
                  ),
                ),
              ),
            if (error case final detail?)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context._fill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: context._muted,
                    ),
                  ),
                ),
              ),
            const SizedBox.shrink(),
            IosCardPress(
              onTap: action,
              focusable: true,
              shortcuts: _fetchActionShortcuts,
              baseColor: filtered && !hasError
                  ? context._accentFill
                  : cs.primary,
              borderRadius: BorderRadius.circular(11),
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    if (!filtered || hasError)
                      Icon(
                        LucideIcons.refreshCw,
                        size: 14,
                        color: cs.onPrimary,
                      ),
                    Text(
                      filtered && !hasError
                          ? l.modelSelectSheetResetFilters
                          : l.modelFetchRefresh,
                      style: TextStyle(
                        fontSize: 13,
                        color: filtered && !hasError
                            ? cs.primary
                            : cs.onPrimary,
                        fontWeight: AppFontWeights.semibold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
