import '../../../core/l10n/l10n.dart';
import '../../../core/share/share_content.dart';
import '../../../core/utils/formatters.dart';
import '../models/diagnosis.dart';
import 'diagnosis_widgets.dart';

/// A diagnosis as shared to Telegram, WhatsApp or SMS.
ShareContent diagnosisShareContent(
  Diagnosis diagnosis,
  AppLocalizations l10n,
  AppFormatters formatters,
) {
  final prescription = diagnosis.prescription;
  final healthy = diagnosis.isHealthy;
  return ShareContent(
    kind: l10n.shareKindDiagnosis,
    title: '${diagnosis.diseaseName(l10n)} · ${diagnosis.cropName(l10n)}',
    subtitle:
        '${l10n.shareConfidence(formatters.percent(diagnosis.prediction.confidence))}'
        ' · ${formatters.date(diagnosis.createdAt)}',
    sections: [
      if (prescription.description.isNotEmpty)
        ShareSection.fromMarkdown(
          prescription.description,
          heading: healthy ? l10n.diagnosisAboutHealthy : l10n.diagnosisAbout,
        ),
      if (diagnosis.treatments.isNotEmpty)
        ShareSection.bullets(l10n.diagnosisTreatments, [
          for (final treatment in diagnosis.treatments) treatment.raw,
        ]),
      if (prescription.farmerRecommendations.isNotEmpty)
        ShareSection.bullets(
          l10n.diagnosisAdvice,
          prescription.farmerRecommendations,
        ),
    ],
    disclaimer: healthy ? null : l10n.shareAiDisclaimer,
  );
}
