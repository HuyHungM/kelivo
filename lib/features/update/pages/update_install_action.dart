import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/update_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/update_controls.dart';

Future<void> runUpdateInstall(BuildContext context) {
  final update = context.read<UpdateProvider>();
  return update.confirmInstall(() => _confirmInstall(context, update));
}

Future<void> _confirmInstall(BuildContext context, UpdateProvider u) async {
  final l = AppLocalizations.of(context)!;
  final overDetails =
      ModalRoute.of(context)?.settings.name == updateDetailsRouteName;
  final barrier = overDetails
      ? Colors.transparent
      : Colors.black.withValues(
          alpha: Theme.of(context).brightness == Brightness.dark ? .5 : .28,
        );
  if (!await u.installer.hasInstallPermission) {
    if (!context.mounted) return;
    final allow = await showModalBottomSheet<bool>(
      context: context,
      barrierColor: barrier,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: updatePanelSurface(context),
      shape: const RoundedRectangleBorder(borderRadius: updateSheetRadius),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const UpdateSheetHandle(),
              const SizedBox(height: 16),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Theme.of(
                    ctx,
                  ).colorScheme.primary.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  LucideIcons.shieldCheck,
                  size: 28,
                  color: Theme.of(ctx).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l.appUpdatePermission,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(l.appUpdatePermissionHint, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              UpdateButton(
                l.appUpdatePermissionOpen,
                () => Navigator.pop(ctx, true),
                primary: true,
                wide: true,
              ),
              UpdateButton(
                l.appUpdatePermissionLater,
                () => Navigator.pop(ctx, false),
              ),
            ],
          ),
        ),
      ),
    );
    if (allow != true || !await u.installer.requestInstallPermission()) return;
  }
  await u.install();
}
