import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/external_backup_auto_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/backup/backup_cancel_token.dart';
import '../../../core/services/backup/backup_encryption.dart';
import '../../../icons/lucide_adapter.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/action_sheet.dart';
import '../../../shared/widgets/form_sheet.dart';
import '../../../shared/widgets/ios_settings_rows.dart';
import '../../../shared/widgets/ios_switch.dart';
import '../../../shared/widgets/snackbar.dart';
import '../../settings/widgets/custom_theme_widgets.dart';
import '../backup_restore_error_message.dart';
import 'backup_encryption_tile.dart';

class ExternalBackupControls extends StatefulWidget {
  const ExternalBackupControls({super.key});
  @override
  State<ExternalBackupControls> createState() => _ExternalBackupControlsState();
}

class _ExternalBackupControlsState extends State<ExternalBackupControls> {
  bool _editing = false;

  Future<void> _edit(Future<void> Function() action) async {
    if (_editing) return;
    setState(() => _editing = true);
    try {
      await action();
    } on BackupCancelledException {
      return;
    } catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        showAppSnackBar(
          context,
          message: error is BackupDecryptionException
              ? l10n.backupAutoFailedPassword
              : backupRestoreErrorMessage(l10n, error),
          type: NotificationType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _editing = false);
    }
  }

  Future<void> _toggle(bool value) async {
    final auto = context.read<ExternalBackupAutoProvider>();
    final settings = context.read<SettingsProvider>();
    final l10n = AppLocalizations.of(context)!;
    String? password;
    if (value && settings.backupEncryptionEnabled) {
      password = await backupPasswordForRemembering(context);
      if (!mounted) return;
      if (!settings.backupPasswordRemembered) {
        final remember = await showAppDialog<bool>(
          context,
          maxWidth: 390,
          child: Builder(
            builder: (dialog) => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.backupAutoRememberPasswordTitle,
                    style: Theme.of(dialog).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.backupAutoRememberPasswordMessage),
                  const SizedBox(height: 18),
                  FormSheetActions(
                    cancelLabel: l10n.backupAutoRememberPasswordDecline,
                    confirmLabel: l10n.backupAutoRememberPasswordConfirm,
                    onCancel: () => Navigator.pop(dialog, false),
                    onConfirm: () => Navigator.pop(dialog, true),
                  ),
                ],
              ),
            ),
          ),
        );
        if (!mounted) return;
        if (remember != true) {
          showAppSnackBar(
            context,
            message: l10n.backupAutoRememberDeclined,
            type: NotificationType.info,
          );
          return;
        }
      }
    }
    await auto.enable(value, password: password);
  }

  @override
  Widget build(BuildContext context) {
    final auto = context.watch<ExternalBackupAutoProvider>();
    context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context)!;
    final options = auto.available;
    final destination = auto.destination;
    final eligible = options.contains(destination);
    final editable = !_editing && !auto.busy;
    String label(BackupDestination v) => switch (v) {
      BackupDestination.webdav => l10n.backupAutoDestinationWebDav,
      BackupDestination.s3 => l10n.backupAutoDestinationS3,
    };
    final toggle = editable && (eligible || auto.enabled)
        ? (bool v) => _edit(() => _toggle(v))
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IosNavRow(
          icon: Lucide.Calendar,
          label: l10n.backupAutoEnableTitle,
          subtitle: l10n.backupAutoEnableHint,
          subtitleMaxLines: null,
          caption: eligible ? null : l10n.backupAutoNeedRemoteHint,
          onTap: toggle == null ? null : () => toggle(!auto.enabled),
          trailing: IosSwitch(
            key: const ValueKey('external-backup-auto-switch'),
            value: auto.enabled,
            onChanged: toggle,
            semanticLabel: l10n.backupAutoEnableTitle,
          ),
        ),
        if (options.length > 1 || (options.isNotEmpty && !eligible))
          IosNavRow(
            label: l10n.backupAutoDestinationTitle,
            icon: Lucide.Upload,
            detailText: eligible ? label(destination!) : null,
            onTap: !editable
                ? null
                : () => showMobileActionSheet(
                    context,
                    title: l10n.backupAutoDestinationTitle,
                    items: [
                      for (final v in options)
                        ActionSheetItem(
                          icon: Lucide.Upload,
                          label: label(v),
                          checked: v == destination,
                          onTap: () => _edit(() => auto.select(v)),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}

class ExternalBackupCancelRow extends StatelessWidget {
  const ExternalBackupCancelRow({super.key});
  @override
  Widget build(BuildContext context) {
    final auto = context.watch<ExternalBackupAutoProvider>();
    if (!auto.busy) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return IosNavRow(
      icon: Lucide.X,
      label: l10n.backupPageCancel,
      subtitle: l10n.backupRunningInBackground,
      onTap: auto.cancellable ? auto.cancel : null,
    );
  }
}
