import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';
import '../models/diagnosis.dart';
import 'disease_detection_repository.dart';

final class ApiDiseaseDetectionRepository
    implements DiseaseDetectionRepository {
  ApiDiseaseDetectionRepository({
    required this._client,
    required this._dio,
    required this.detectorUrl,
    required this.aiTimeout,
  });

  final ApiClient _client;
  final Dio _dio;
  final String detectorUrl;
  final Duration aiTimeout;

  /// Third-party classifier (the same one the previous app used), called
  /// directly: multipart field `file`.
  @override
  Future<DiseasePrediction> classify(
    String imagePath, {
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    final Response<Object?> response;
    try {
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imagePath,
          filename: 'image.jpg',
          contentType: DioMediaType('image', 'jpeg'),
        ),
      });
      response = await _dio.post<Object?>(
        detectorUrl,
        data: form,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        options: Options(receiveTimeout: aiTimeout),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }

    final status = response.statusCode ?? 0;
    final body = response.data;
    if (status < 200 || status >= 300 || body is! Map) {
      throw ApiException(
        status == 422 ? ApiErrorCode.invalidImage : ApiErrorCode.aiUnavailable,
        statusCode: status,
        message: 'Disease classifier request failed',
      );
    }
    final prediction = DiseasePrediction.fromJson(asJsonMap(body));
    if (prediction.label.isEmpty) {
      throw const ApiException(
        ApiErrorCode.aiFailed,
        message: 'Classifier returned no class',
      );
    }
    return prediction;
  }

  /// `POST /api/gemini/prescribe` (public).
  @override
  Future<Prescription> prescribe(
    String label, {
    required String languageCode,
    CancelToken? cancelToken,
  }) async {
    final data = await _client.post(
      '/gemini/prescribe',
      body: {'detectedDisease': label, 'language': languageCode},
      authenticated: false,
      receiveTimeout: aiTimeout,
      cancelToken: cancelToken,
    );
    return Prescription.fromJson(asJsonMap(data));
  }
}
