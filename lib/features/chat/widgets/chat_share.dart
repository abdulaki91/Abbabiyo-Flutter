import '../../../core/l10n/l10n.dart';
import '../../../core/share/share_content.dart';
import '../models/chat_models.dart';

/// An AI answer (with the farmer's question, when known) as shared to
/// Telegram, WhatsApp or SMS.
ShareContent chatAnswerShareContent(
  ChatMessage answer,
  AppLocalizations l10n, {
  String? question,
}) {
  return ShareContent(
    kind: l10n.shareKindAnswer,
    title: question == null
        ? l10n.chatTitle
        : l10n.shareQuestion(question.trim()),
    sections: [ShareSection.fromMarkdown(answer.text)],
    disclaimer: l10n.chatDisclaimer,
  );
}
