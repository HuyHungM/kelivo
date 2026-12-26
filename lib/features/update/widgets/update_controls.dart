import 'package:flutter/material.dart';

import '../../../core/providers/update_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/ios_tactile.dart';
import '../../../shared/widgets/snackbar.dart';
import '../../../theme/app_semantic_colors.dart';

const updateDetailsRouteName = 'kelivo-update-details';
const updateDetailsIconSize = 52.0;

Future<void> openInstalledReleaseLink(
  BuildContext context,
  UpdateProvider update,
) async {
  if (!await update.openInstalledRelease() && context.mounted) {
    showAppSnackBar(
      context,
      message: AppLocalizations.of(context)!.appUpdateOpenFailed,
      type: NotificationType.error,
    );
  }
}

ResizeImage updateDetailsIcon(BuildContext context) => ResizeImage(
  const AssetImage('assets/app_icon.png'),
  width: (updateDetailsIconSize * MediaQuery.devicePixelRatioOf(context))
      .ceil(),
);

Color updatePanelSurface(BuildContext context) {
  final cs = Theme.of(context).colorScheme;
  const graphite = Color(0xff2a2a2b);
  if (cs.brightness == Brightness.dark && cs.surface == Colors.black) {
    return graphite;
  }
  return context.appColors.surfaceCard;
}

Color updatePanelFill(BuildContext context) {
  final cs = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    cs.onSurface.withValues(
      alpha: cs.brightness == Brightness.dark ? .045 : .08,
    ),
    updatePanelSurface(context),
  );
}

const updateSheetRadius = BorderRadius.vertical(top: Radius.circular(28));

String updateSize(int bytes) => '${(bytes / 1000000).toStringAsFixed(1)} MB';
String updateProgress(UpdateProvider u) =>
    '${(u.progress * 100).floor()}% · ${(u.received / 1000000).toStringAsFixed(1)} / ${updateSize(u.total)}';

class UpdateSheetHandle extends StatelessWidget {
  const UpdateSheetHandle({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 36,
      height: 5,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}

class UpdateButton extends StatelessWidget {
  const UpdateButton(
    this.label,
    this.onTap, {
    super.key,
    this.primary = false,
    this.tonal = false,
    this.wide = false,
    this.card = false,
    this.dense = false,
    this.outlineColor,
    this.iconAfter = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary, tonal, wide, card, dense, iconAfter;
  final Color? outlineColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (background, foreground) = switch ((primary, tonal, outlineColor)) {
      (_, _, final Color color) => (Colors.transparent, color),
      (true, _, _) => (cs.primary, cs.onPrimary),
      (_, true, _) => (updatePanelFill(context), cs.onSurface),
      _ => (
        Colors.transparent,
        cs.onSurface.withValues(
          alpha: cs.brightness == Brightness.dark ? .68 : .66,
        ),
      ),
    };
    final (height, radius, fontSize, padding) = switch ((card, dense, wide)) {
      (true, _, _) => (36.0, 18.0, 14.0, 16.0),
      (_, true, _) => (32.0, 12.0, 14.0, 14.0),
      (_, _, true) => (48.0, 14.0, 16.0, 16.0),
      _ => (44.0, 12.0, 15.0, primary || tonal ? 16.0 : 8.0),
    };
    final glyph = icon == null
        ? null
        : Icon(icon, size: wide && !iconAfter ? 18 : 16, color: foreground);
    return SizedBox(
      width: wide ? double.infinity : null,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: Opacity(
          opacity: onTap == null ? .45 : 1,
          child: IosCardPress(
            onTap: onTap,
            haptics: false,
            focusable: true,
            baseColor: background,
            pressedScale: .98,
            duration: const Duration(milliseconds: 140),
            borderRadius: BorderRadius.circular(radius),
            border: outlineColor == null
                ? null
                : Border.all(color: outlineColor!.withValues(alpha: .28)),
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    if (!iconAfter && glyph != null) glyph,
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foreground,
                        fontSize: fontSize,
                        fontWeight: wide || card
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    if (iconAfter && glyph != null) glyph,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
