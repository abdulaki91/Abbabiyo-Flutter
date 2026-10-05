import 'package:abbabiyo_f/features/auth/models/user.dart';

/// The account the fake auth repository accepts.
abstract final class AuthTestData {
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
