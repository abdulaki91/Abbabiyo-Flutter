import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// A farm the user saved with GPS coordinates. Weather and AI
/// recommendations are computed for the active farm.
@immutable
final class FarmLocation {
  const FarmLocation({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  /// `lat`/`lon` arrive as numbers from `/api/farm-locations` but as
  /// DECIMAL strings inside `/api/users/profile`; both are accepted.
  factory FarmLocation.fromJson(JsonMap json) => FarmLocation(
    id: json.readInt('id'),
    userId: json.readIntOrNull('userId'),
    name: json.readString('name'),
    lat: json.readDouble('lat'),
    lon: json.readDouble('lon'),
    createdAt: json.readDateTimeOrNull('createdAt'),
    updatedAt: json.readDateTimeOrNull('updatedAt'),
  );

  final int id;
  final int? userId;
  final String name;
  final double lat;
  final double lon;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get coordinatesLabel =>
      '${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)}';

  @override
  bool operator ==(Object other) =>
      other is FarmLocation &&
      other.id == id &&
      other.name == name &&
      other.lat == lat &&
      other.lon == lon;

  @override
  int get hashCode => Object.hash(id, name, lat, lon);
}

/// Geographic coordinates.
typedef GeoPoint = ({double lat, double lon});
