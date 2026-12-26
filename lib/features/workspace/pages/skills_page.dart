import 'package:Kelivo/features/workspace/pages/skills_page_mobile_layout.dart';
import 'package:flutter/material.dart';

export 'package:Kelivo/features/workspace/widgets/skills/skills_pane.dart';

class SkillsPage extends StatelessWidget {
  const SkillsPage({super.key});

  @override
  Widget build(BuildContext context) => const SkillsPageMobileLayout();
}

Future<void> openSkillsPage(BuildContext context) {
  return Navigator.of(
    context,
  ).push<void>(MaterialPageRoute<void>(builder: (_) => const SkillsPage()));
}
