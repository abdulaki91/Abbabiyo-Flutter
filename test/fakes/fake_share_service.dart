import 'dart:typed_data';
import 'dart:ui';

import 'package:abbabiyo/core/share/share_service.dart';

/// Records what would be shared. Apps in [installed] open; others fall back
/// to the system share sheet, which throws [failure] when set.
final class FakeShareService implements ShareService {
  FakeShareService({this.installed = const {ShareTarget.sms}, this.failure});

  final Set<ShareTarget> installed;
  final Exception? failure;
  final List<(ShareTarget, String)> opened = [];
  final List<String> sharedTexts = [];
  final List<Uint8List> sharedImages = [];

  @override
  Future<bool> openApp(ShareTarget target, String text) async {
    if (!installed.contains(target)) return false;
    opened.add((target, text));
    return true;
  }

  @override
  Future<void> shareText(String text, {String? subject, Rect? origin}) async {
    if (failure case final failure?) throw failure;
    sharedTexts.add(text);
  }

  @override
  Future<void> shareImage(
    Uint8List png, {
    required String fileName,
    String? text,
    Rect? origin,
  }) async {
    sharedImages.add(png);
  }
}
