import 'package:flutter/foundation.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/json.dart';
import '../../../core/widgets/simple_markdown.dart';

/// Output of the image classifier.
@immutable
final class DiseasePrediction {
  const DiseasePrediction({required this.label, required this.confidence});

  /// `{"predicted_class": "Corn___Common_Rust", "confidence": 94.6}`.
  /// Confidence is a percentage; values in 0..1 are scaled for safety.
  factory DiseasePrediction.fromJson(JsonMap json) {
    final raw = json.readDouble('confidence');
    return DiseasePrediction(
      label: json.readString('predicted_class'),
      confidence: (raw <= 1 ? raw * 100 : raw).clamp(0, 100).toDouble(),
    );
  }

  /// PlantVillage-style label, e.g. `Corn___Common_Rust`.
  final String label;

  /// 0–100.
  final double confidence;

  CropDiseaseLabel get parsed => CropDiseaseLabel.parse(label);

  JsonMap toJson() => {'predicted_class': label, 'confidence': confidence};
}

/// AI disease information and treatment (`POST /api/gemini/prescribe`).
/// The backend does not validate Gemini's JSON, so every field is optional.
@immutable
final class Prescription {
  const Prescription({
    this.disease = '',
    this.description = '',
    this.medications = const [],
    this.farmerRecommendations = const [],
  });

  factory Prescription.fromJson(JsonMap json) => Prescription(
    disease: json.readString('disease'),
    description: json.readString('description'),
    medications: json.readStringList('recommendedMedications'),
    farmerRecommendations: json.readStringList('farmerRecommendations'),
  );

  final String disease;
  final String description;
  final List<String> medications;
  final List<String> farmerRecommendations;

  List<Treatment> get treatments => [
    for (final medication in medications) Treatment.parse(medication),
  ];

  JsonMap toJson() => {
    'disease': disease,
    'description': description,
    'recommendedMedications': medications,
    'farmerRecommendations': farmerRecommendations,
  };
}

/// Known maize conditions of the classifier, for localized names.
enum KnownCropCondition {
  healthy,
  commonRust,
  grayLeafSpot,
  northernLeafBlight,
}

/// Parses classifier labels such as `Corn___Common_Rust` or
/// `Corn___Cercospora_leaf_spot Gray_leaf_spot`.
@immutable
final class CropDiseaseLabel {
  const CropDiseaseLabel({
    required this.crop,
    required this.condition,
    this.known,
  });

  factory CropDiseaseLabel.parse(String label) {
    final parts = label.split('___');
    final crop = parts.length > 1 ? parts.first : '';
    final condition = parts.length > 1 ? parts.sublist(1).join(' ') : label;
    final key = condition.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    final known = switch (key) {
      'healthy' => KnownCropCondition.healthy,
      'commonrust' => KnownCropCondition.commonRust,
      'northernleafblight' => KnownCropCondition.northernLeafBlight,
      _ when key.contains('grayleafspot') || key.contains('cercospora') =>
        KnownCropCondition.grayLeafSpot,
      _ => null,
    };
    return CropDiseaseLabel(
      crop: _prettify(crop),
      condition: _prettify(condition),
      known: known,
    );
  }

  /// e.g. "Corn" ("" when the label has no crop part).
  final String crop;

  /// Prettified condition, e.g. "Common rust".
  final String condition;
  final KnownCropCondition? known;

  bool get isHealthy =>
      known == KnownCropCondition.healthy ||
      condition.toLowerCase() == 'healthy';

  bool get isMaize {
    final value = crop.toLowerCase();
    return value == 'corn' || value == 'maize' || value.isEmpty;
  }

  String conditionName(AppLocalizations l10n) => switch (known) {
    KnownCropCondition.healthy => l10n.diagnosisHealthy,
    KnownCropCondition.commonRust => l10n.diagnosisCommonRust,
    KnownCropCondition.grayLeafSpot => l10n.diagnosisGrayLeafSpot,
    KnownCropCondition.northernLeafBlight => l10n.diagnosisNorthernLeafBlight,
    null => condition,
  };

  String cropName(AppLocalizations l10n) =>
      isMaize ? l10n.diagnosisCropMaize : crop;

  static String _prettify(String value) {
    final words = value
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (words.isEmpty) return words;
    return words[0].toUpperCase() + words.substring(1).toLowerCase();
  }
}

/// A recommended medicine, parsed from a free-text AI string such as
/// "Mancozeb 80% WP: 2.5 kg/ha every 7–10 days".
@immutable
final class Treatment {
  const Treatment({required this.name, this.instructions, required this.raw});

  factory Treatment.parse(String text) {
    final clean = stripMarkdown(text);
    final separators = [': ', ' - ', ' – ', ' — '];
    for (final separator in separators) {
      final index = clean.indexOf(separator);
      if (index > 1 && index <= 60) {
        final name = clean.substring(0, index).trim();
        final instructions = clean.substring(index + separator.length).trim();
        if (instructions.isNotEmpty) {
          return Treatment(name: name, instructions: instructions, raw: clean);
        }
      }
    }
    final parenthesis = RegExp(r'^(.{2,60}?)\s*\((.+)\)\s*$').firstMatch(clean);
    if (parenthesis != null) {
      return Treatment(
        name: parenthesis.group(1)!.trim(),
        instructions: parenthesis.group(2)!.trim(),
        raw: clean,
      );
    }
    return Treatment(name: clean, raw: clean);
  }

  final String name;
  final String? instructions;
  final String raw;
}

/// A completed analysis, saved on the device.
@immutable
final class Diagnosis {
  const Diagnosis({
    required this.id,
    required this.createdAt,
    required this.imagePath,
    required this.prediction,
    required this.prescription,
    required this.languageCode,
  });

  factory Diagnosis.fromJson(JsonMap json) => Diagnosis(
    id: json.readString('id'),
    createdAt: json.readDateTimeOrNull('createdAt') ?? DateTime.now(),
    imagePath: json.readString('imagePath'),
    prediction: DiseasePrediction.fromJson(
      json.readMapOrNull('prediction') ?? const {},
    ),
    prescription: Prescription.fromJson(
      json.readMapOrNull('prescription') ?? const {},
    ),
    languageCode: json.readString('languageCode', 'en'),
  );

  final String id;
  final DateTime createdAt;

  /// Local file path of the photo (copied into app storage).
  final String imagePath;
  final DiseasePrediction prediction;
  final Prescription prescription;

  /// Language the advice was generated in.
  final String languageCode;

  CropDiseaseLabel get label => prediction.parsed;
  bool get isHealthy => label.isHealthy;
  List<Treatment> get treatments => prescription.treatments;

  Diagnosis copyWith({String? imagePath}) => Diagnosis(
    id: id,
    createdAt: createdAt,
    imagePath: imagePath ?? this.imagePath,
    prediction: prediction,
    prescription: prescription,
    languageCode: languageCode,
  );

  JsonMap toJson() => {
    'id': id,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'imagePath': imagePath,
    'prediction': prediction.toJson(),
    'prescription': prescription.toJson(),
    'languageCode': languageCode,
  };
}
