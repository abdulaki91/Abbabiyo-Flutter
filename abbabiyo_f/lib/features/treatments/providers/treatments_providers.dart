import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../diagnosis/models/diagnosis.dart';
import '../../diagnosis/providers/diagnosis_providers.dart';

/// Saved diagnoses that come with recommended medicines (newest first).
/// The backend has no medicine catalogue; treatments come from the AI
/// prescription stored with each diagnosis.
final treatmentPlansProvider = Provider<AsyncValue<List<Diagnosis>>>((ref) {
  return ref
      .watch(diagnosisHistoryProvider)
      .whenData(
        (list) => [
          for (final d in list)
            if (d.treatments.isNotEmpty) d,
        ],
      );
});

/// A single treatment with its diagnosis (null when not found).
final treatmentProvider =
    Provider.family<
      AsyncValue<({Diagnosis diagnosis, Treatment treatment})?>,
      (String, int)
    >((ref, key) {
      final (diagnosisId, index) = key;
      return ref.watch(diagnosisByIdProvider(diagnosisId)).whenData((
        diagnosis,
      ) {
        if (diagnosis == null) return null;
        final treatments = diagnosis.treatments;
        if (index < 0 || index >= treatments.length) return null;
        return (diagnosis: diagnosis, treatment: treatments[index]);
      });
    });
