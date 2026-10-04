/// Tolerant JSON readers. Backend payloads vary between endpoints (numbers
/// as strings, `null` vs `''`, missing keys), so models never cast directly.
typedef JsonMap = Map<String, dynamic>;

extension JsonReader on JsonMap {
  String? readStringOrNull(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is String) return value;
    return value.toString();
  }

  String readString(String key, [String fallback = '']) =>
      readStringOrNull(key) ?? fallback;

  int? readIntOrNull(String key) => parseInt(this[key]);

  int readInt(String key, [int fallback = 0]) => readIntOrNull(key) ?? fallback;

  double? readDoubleOrNull(String key) => parseDouble(this[key]);

  double readDouble(String key, [double fallback = 0]) =>
      readDoubleOrNull(key) ?? fallback;

  bool readBool(String key, [bool fallback = false]) {
    final value = this[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return fallback;
  }

  DateTime? readDateTimeOrNull(String key) {
    final value = this[key];
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value)?.toLocal();
    }
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  JsonMap? readMapOrNull(String key) {
    final value = this[key];
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    return null;
  }

  /// Reads a list of JSON objects and maps each with [parse]; skips entries
  /// that are not objects.
  List<T> readObjectList<T>(String key, T Function(JsonMap json) parse) {
    final value = this[key];
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map) parse(item.cast<String, dynamic>()),
    ];
  }

  /// Reads a list of strings. A single string becomes a one-item list
  /// (AI-generated payloads are not schema-validated).
  List<String> readStringList(String key) {
    final value = this[key];
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? const [] : [trimmed];
    }
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item != null && item.toString().trim().isNotEmpty)
          item.toString().trim(),
    ];
  }

  List<int> readIntList(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return [for (final item in value) ?parseInt(item)];
  }

  /// A list of nullable numbers (Open-Meteo arrays may contain nulls).
  List<double?> readNullableDoubleList(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return [for (final item in value) parseDouble(item)];
  }
}

int? parseInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double? parseDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

/// Casts a decoded JSON value to a map, or returns an empty map.
JsonMap asJsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  return <String, dynamic>{};
}
