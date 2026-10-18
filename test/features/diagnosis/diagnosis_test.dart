import 'dart:io';

import 'package:abbabiyo/core/config/app_config.dart';
import 'package:abbabiyo/core/network/api_client.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/share/share_service.dart';
import 'package:abbabiyo/core/storage/key_value_store.dart';
import 'package:abbabiyo/core/storage/session_store.dart';
import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo/features/diagnosis/data/diagnosis_history_repository.dart';
import 'package:abbabiyo/features/diagnosis/data/disease_detection_api_repository.dart';
import 'package:abbabiyo/features/diagnosis/data/disease_detection_repository.dart';
import 'package:abbabiyo/features/diagnosis/models/diagnosis.dart';
import 'package:abbabiyo/features/diagnosis/providers/diagnosis_providers.dart';
import 'package:abbabiyo/features/diagnosis/screens/diagnosis_result_screen.dart';
import 'package:abbabiyo/features/treatments/screens/treatment_detail_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_share_service.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

/// Classifier that succeeds; prescribe fails the first [failPrescribe] times.
final class _FakeDetection implements DiseaseDetectionRepository {
  _FakeDetection({this.failPrescribe = 0});

  int failPrescribe;
  int classifyCalls = 0;

  @override
  Future<DiseasePrediction> classify(
    String imagePath, {
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    classifyCalls++;
    onSendProgress?.call(1, 1);
    return const DiseasePrediction(label: 'Corn___Common_Rust', confidence: 91);
  }

  @override
  Future<Prescription> prescribe(
    String label, {
    required String languageCode,
    CancelToken? cancelToken,
  }) async {
    if (failPrescribe > 0) {
      failPrescribe--;
      throw const ApiException(ApiErrorCode.aiUnavailable);
    }
    return const Prescription(
      description: 'Rust',
      medications: ['Mancozeb: 2.5 kg/ha'],
      farmerRecommendations: ['Rotate crops'],
    );
  }
}

void main() {
  late Directory tempDir;
  late File photo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('abbabiyo_test');
    photo = File('${tempDir.path}${Platform.pathSeparator}leaf.jpg')
      ..writeAsBytesSync(List.filled(16, 1));
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  group('models', () {
    test('prediction confidence is a percentage', () {
      expect(
        DiseasePrediction.fromJson({
          'predicted_class': 'Corn___Healthy',
          'confidence': 99.64,
        }).confidence,
        99.64,
      );
      expect(
        DiseasePrediction.fromJson({'predicted_class': 'x', 'confidence': 0.8})
            .confidence,
        80,
      );
    });

    test('prescription tolerates strings instead of lists', () {
      final p = Prescription.fromJson({
        'description': 'About',
        'recommendedMedications': 'Mancozeb 2.5 kg/ha',
      });
      expect(p.medications, ['Mancozeb 2.5 kg/ha']);
      expect(p.farmerRecommendations, isEmpty);
    });

    test('parses classifier labels', () {
      final rust = CropDiseaseLabel.parse('Corn___Common_Rust');
      expect(rust.known, KnownCropCondition.commonRust);
      expect(rust.isMaize, isTrue);
      expect(rust.isHealthy, isFalse);
      expect(
        CropDiseaseLabel.parse('Corn___Cercospora_leaf_spot Gray_leaf_spot')
            .known,
        KnownCropCondition.grayLeafSpot,
      );
      final unknown = CropDiseaseLabel.parse('Tomato___Late_blight');
      expect(unknown.known, isNull);
      expect(unknown.condition, 'Late blight');
      expect(CropDiseaseLabel.parse('Corn___Healthy').isHealthy, isTrue);
    });

    test('splits medication strings into name and instructions', () {
      final t = Treatment.parse('**Mancozeb 80% WP**: 2.5 kg/ha every 7 days');
      expect(t.name, 'Mancozeb 80% WP');
      expect(t.instructions, '2.5 kg/ha every 7 days');
      expect(
        Treatment.parse('Propiconazole (0.5 L/ha)').instructions,
        '0.5 L/ha',
      );
      expect(Treatment.parse('Neem extract').instructions, isNull);
    });
  });

  test('API repository calls the classifier and the backend', () async {
    final classifier = FakeHttpAdapter({
      'POST /predict': const FakeResponse(200, {
        'predicted_class': 'Corn___Common_Rust',
        'confidence': 94.6,
      }),
    });
    final backend = FakeHttpAdapter({
      'POST /gemini/prescribe': FakeResponse.ok({
        'disease': 'Common rust',
        'description': 'Fungal',
        'recommendedMedications': ['Mancozeb'],
        'farmerRecommendations': ['Rotate'],
      }),
    });
    final repository = ApiDiseaseDetectionRepository(
      client: ApiClient(
        dio: fakeDio(backend),
        tokens: TokenHolder()..token = 'secret',
      ),
      dio: fakeDio(classifier, baseUrl: ''),
      detectorUrl: 'https://detector.test/predict',
      // Generous: a busy test machine must not trip the receive timeout.
      aiTimeout: const Duration(seconds: 30),
    );

    final prediction = await repository.classify(photo.path);
    expect(prediction.label, 'Corn___Common_Rust');
    expect(classifier.requests.single.data, isA<FormData>());
    final file = (classifier.requests.single.data as FormData).files.single;
    expect(file.key, 'file');
    expect(file.value.contentType.toString(), 'image/jpeg');

    final prescription = await repository.prescribe(
      'Corn___Common_Rust',
      languageCode: 'om',
    );
    expect(prescription.medications, ['Mancozeb']);
    expect(backend.requests.single.data, {
      'detectedDisease': 'Corn___Common_Rust',
      'language': 'om',
    });
    expect(backend.requests.single.headers['Authorization'], 'Bearer secret');
    // The classifier is a third party: it never gets the session token.
    expect(classifier.requests.single.headers['Authorization'], isNull);
  });

  test('history repository copies photos and cleans up', () async {
    final store = InMemoryKeyValueStore();
    final repository = LocalDiagnosisHistoryRepository(
      store,
      () async => tempDir,
    );
    final saved = await repository.add(
      7,
      Diagnosis(
        id: 'd1',
        createdAt: DateTime(2026, 10, 4),
        imagePath: photo.path,
        prediction: const DiseasePrediction(
          label: 'Corn___Healthy',
          confidence: 97,
        ),
        prescription: const Prescription(),
        languageCode: 'en',
      ),
    );
    expect(saved.imagePath, contains('diagnoses'));
    expect(File(saved.imagePath).existsSync(), isTrue);
    expect((await repository.load(7)).single.id, 'd1');
    expect(await repository.load(8), isEmpty, reason: 'scoped per user');

    await repository.remove(7, 'd1');
    expect(File(saved.imagePath).existsSync(), isFalse);
    expect(await repository.load(7), isEmpty);
  });

  group('DiagnosisController', () {
    ProviderContainer container(_FakeDetection detection) {
      final c = ProviderContainer(
        overrides: [
          ...baseOverrides(
            repositories: fakeRepositoryOverrides(detection: detection),
          ),
          currentUserIdProvider.overrideWithValue(1),
          diagnosisPhotosDirectoryProvider.overrideWithValue(
            () async => tempDir,
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('a successful analysis is saved to history', () async {
      final c = container(_FakeDetection());
      final controller = c.read(diagnosisControllerProvider.notifier);
      controller.selectImage(photo.path);
      await controller.analyze();

      final state = c.read(diagnosisControllerProvider);
      expect(state, isA<DiagnosisCompleted>());
      final history = await c.read(diagnosisHistoryProvider.future);
      expect(history.single.prescription.medications, ['Mancozeb: 2.5 kg/ha']);
    });

    test('retry after an advice failure does not re-classify', () async {
      final detection = _FakeDetection(failPrescribe: 1);
      final c = container(detection);
      final controller = c.read(diagnosisControllerProvider.notifier);
      controller.selectImage(photo.path);

      await controller.analyze();
      final failed = c.read(diagnosisControllerProvider);
      expect(failed, isA<DiagnosisFailed>());
      expect((failed as DiagnosisFailed).prediction, isNotNull);

      await controller.analyze();
      expect(c.read(diagnosisControllerProvider), isA<DiagnosisCompleted>());
      expect(detection.classifyCalls, 1);
    });
  });

  group('screens', () {
    final diagnosis = Diagnosis(
      id: 'd42',
      createdAt: DateTime(2026, 10, 4),
      imagePath: 'missing.jpg',
      prediction: const DiseasePrediction(
        label: 'Corn___Common_Rust',
        confidence: 55,
      ),
      prescription: const Prescription(
        description: 'A fungal disease.',
        medications: ['Mancozeb 80% WP: 2.5 kg/ha'],
        farmerRecommendations: ['Rotate with legumes.'],
      ),
      languageCode: 'en',
    );

    Future<void> pumpWithHistory(
      WidgetTester tester,
      Widget screen, {
      ShareService? share,
    }) async {
      final store = InMemoryKeyValueStore();
      // Real file I/O must run outside the widget test's fake async zone.
      await tester.runAsync(
        () => LocalDiagnosisHistoryRepository(
          store,
          () async => tempDir,
        ).add(1, diagnosis),
      );
      await pumpApp(
        tester,
        screen,
        repositories: fakeRepositoryOverrides(share: share),
        overrides: [
          currentUserIdProvider.overrideWithValue(1),
          diagnosisHistoryRepositoryProvider.overrideWithValue(
            LocalDiagnosisHistoryRepository(store, () async => tempDir),
          ),
        ],
      );
      await tester.pumpAndSettle();
    }

    testWidgets('result screen shows disease, low confidence and treatment', (
      tester,
    ) async {
      await pumpWithHistory(
        tester,
        const DiagnosisResultScreen(diagnosisId: 'd42'),
      );
      expect(find.text(enL10n.diagnosisCommonRust), findsOneWidget);
      expect(find.text(enL10n.diagnosisDiseaseDetected), findsOneWidget);
      expect(find.text(enL10n.diagnosisLowConfidence), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Mancozeb 80% WP'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mancozeb 80% WP'), findsOneWidget);
    });

    testWidgets('unknown diagnosis shows not found', (tester) async {
      await pumpWithHistory(
        tester,
        const DiagnosisResultScreen(diagnosisId: 'nope'),
      );
      expect(find.text(enL10n.diagnosisNotFound), findsOneWidget);
    });

    testWidgets('treatment detail shows instructions and warnings', (
      tester,
    ) async {
      await pumpWithHistory(
        tester,
        const TreatmentDetailScreen(diagnosisId: 'd42', index: 0),
      );
      expect(find.text('Mancozeb 80% WP'), findsOneWidget);
      expect(find.text('2.5 kg/ha', findRichText: true), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(enL10n.treatmentsWarningPpe),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(enL10n.treatmentsWarningPpe), findsOneWidget);
    });

    testWidgets('shares a diagnosis to Telegram with the store link', (
      tester,
    ) async {
      final share = FakeShareService(installed: {ShareTarget.telegram});
      await pumpWithHistory(
        tester,
        const DiagnosisResultScreen(diagnosisId: 'd42'),
        share: share,
      );
      await tester.tap(find.byTooltip(enL10n.shareAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(enL10n.shareTelegram));
      await tester.pumpAndSettle();

      final (target, text) = share.opened.single;
      expect(target, ShareTarget.telegram);
      expect(
        text,
        startsWith(
          [
            enL10n.shareKindDiagnosis,
            '${enL10n.diagnosisCommonRust} · ${enL10n.diagnosisCropMaize}',
            enL10n.shareConfidence('55%'),
          ].join('\n'),
        ),
      );
      expect(text, contains('• Mancozeb 80% WP: 2.5 kg/ha'));
      expect(text, contains('• Rotate with legumes.'));
      expect(text, contains(enL10n.shareAiDisclaimer));
      expect(text, endsWith(enL10n.shareFooter(AppConfig.playStoreUrl)));
      // The sheet closes once the app opened.
      expect(find.text(enL10n.shareSheetTitle), findsNothing);
    });

    testWidgets('shares a treatment with the safety warnings', (tester) async {
      final share = FakeShareService(installed: const {});
      await pumpWithHistory(
        tester,
        const TreatmentDetailScreen(diagnosisId: 'd42', index: 0),
        share: share,
      );
      await tester.tap(find.byTooltip(enL10n.shareAction));
      await tester.pumpAndSettle();
      // WhatsApp isn't installed: the system share sheet opens instead.
      await tester.tap(find.text(enL10n.shareWhatsApp));
      await tester.pumpAndSettle();

      final text = share.sharedTexts.single;
      expect(text, contains('Mancozeb 80% WP'));
      expect(text, contains(enL10n.treatmentsFor(enL10n.diagnosisCommonRust)));
      expect(text, contains('2.5 kg/ha'));
      expect(text, contains('• ${enL10n.treatmentsWarningPpe}'));
    });
  });
}
