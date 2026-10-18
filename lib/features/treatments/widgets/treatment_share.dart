import '../../../core/l10n/l10n.dart';
import '../../../core/share/share_content.dart';
import '../../diagnosis/models/diagnosis.dart';
import '../../diagnosis/widgets/diagnosis_widgets.dart';
import 'safety_widgets.dart';

/// A recommended medicine as shared to Telegram, WhatsApp or SMS, always with
/// the pesticide-safety warnings.
ShareContent treatmentShareContent(
  Diagnosis diagnosis,
  Treatment treatment,
  AppLocalizations l10n,
) {
  final hasInstructions =
      treatment.instructions != null || treatment.raw != treatment.name;
  return ShareContent(
    kind: l10n.shareKindTreatment,
    title: treatment.name,
    subtitle:
        '${l10n.treatmentsFor(diagnosis.diseaseName(l10n))}'
        ' · ${diagnosis.cropName(l10n)}',
    sections: [
      if (hasInstructions)
        ShareSection.fromMarkdown(
          treatment.instructions ?? treatment.raw,
          heading: l10n.treatmentsHowToUse,
        )
      else
        ShareSection(
          heading: l10n.treatmentsHowToUse,
          lines: [l10n.treatmentsNoInstructions],
        ),
      ShareSection.bullets(l10n.treatmentsWarnings, [
        for (final (_, warning) in safetyWarnings(l10n)) warning,
      ]),
    ],
    disclaimer: l10n.shareAiDisclaimer,
  );
}
