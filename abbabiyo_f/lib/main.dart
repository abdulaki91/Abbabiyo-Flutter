import 'app/bootstrap.dart';

/// AbbAbiyo, an AI-powered agricultural assistant for Ethiopian farmers.
///
/// Run against a local backend:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
/// Run with mock data (no backend needed):
///   flutter run --dart-define=USE_MOCK_DATA=true
void main() => bootstrap();
