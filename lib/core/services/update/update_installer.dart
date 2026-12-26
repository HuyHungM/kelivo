import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import 'update_manifest.dart';

class UpdateInstaller {
  Future<bool> canInstall(UpdatePlatform platform) async =>
      platform.target == UpdateTarget.android;

  Future<bool> get hasInstallPermission =>
      Permission.requestInstallPackages.isGranted;
  Future<bool> requestInstallPermission() async =>
      (await Permission.requestInstallPackages.request()).isGranted;

  Future<bool> openPackage(File package) async {
    if (!Platform.isAndroid) return false;
    return (await OpenFilex.open(
          package.path,
          type: 'application/vnd.android.package-archive',
        )).type ==
        ResultType.done;
  }

  Future<bool> openLink(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);
}
