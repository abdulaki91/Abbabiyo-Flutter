import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The installed app's version (`pubspec.yaml`: `version: <version>+<build>`).
@immutable
final class AppInfo {
  const AppInfo({required this.version, required this.buildNumber});

  factory AppInfo.fromPackageInfo(PackageInfo info) => AppInfo(
    version: info.version,
    buildNumber: int.tryParse(info.buildNumber) ?? 0,
  );

  /// Before [bootstrap] reads the real values, and in tests.
  static const unknown = AppInfo(version: '', buildNumber: 0);

  final String version;

  /// Android versionCode / iOS build number. 0 when unknown.
  final int buildNumber;

  bool get isKnown => buildNumber > 0;
}

/// Overridden in `bootstrap()` with the installed app's values.
final appInfoProvider = Provider<AppInfo>((ref) => AppInfo.unknown);
