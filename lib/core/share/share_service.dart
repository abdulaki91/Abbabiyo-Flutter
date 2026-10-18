import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Apps a farmer can send text to directly.
enum ShareTarget { telegram, whatsApp, sms }

/// Link that opens [target] with [text] ready to send. Text is
/// percent-encoded (`%20`, never `+`, which SMS apps show as is).
Uri shareTargetUri(
  ShareTarget target,
  String text, {
  TargetPlatform? platform,
}) {
  final encoded = Uri.encodeComponent(text);
  return Uri.parse(switch (target) {
    ShareTarget.telegram => 'tg://msg?text=$encoded',
    ShareTarget.whatsApp => 'whatsapp://send?text=$encoded',
    // iOS Messages reads the body after "&", Android after "?".
    ShareTarget.sms =>
      (platform ?? defaultTargetPlatform) == TargetPlatform.iOS
          ? 'sms:&body=$encoded'
          : 'sms:?body=$encoded',
  });
}

/// Sends text and images to other apps.
abstract interface class ShareService {
  /// Opens [target] with [text]. Returns false when the app isn't installed.
  Future<bool> openApp(ShareTarget target, String text);

  /// The system share sheet (it lists Telegram, WhatsApp, SMS…).
  Future<void> shareText(String text, {String? subject, Rect? origin});

  /// The system share sheet with a PNG and an optional caption.
  Future<void> shareImage(
    Uint8List png, {
    required String fileName,
    String? text,
    Rect? origin,
  });
}

final class PlatformShareService implements ShareService {
  const PlatformShareService();

  @override
  Future<bool> openApp(ShareTarget target, String text) async {
    try {
      return await launchUrl(
        shareTargetUri(target, text),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> shareText(String text, {String? subject, Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
    );
  }

  @override
  Future<void> shareImage(
    Uint8List png, {
    required String fileName,
    String? text,
    Rect? origin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png', name: fileName)],
        fileNameOverrides: [fileName],
        text: text,
        sharePositionOrigin: origin,
      ),
    );
  }
}

/// Replaced with a recording fake in tests.
final shareServiceProvider = Provider<ShareService>(
  (ref) => const PlatformShareService(),
);
