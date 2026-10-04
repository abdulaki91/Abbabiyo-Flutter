/// Simulated network latency for mock repositories, so loading states are
/// visible in demo mode. Disabled in tests via [MockDelay.enabled].
abstract final class MockDelay {
  static bool enabled = true;

  static Future<void> short() => _wait(350);
  static Future<void> medium() => _wait(700);

  /// AI-like latency.
  static Future<void> long() => _wait(1600);

  static Future<void> _wait(int milliseconds) => enabled
      ? Future<void>.delayed(Duration(milliseconds: milliseconds))
      : Future<void>.value();
}
