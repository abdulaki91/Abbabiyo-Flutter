import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/mock_delay.dart';
import '../models/diagnosis.dart';
import 'disease_detection_repository.dart';
import 'mock/diagnosis_mock_data.dart';

/// Demo-mode detection: alternates between common rust and a healthy leaf.
final class MockDiseaseDetectionRepository
    implements DiseaseDetectionRepository {
  MockDiseaseDetectionRepository();

  var _calls = 0;

  @override
  Future<DiseasePrediction> classify(
    String imagePath, {
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    for (var step = 1; step <= 4; step++) {
      await MockDelay.short();
      _throwIfCancelled(cancelToken);
      onSendProgress?.call(step, 4);
    }
    await MockDelay.medium();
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
    await MockDelay.long();
    _throwIfCancelled(cancelToken);
    return DiagnosisMockData.prescriptionFor(label, languageCode);
  }

  static void _throwIfCancelled(CancelToken? token) {
    if (token?.isCancelled ?? false) {
      throw const ApiException(ApiErrorCode.cancelled);
    }
  }
}
