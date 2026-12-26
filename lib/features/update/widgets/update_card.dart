import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/update_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/interactive_drawer.dart';
import '../../../shared/widgets/ios_tactile.dart';
import '../pages/update_details.dart';
import '../pages/update_install_action.dart';
import 'update_controls.dart';

class UpdateCard extends StatelessWidget {
  const UpdateCard({super.key});
  @override
  Widget build(BuildContext context) {
    final u = context.watch<UpdateProvider?>();
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: u == null || !u.visible
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: _CardContent(u: u),
            ),
    );
  }
}

class _CardContent extends StatefulWidget {
  const _CardContent({required this.u});
  final UpdateProvider u;

  @override
  State<_CardContent> createState() => _CardContentState();
}

class _CardContentState extends State<_CardContent> {
  int? _iconWidth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final icon = updateDetailsIcon(context);
    if (_iconWidth == icon.width) return;
    _iconWidth = icon.width;
    unawaited(precacheImage(icon, context));
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final version = u.release!.version;
    final dark = cs.brightness == Brightness.dark;
    final failed = u.phase == UpdatePhase.failed;
    final accent = failed ? cs.error : cs.primary;
    final shape = BorderRadius.circular(16);
    final external = u.external;
    final reduce = MediaQuery.disableAnimationsOf(context);
    void details() {
      showUpdateDetails(context);
      InteractiveDrawer.maybeControllerOf(context)?.close();
    }

    final (icon, title, sub, label, action) = switch (u.phase) {
      UpdatePhase.available => (
        LucideIcons.circleArrowUp,
        l.appUpdateNew(version),
        external
            ? l.appUpdateReleaseHint
            : '${l.appUpdateCurrent(u.currentVersion)} · ${updateSize(u.total)}',
        external ? l.appUpdateView : l.appUpdateUpdate,
        external ? details : u.download,
      ),
      UpdatePhase.downloading => (
        LucideIcons.download,
        l.appUpdateDownloading(version),
        updateProgress(u),
        l.appUpdateCancelDownload,
        u.cancelDownload,
      ),
      UpdatePhase.failed => (
        LucideIcons.triangleAlert,
        u.invalidPackage ? l.appUpdateInvalidPackage : l.appUpdateInterrupted,
        u.invalidPackage
            ? l.appUpdateInvalidHint
            : l.appUpdatePartial(updateSize(u.received)),
        u.invalidPackage ? l.appUpdateDownloadAgain : l.appUpdateResume,
        u.download,
      ),
      UpdatePhase.ready => (
        LucideIcons.circleCheck,
        l.appUpdateReady,
        l.appUpdateInstallHint(version),
        l.appUpdateInstall,
        () => runUpdateInstall(context),
      ),
      UpdatePhase.installing => (
        LucideIcons.refreshCw,
        l.appUpdateInstalling(version),
        l.appUpdateDownloaded,
        '',
        null,
      ),
      UpdatePhase.idle => (LucideIcons.circleArrowUp, '', '', '', null),
    };
    final downloading = u.phase == UpdatePhase.downloading;
    return ClipRRect(
      borderRadius: shape,
      child: IosCardPress(
        onTap: details,
        focusable: true,
        haptics: false,
        baseColor: accent.withValues(
          alpha: failed ? (dark ? .12 : .08) : (dark ? .16 : .10),
        ),
        border: Border.all(
          color: accent.withValues(
            alpha: failed ? (dark ? .28 : .20) : (dark ? .32 : .22),
          ),
        ),
        borderRadius: shape,
        child: LayoutBuilder(
          builder: (context, bounds) => Stack(
            children: [
              if (downloading)
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    duration: reduce
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    tween: Tween(end: u.progress),
                    builder: (ctx, f, _) => FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: f,
                      child: ColoredBox(
                        color: accent.withValues(alpha: dark ? .20 : .16),
                      ),
                    ),
                  ),
                ),
              ConstrainedBox(
                // The surrounding card border takes one point on either side.
                constraints: const BoxConstraints(minHeight: 62),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                  child: Row(
                    spacing: 12,
                    children: [
                      AnimatedSwitcher(
                        duration: reduce
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        switchInCurve: Curves.easeOut,
                        child: Icon(
                          icon,
                          key: ValueKey(icon),
                          color: accent,
                          size: 20,
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: reduce
                              ? Duration.zero
                              : const Duration(milliseconds: 200),
                          switchInCurve: Curves.easeOut,
                          layoutBuilder: (current, previous) => Stack(
                            alignment: AlignmentDirectional.centerStart,
                            children: [...previous, ?current],
                          ),
                          child: Column(
                            key: ValueKey(u.phase),
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                              Text(
                                u.openFailed ? l.appUpdateOpenFailed : sub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.33,
                                  color: cs.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (action != null)
                        if (downloading)
                          IosIconButton(
                            icon: LucideIcons.x,
                            size: 16,
                            minSize: 40,
                            borderRadius: 20,
                            tooltip: label,
                            onTap: action,
                          )
                        else
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: bounds.maxWidth * .4,
                            ),
                            child: UpdateButton(
                              label,
                              action,
                              card: true,
                              primary: !failed,
                              outlineColor: failed ? accent : null,
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
