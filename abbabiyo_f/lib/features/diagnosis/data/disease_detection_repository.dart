import 'package:dio/dio.dart';

import '../models/diagnosis.dart';

/// Two-step disease detection (CONTRACT.md §4):
/// 1. [classify] the photo with the maize disease classifier;
/// 2. [prescribe]: the backend's Gemini endpoint explains the disease and
///    suggests treatments in the user's language.
abstract interface class DiseaseDetectionRepository {
  Future<DiseasePrediction> classify(
    String imagePath, {
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  });

  Future<Prescription> prescribe(
    String label, {
    required String languageCode,
    CancelToken? cancelToken,
  });
}
