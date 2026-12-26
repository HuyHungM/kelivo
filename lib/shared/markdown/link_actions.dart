import 'package:flutter/material.dart';
import 'package:markstream/markstream.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/snackbar.dart';

final _scheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');
Uri? linkDestinationUri(String raw) {
  var url = raw.trim();
  if (url.length >= 2 &&
      ((url.startsWith('"') && url.endsWith('"')) ||
          (url.startsWith("'") && url.endsWith("'")))) {
    url = url.substring(1, url.length - 1).trim();
  }
  if (url.isEmpty) return null;
  if (url.startsWith('//')) {
    url = 'https:$url';
  } else if (!_scheme.hasMatch(url)) {
    url = 'https://$url';
  }
  final uri = Uri.tryParse(url);
  if (uri == null ||
      ((uri.isScheme('http') || uri.isScheme('https')) && uri.host.isEmpty)) {
    return null;
  }
  return uri;
}

MarkstreamLinkTarget? externalLinkTarget(String destination) {
  final uri = linkDestinationUri(destination);
  if (uri == null) return null;
  return MarkstreamLinkTarget(uri.toString(), (context) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: l10n.chatMessageWidgetOpenLinkError,
          type: NotificationType.error,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: l10n.chatMessageWidgetCannotOpenUrl(uri.toString()),
          type: NotificationType.error,
        );
      }
    }
  });
}

Future<void> openResolvedLink(
  BuildContext context,
  MarkstreamLinkTarget? target,
) async {
  if (target != null) {
    await target.open(context);
  } else {
    showAppSnackBar(
      context,
      message: AppLocalizations.of(context)!.chatMessageWidgetOpenLinkError,
      type: NotificationType.error,
    );
  }
}
