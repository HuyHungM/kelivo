import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_semantic_colors.dart';
import 'emoji_text.dart';
import 'form_sheet.dart';
import 'ios_form_text_field.dart';
import 'ios_tactile.dart';

/// Shared by avatar editors on mobile and desktop.
Future<String?> showEmojiPickerDialog(
  BuildContext context, {
  String? title,
  String? hintText,
}) => showFormSheet<String>(
  context,
  builder: (_) => _EmojiPickerDialog(title: title, hintText: hintText),
);

class _EmojiPickerDialog extends StatefulWidget {
  const _EmojiPickerDialog({this.title, this.hintText});
  final String? title;
  final String? hintText;
  @override
  State<_EmojiPickerDialog> createState() => _EmojiPickerDialogState();
}

class _EmojiPickerDialogState extends State<_EmojiPickerDialog> {
  final controller = TextEditingController();
  bool get valid {
    final value = controller.text.trim();
    return value.isNotEmpty && value.characters.length == 1;
  }

  void submit() {
    if (valid) Navigator.of(context).pop(controller.text.trim());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  static const List<String> quick = <String>[
    '😀',
    '😁',
    '😂',
    '🤣',
    '😃',
    '😄',
    '😅',
    '😊',
    '😍',
    '😘',
    '😗',
    '😙',
    '😚',
    '🙂',
    '🤗',
    '🤩',
    '🫶',
    '🤝',
    '👍',
    '👎',
    '👋',
    '🙏',
    '💪',
    '🔥',
    '✨',
    '🌟',
    '💡',
    '🎉',
    '🎊',
    '🎈',
    '🌈',
    '☀️',
    '🌙',
    '⭐',
    '⚡',
    '☁️',
    '❄️',
    '🌧️',
    '🍎',
    '🍊',
    '🍋',
    '🍉',
    '🍇',
    '🍓',
    '🍒',
    '🍑',
    '🥭',
    '🍍',
    '🥝',
    '🍅',
    '🥕',
    '🌽',
    '🍞',
    '🧀',
    '🍔',
    '🍟',
    '🍕',
    '🌮',
    '🌯',
    '🍣',
    '🍜',
    '🍰',
    '🍪',
    '🍩',
    '🍫',
    '🍻',
    '☕',
    '🧋',
    '🥤',
    '⚽',
    '🏀',
    '🏈',
    '🎾',
    '🏐',
    '🎮',
    '🎧',
    '🎸',
    '🎹',
    '🎺',
    '📚',
    '✏️',
    '💼',
    '💻',
    '🖥️',
    '📱',
    '🛩️',
    '✈️',
    '🚗',
    '🚕',
    '🚙',
    '🚌',
    '🚀',
    '🛰️',
    '🧠',
    '🫀',
    '💊',
    '🩺',
    '🐶',
    '🐱',
    '🐭',
    '🐹',
    '🐰',
    '🦊',
    '🐻',
    '🐼',
    '🐨',
    '🐯',
    '🦁',
    '🐮',
    '🐷',
    '🐸',
    '🐵',
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return FormSheet(
      title: widget.title ?? l10n.assistantEditEmojiDialogTitle,
      actions: FormSheetActions(
        cancelLabel: l10n.assistantEditEmojiDialogCancel,
        confirmLabel: l10n.assistantEditEmojiDialogSave,
        onCancel: () => Navigator.of(context).pop(),
        onConfirm: valid ? submit : null,
      ),
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.appColors.surfaceFill,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: EmojiText(
                controller.text.isEmpty
                    ? '🙂'
                    : controller.text.characters.first,
                fontSize: 28,
                optimizeEmojiAlign: true,
                nudge: Offset.zero,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: IosFormTextField(
                label: '',
                inlineLabel: false,
                outerPadding: EdgeInsets.zero,
                controller: controller,
                autofocus: true,
                hintText: widget.hintText ?? l10n.assistantEditEmojiDialogHint,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => submit(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: quick.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 60,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) => IosCardPress(
            focusable: true,
            haptics: false,
            pressedBlendStrength: .04,
            baseColor: cs.primary.withValues(alpha: .06),
            borderRadius: BorderRadius.circular(10),
            onTap: () => Navigator.of(context).pop(quick[index]),
            child: Center(
              child: EmojiText(
                quick[index],
                fontSize: 22,
                optimizeEmojiAlign: true,
                nudge: Offset.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
