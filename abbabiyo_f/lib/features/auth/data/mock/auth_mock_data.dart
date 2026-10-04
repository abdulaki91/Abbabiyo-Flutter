import '../../models/user.dart';

/// Demo account used in mock mode (`--dart-define=USE_MOCK_DATA=true`).
abstract final class AuthMockData {
  static const demoPhone = '0911223344';
  static const demoPassword = 'abbabiyo';
  static const token = 'mock-jwt-token';

  static final demoUser = User(
    id: 1,
    name: 'Chaltu Gemechu',
    phoneNumber: demoPhone,
    region: 'Oromia',
    zone: 'East Shewa',
    woreda: 'Adama',
    createdAt: DateTime(2025, 3, 1),
    updatedAt: DateTime(2026, 9, 20),
  );
}
