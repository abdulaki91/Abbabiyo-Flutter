import 'dart:convert';
import 'dart:io';

import '../../../core/network/json.dart';
import '../../../core/storage/key_value_store.dart';
import '../models/diagnosis.dart';

/// Saved diagnoses. BACKEND GAP: the backend stores no diagnosis history, so
/// it lives on the device (photos are copied into app storage).
abstract interface class DiagnosisHistoryRepository {
  Future<List<Diagnosis>> load(int userId);

  /// Saves [diagnosis], copying its photo into app storage. Returns the
  /// saved diagnosis (with the new photo path).
  Future<Diagnosis> add(int userId, Diagnosis diagnosis);

  Future<void> remove(int userId, String diagnosisId);

  Future<void> clear(int userId);
}

final class LocalDiagnosisHistoryRepository
    implements DiagnosisHistoryRepository {
  LocalDiagnosisHistoryRepository(this._store, this._photosDirectory);

  final KeyValueStore _store;

  /// Directory for saved photos (app documents in the app; a temp dir in
  /// tests).
  final Future<Directory> Function() _photosDirectory;

  static const maxEntries = 100;

  String _key(int userId) =>
      StorageKeys.forUser(StorageKeys.diagnosisHistory, userId);

  @override
  Future<List<Diagnosis>> load(int userId) async {
    final raw = _store.getString(_key(userId));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return [
        for (final item in list)
          if (item is Map) Diagnosis.fromJson(asJsonMap(item)),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on FormatException {
      return [];
    }
  }

  @override
  Future<Diagnosis> add(int userId, Diagnosis diagnosis) async {
    final saved = diagnosis.copyWith(
      imagePath: await _copyPhoto(diagnosis.imagePath, diagnosis.id),
    );
    final all = [saved, ...await load(userId)];
    final kept = all.take(maxEntries).toList();
    for (final dropped in all.skip(maxEntries)) {
      await _deletePhoto(dropped.imagePath);
    }
    await _save(userId, kept);
    return saved;
  }

  @override
  Future<void> remove(int userId, String diagnosisId) async {
    final all = await load(userId);
    for (final item in all.where((d) => d.id == diagnosisId)) {
      await _deletePhoto(item.imagePath);
    }
    await _save(userId, all.where((d) => d.id != diagnosisId).toList());
  }

  @override
  Future<void> clear(int userId) async {
    for (final item in await load(userId)) {
      await _deletePhoto(item.imagePath);
    }
    await _store.remove(_key(userId));
  }

  Future<void> _save(int userId, List<Diagnosis> items) => _store.setString(
    _key(userId),
    jsonEncode([for (final item in items) item.toJson()]),
  );

  Future<String> _copyPhoto(String sourcePath, String id) async {
    try {
      final source = File(sourcePath);
      if (!await source.exists()) return sourcePath;
      final base = await _photosDirectory();
      final dir = Directory('${base.path}${Platform.pathSeparator}diagnoses');
      await dir.create(recursive: true);
      final target = '${dir.path}${Platform.pathSeparator}$id.jpg';
      await source.copy(target);
      return target;
    } on FileSystemException {
      // Keep the original path; the photo may disappear later but the
      // diagnosis text is still useful.
      return sourcePath;
    }
  }

  Future<void> _deletePhoto(String path) async {
    try {
      final file = File(path);
      if (await file.exists() &&
          file.path.contains('${Platform.pathSeparator}diagnoses')) {
        await file.delete();
      }
    } on FileSystemException {
      // Ignore: nothing else to clean up.
    }
  }
}
