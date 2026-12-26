import 'package:flutter/material.dart';

import 'package:Kelivo/features/workspace/pages/environment_page_mobile_layout.dart';

export 'package:Kelivo/features/workspace/widgets/environment/environment_pane.dart';
export 'package:Kelivo/features/workspace/widgets/environment/environment_status_chip.dart';

class EnvironmentPage extends StatelessWidget {
  const EnvironmentPage({super.key});

  @override
  Widget build(BuildContext context) => const EnvironmentPageMobileLayout();
}

Future<void> openEnvironmentPage(BuildContext context) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(builder: (_) => const EnvironmentPage()),
  );
}
