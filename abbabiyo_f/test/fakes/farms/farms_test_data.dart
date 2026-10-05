import 'package:abbabiyo_f/features/farms/models/farm_location.dart';

abstract final class FarmsTestData {
  static final farms = [
    FarmLocation(
      id: 2,
      userId: 1,
      name: 'Teff field, Bishoftu',
      lat: 8.7525,
      lon: 38.9786,
      createdAt: DateTime(2026, 6, 14),
      updatedAt: DateTime(2026, 6, 14),
    ),
    FarmLocation(
      id: 1,
      userId: 1,
      name: 'Maize farm, Adama',
      lat: 8.5263,
      lon: 39.2583,
      createdAt: DateTime(2026, 3, 2),
      updatedAt: DateTime(2026, 3, 2),
    ),
  ];

  /// Position returned by the mock location service (Adama).
  static const devicePosition = (lat: 8.5400, lon: 39.2700);
}
