import 'package:flutter/material.dart';

import 'form_sheet.dart';

Future<T?> showAdaptiveForm<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showFormSheet<T>(context, builder: builder);

class AdaptiveForm extends StatelessWidget {
  const AdaptiveForm({
    super.key,
    required this.title,
    required this.children,
    this.actions,
  });

  final String title;
  final List<Widget> children;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => FormSheet(
    title: title,
    actions: actions,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
    children: children,
  );
}
