import 'package:flutter/material.dart';

import 'form_sheet.dart';
import 'ios_form_text_field.dart';

/// Owns the controller until the dialog's closing animation is finished.
class TextInputDialog extends StatefulWidget {
  const TextInputDialog({
    super.key,
    required this.title,
    required this.hint,
    required this.submitLabel,
    required this.valid,
    this.initialValue = '',
    this.invalidMessage,
    this.cancelLabel,
    this.keyboardType,
  });
  final String title;
  final String hint;
  final String submitLabel;
  final String initialValue;
  final String? invalidMessage;
  final String? cancelLabel;
  final TextInputType? keyboardType;
  final bool Function(String) valid;

  @override
  State<TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<TextInputDialog> {
  late final controller = TextEditingController(text: widget.initialValue);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = controller.text.trim();
    if (widget.valid(value)) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final valid = widget.valid(controller.text.trim());
    return FormSheet(
      title: widget.title,
      actions: FormSheetActions(
        cancelLabel:
            widget.cancelLabel ??
            MaterialLocalizations.of(context).cancelButtonLabel,
        confirmLabel: widget.submitLabel,
        onCancel: () => Navigator.of(context).pop(),
        onConfirm: valid ? _submit : null,
      ),
      children: [
        IosFormTextField(
          label: '',
          controller: controller,
          hintText: widget.hint,
          autofocus: true,
          keyboardType: widget.keyboardType,
          inlineLabel: false,
          outerPadding: EdgeInsets.zero,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
        if (!valid &&
            controller.text.isNotEmpty &&
            widget.invalidMessage != null)
          Text(
            widget.invalidMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
