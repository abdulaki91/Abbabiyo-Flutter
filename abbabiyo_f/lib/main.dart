import 'app/bootstrap.dart';

/// AbbAbiyo, an AI-powered agricultural assistant for Ethiopian farmers.
///
/// Debug builds talk to the local backend (Backend/, port 6000); release
/// builds to production. Override with:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:6000
void main() => bootstrap();
