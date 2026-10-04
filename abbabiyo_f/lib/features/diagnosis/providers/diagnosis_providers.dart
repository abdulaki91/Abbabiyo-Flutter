import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/storage/key_value_store.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/diagnosis_history_repository.dart';
import '../data/disease_detection_api_repository.dart';
import '../data/disease_detection_mock_repository.dart';
import '../data/disease_detection_repository.dart';
import '../models/diagnosis.dart';

final diseaseDetectionRepositoryProvider = Provider<DiseaseDetectionRepository>(
  (ref) {
    final config = ref.watch(appConfigProvider);
    if (config.useMockData) return MockDiseaseDetectionRepository();
    return ApiDiseaseDetectionRepository(
      client: ref.watch(apiClientProvider),
      dio: ref.watch(externalDioProvider),
      detectorUrl: config.diseaseDetectorUrl,
      aiTimeout: config.aiReceiveTimeout,
    );
  },
);

/// Where diagnosis photos are kept (overridden in tests).
final diagnosisPhotosDirectoryProvider = Provider<Future<Directory> Function()>(
  (ref) => getApplicationDocumentsDirectory,
);

final diagnosisHistoryRepositoryProvider = Provider<DiagnosisHistoryRepository>(
  (ref) {
    return LocalDiagnosisHistoryRepository(
      ref.watch(keyValueStoreProvider),
      ref.watch(diagnosisPhotosDirectoryProvider),
    );
  },
);

/// The signed-in user's saved diagnoses, newest first.
final class DiagnosisHistoryNotifier extends AsyncNotifier<List<Diagnosis>> {
  DiagnosisHistoryRepository get _repository =>
      ref.read(diagnosisHistoryRepositoryProvider);

  @override
  Future<List<Diagnosis>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];
    return ref.watch(diagnosisHistoryRepositoryProvider).load(userId);
  }

  int _userId() {
    final id = ref.read(currentUserIdProvider);
    if (id == null) throw StateError('No signed-in user');
    return id;
  }

  Future<Diagnosis> add(Diagnosis diagnosis) async {
    final saved = await _repository.add(_userId(), diagnosis);
    if (!ref.mounted) return saved;
    final current = state.value ?? const <Diagnosis>[];
    state = AsyncData([saved, ...current.where((d) => d.id != saved.id)]);
    return saved;
  }

  Future<void> remove(String diagnosisId) async {
    await _repository.remove(_userId(), diagnosisId);
    if (!ref.mounted) return;
    final current = state.value ?? const <Diagnosis>[];
    state = AsyncData(current.where((d) => d.id != diagnosisId).toList());
  }

  Future<void> clear() async {
    await _repository.clear(_userId());
    if (ref.mounted) state = const AsyncData([]);
  }
}

final diagnosisHistoryProvider =
    AsyncNotifierProvider<DiagnosisHistoryNotifier, List<Diagnosis>>(
      DiagnosisHistoryNotifier.new,
    );

/// One saved diagnosis (null when it does not exist).
final diagnosisByIdProvider = Provider.family<AsyncValue<Diagnosis?>, String>((
  ref,
  id,
) {
  return ref.watch(diagnosisHistoryProvider).whenData((list) {
    for (final diagnosis in list) {
      if (diagnosis.id == id) return diagnosis;
    }
    return null;
  });
});

enum AnalysisStep { uploading, detecting, preparingAdvice }

/// State of the "take photo → analyze" flow on the Diagnose tab.
sealed class DiagnosisFlowState {
  const DiagnosisFlowState();

  String? get imagePath;
}

final class DiagnosisIdle extends DiagnosisFlowState {
  const DiagnosisIdle();

  @override
  String? get imagePath => null;
}

final class DiagnosisReady extends DiagnosisFlowState {
  const DiagnosisReady(this.imagePath);

  @override
  final String imagePath;
}

final class DiagnosisAnalyzing extends DiagnosisFlowState {
  const DiagnosisAnalyzing(this.imagePath, this.step, {this.uploadProgress});

  @override
  final String imagePath;
  final AnalysisStep step;

  /// 0..1 while uploading, when known.
  final double? uploadProgress;
}

final class DiagnosisFailed extends DiagnosisFlowState {
  const DiagnosisFailed(this.imagePath, this.error, {this.prediction});

  @override
  final String imagePath;
  final Object error;

  /// Set when classification succeeded but the advice failed; a retry then
  /// only re-runs the advice step.
  final DiseasePrediction? prediction;
}

final class DiagnosisCompleted extends DiagnosisFlowState {
  const DiagnosisCompleted(this.imagePath, this.diagnosisId);

  @override
  final String imagePath;
  final String diagnosisId;
}

final class DiagnosisController extends Notifier<DiagnosisFlowState> {
  CancelToken? _cancelToken;

  @override
  DiagnosisFlowState build() {
    ref.onDispose(() => _cancelToken?.cancel());
    return const DiagnosisIdle();
  }

  void selectImage(String path) {
    _cancelToken?.cancel();
    state = DiagnosisReady(path);
  }

  void clearImage() {
    _cancelToken?.cancel();
    state = const DiagnosisIdle();
  }

  /// Cancels a running analysis and keeps the selected photo.
  void cancel() {
    _cancelToken?.cancel();
    final path = state.imagePath;
    state = path == null ? const DiagnosisIdle() : DiagnosisReady(path);
  }

  void reset() {
    _cancelToken?.cancel();
    state = const DiagnosisIdle();
  }

  Future<void> analyze() async {
    final current = state;
    final path = current.imagePath;
    if (path == null || current is DiagnosisAnalyzing) return;

    final token = _cancelToken = CancelToken();
    final repository = ref.read(diseaseDetectionRepositoryProvider);
    final language = ref.read(appLanguageProvider).code;
    var prediction = current is DiagnosisFailed ? current.prediction : null;

    bool active() => ref.mounted && !token.isCancelled;

    try {
      if (prediction == null) {
        state = DiagnosisAnalyzing(path, AnalysisStep.uploading);
        prediction = await repository.classify(
          path,
          cancelToken: token,
          onSendProgress: (sent, total) {
            if (!active() || total <= 0) return;
            final progress = sent / total;
            state = DiagnosisAnalyzing(
              path,
              progress >= 1 ? AnalysisStep.detecting : AnalysisStep.uploading,
              uploadProgress: progress,
            );
          },
        );
      }
      if (!active()) return;
      state = DiagnosisAnalyzing(path, AnalysisStep.preparingAdvice);
      final prescription = await repository.prescribe(
        prediction.label,
        languageCode: language,
        cancelToken: token,
      );
      if (!active()) return;
      final now = DateTime.now();
      final saved = await ref
          .read(diagnosisHistoryProvider.notifier)
          .add(
            Diagnosis(
              id: 'd${now.millisecondsSinceEpoch}',
              createdAt: now,
              imagePath: path,
              prediction: prediction,
              prescription: prescription,
              languageCode: language,
            ),
          );
      if (!ref.mounted) return;
      state = DiagnosisCompleted(path, saved.id);
    } on Object catch (error) {
      if (!ref.mounted) return;
      final cancelled =
          token.isCancelled ||
          (error is ApiException && error.code == ApiErrorCode.cancelled);
      state = cancelled
          ? DiagnosisReady(path)
          : DiagnosisFailed(path, error, prediction: prediction);
    }
  }
}

final diagnosisControllerProvider =
    NotifierProvider<DiagnosisController, DiagnosisFlowState>(
      DiagnosisController.new,
    );
