import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/providers/assistant_provider.dart';
import '../../../core/models/assistant.dart';
import '../../../shared/widgets/ios_tactile.dart';
import '../../../core/services/haptics.dart';
import '../../../shared/widgets/emoji_text.dart';
import '../../../shared/widgets/avatar_image.dart';
import '../../../theme/app_font_weights.dart';
import 'package:Kelivo/theme/app_semantic_colors.dart';
import '../../../shared/widgets/section_card.dart';

// Show an assistant picker for moving a topic.
// Uses the mobile bottom sheet at every width.
// Returns selected assistant id, or null if cancelled.
Future<String?> showAssistantMoveSelector(
  BuildContext context, {
  String? excludeAssistantId,
}) async {
  final ap = context.read<AssistantProvider>();
  final List<Assistant> assistants = excludeAssistantId == null
      ? List.of(ap.assistants)
      : ap.assistants.where((a) => a.id != excludeAssistantId).toList();

  final cs = Theme.of(context).colorScheme;
  final maxHeight = MediaQuery.of(context).size.height * 0.8;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.overlaySurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: cs.onSurface.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.sideDrawerChooseAssistantTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: AppFontWeights.emphasis,
                      ),
                    ),
                  ),
                  ...assistants.map((a) => _assistantRow(ctx, a)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _assistantAvatar(BuildContext context, Assistant a, {double size = 28}) {
  final cs = Theme.of(context).colorScheme;
  final av = (a.avatar ?? '').trim();
  if (av.isNotEmpty) {
    if (av.startsWith('http') ||
        (!kIsWeb && (av.startsWith('/') || av.contains(':')))) {
      return AvatarImage(
        source: av,
        isNetwork: av.startsWith('http'),
        size: size,
        fallback: _assistantInitial(cs, a.name, size),
      );
    } else {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: EmojiText(
          (av.isNotEmpty ? av : '🙂'),
          fontSize: size * 0.5,
          optimizeEmojiAlign: true,
        ),
      );
    }
  }
  return _assistantInitial(cs, a.name, size);
}

Widget _assistantInitial(ColorScheme cs, String name, double size) {
  final letter = name.trim().isNotEmpty ? name.trim()[0] : '?';
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: cs.primary.withValues(alpha: 0.15),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: Text(
      letter,
      style: TextStyle(
        color: cs.primary,
        fontSize: size * 0.42,
        fontWeight: AppFontWeights.emphasis,
      ),
    ),
  );
}

Widget _assistantRow(BuildContext context, Assistant a) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: SizedBox(
      height: 48,
      child: IosCardPress(
        borderRadius: BorderRadius.circular(14),
        baseColor: sheetTileColor(context),
        duration: const Duration(milliseconds: 260),
        onTap: () {
          Haptics.light();
          Navigator.of(context).pop(a.id);
        },
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            _assistantAvatar(context, a, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                a.name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: AppFontWeights.medium,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
