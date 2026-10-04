import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/feature_placeholder.dart';

/// PLACEHOLDER: replaced by the treatments feature implementation.
class TreatmentDetailScreen extends StatelessWidget {
  const TreatmentDetailScreen({
    super.key,
    required this.diagnosisId,
    required this.index,
  });

  final String diagnosisId;
  final int index;

  @override
  Widget build(BuildContext context) => const FeaturePlaceholder();
}
