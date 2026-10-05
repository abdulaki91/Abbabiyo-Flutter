import 'package:dio/dio.dart';

import 'package:abbabiyo_f/core/network/api_exception.dart';

import 'package:abbabiyo_f/features/diagnosis/models/diagnosis.dart';
import 'package:abbabiyo_f/features/diagnosis/data/disease_detection_repository.dart';

import 'diagnosis_test_data.dart';

/// Fake detection: alternates between common rust and a healthy leaf.
final class FakeDiseaseDetectionRepository
    implements DiseaseDetectionRepository {
  FakeDiseaseDetectionRepository();

  var _calls = 0;

  @override
  Future<DiseasePrediction> classify(
    String imagePath, {
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    for (var step = 1; step <= 4; step++) {
      _throwIfCancelled(cancelToken);
      onSendProgress?.call(step, 4);
    }
    _throwIfCancelled(cancelToken);
    final healthy = _calls++ % 3 == 2;
    return healthy
        ? const DiseasePrediction(label: 'Corn___Healthy', confidence: 97.2)
        : const DiseasePrediction(
            label: 'Corn___Common_Rust',
            confidence: 94.6,
          );
  }

  @override
  Future<Prescription> prescribe(
    String label, {
    required String languageCode,
    CancelToken? cancelToken,
  }) async {
    _throwIfCancelled(cancelToken);
    return DiagnosisTestData.prescriptionFor(label, languageCode);
  }

  static void _throwIfCancelled(CancelToken? token) {
    if (token?.isCancelled ?? false) {
      throw const ApiException(ApiErrorCode.cancelled);
    }
  }
}
