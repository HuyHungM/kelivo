import '../../../core/models/usage_event.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/models/chat_message.dart';
import '../../../core/models/translation_language.dart';
import '../../../core/providers/assistant_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/api/chat_api_service.dart';
import '../../../core/services/api/stream/stream_chunk.dart';
import '../../../core/services/chat/chat_service.dart';
import '../../../core/services/haptics.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/ios_tactile.dart';
import '../../../shared/widgets/ios_text_button.dart';
import '../../../shared/widgets/option_sheet.dart';
import 'selection_panel.dart';
import '../../home/utils/model_display_helper.dart';
import '../../settings/widgets/language_select_sheet.dart';
import '../controllers/selection_translation_controller.dart';

Future<void> showSelectionTranslationPanel(
  BuildContext context, {
  required ChatMessage message,
  required String text,
}) async {
  final settings = context.read<SettingsProvider>();
  final chat = context.read<ChatService>();
  final conversation = chat.getConversation(message.conversationId);
  final assistant = context
      .read<AssistantProvider>()
      .resolveConversationAssistant(conversation?.assistantId);
  final current = resolveChatModel(
    settings,
    conversation: conversation,
    assistant: assistant,
  );
  final providerKey = settings.translateModelProvider ?? current.providerKey;
  final model = settings.translateModelId ?? current.modelId;
  final prompt = settings.translatePrompt;
  final reasoning = settings.translateGenerationReasoningFor(assistant);
  final labels = AppLocalizations.of(context)!;
  final controller = SelectionTranslationController(
    text: text,
    cancel: ChatApiService.cancelRequest,
    request: (text, language, requestId) async* {
      if (providerKey == null || model == null) {
        throw StateError(labels.homePagePleaseSetupTranslateModel);
      }
      final stream = ChatApiService.sendMessageStream(
        attribution: UsageAttribution(
          UsagePurpose.translate,
          conversationId: message.conversationId,
          messageId: message.id,
        ),
        conversationId: message.conversationId,
        config: settings.getProviderConfig(providerKey),
        modelId: model,
        messages: [
          {
            'role': 'user',
            'content': formatTranslationPrompt(
              prompt,
              sourceText: text,
              targetLanguage: language,
            ),
          },
        ],
        reasoning: reasoning,
        requestId: requestId,
        parseMarkdownImageLinks: false,
      );
      await for (final chunk in stream) {
        if (chunk is TextDelta) yield chunk.text;
      }
    },
  );
  final locale = Localizations.localeOf(context);
  final preferred =
      settings.translateTargetLang ??
      (locale.languageCode == 'zh'
          ? (locale.scriptCode == 'Hant' ? 'zh-TW' : 'zh-CN')
          : locale.languageCode);
  final initial = selectionTranslationLanguage(
    settings.visibleTranslationLanguages,
    preferred,
  );
  Widget panel(BuildContext context) => SelectionResultPanel(
    controller: controller,
    initialLanguage: initial,
    onLanguageChanged: (language) =>
        settings.setTranslateTargetLang(language.code),
  );
  try {
    await showSelectionSheet(context, builder: panel);
  } finally {
    controller.dispose();
  }
}

class SelectionResultPanel extends StatefulWidget {
  const SelectionResultPanel({
    super.key,
    required this.controller,
    required this.initialLanguage,
    this.onLanguageChanged,
  });
  final SelectionTranslationController controller;
  final LanguageOption initialLanguage;
  final ValueChanged<LanguageOption>? onLanguageChanged;
  @override
  State<SelectionResultPanel> createState() => _SelectionResultPanelState();
}

class _SelectionResultPanelState extends State<SelectionResultPanel> {
  late LanguageOption _language;

  @override
  void initState() {
    super.initState();
    _language = widget.initialLanguage;
    unawaited(widget.controller.translate(_language.displayName));
  }

  Future<void> _selectLanguage() async {
    final l10n = AppLocalizations.of(context)!;
    final languages = context
        .read<SettingsProvider>()
        .visibleTranslationLanguages;
    final selected = await showOptionSheet<LanguageOption>(
      context,
      title: l10n.languageSelectSheetTitle,
      selected: _language,
      items: [
        for (final language in languages)
          OptionSheetItem(
            value: language,
            label: languageDisplayName(l10n, language),
          ),
      ],
    );
    final language = selected;
    if (!mounted || language == null || language.code == _language.code) return;
    setState(() => _language = language);
    widget.onLanguageChanged?.call(_language);
    unawaited(widget.controller.translate(_language.displayName));
  }

  Widget _languageButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: l10n.languageSelectSheetTitle,
      child: IosCardPress(
        focusable: true,
        baseColor: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        onTap: _selectLanguage,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                languageDisplayName(l10n, _language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 6),
            Icon(LucideIcons.chevronDown, size: 12, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      final cs = Theme.of(context).colorScheme;
      final state = widget.controller;
      final busy =
          state.status == SelectionTranslationStatus.loading ||
          state.status == SelectionTranslationStatus.streaming;
      final VoidCallback? copy = busy || state.result.isEmpty
          ? null
          : () async {
              await Clipboard.setData(ClipboardData(text: state.result));
              Haptics.light();
            };
      final VoidCallback? regenerate = busy
          ? null
          : () => state.translate(_language.displayName);
      final content = [
        Text(
          state.text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (state.status == SelectionTranslationStatus.loading)
          Row(
            children: [
              SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.translating,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        if (state.result.isNotEmpty)
          SelectableText(
            state.result,
            style: TextStyle(fontSize: 15, height: 1.6, color: cs.onSurface),
          ),
        if (state.status == SelectionTranslationStatus.failed) ...[
          Text(
            state.error ?? '',
            style: TextStyle(fontSize: 13, color: cs.error),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IosTextButton(
              label: l10n.retry,
              icon: LucideIcons.rotateCw,
              padding: EdgeInsets.zero,
              onPressed: () => state.translate(_language.displayName),
            ),
          ),
        ],
      ];
      return SelectionPanel(
        title: l10n.selectionTranslate,
        onClose: () => Navigator.of(context).pop(),
        headerAction: _languageButton(context),
        actions: Row(
          children: [
            Expanded(
              child: IosTextButton(
                label: MaterialLocalizations.of(context).copyButtonLabel,
                color: cs.onSurfaceVariant,
                icon: LucideIcons.copy,
                onPressed: copy,
              ),
            ),
            Expanded(
              child: IosTextButton(
                label: l10n.selectionRegenerate,
                color: cs.onSurfaceVariant,
                icon: LucideIcons.refreshCw,
                onPressed: regenerate,
              ),
            ),
          ],
        ),
        children: content,
      );
    },
  );
}
