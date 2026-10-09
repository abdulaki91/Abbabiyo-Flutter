import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Why something is reported (`reason` sent to `POST /api/reports`).
enum ReportReason { spam, abuse, misinformation, inappropriate, other }

enum ReportTargetType { post, comment, user }

/// What is being reported.
@immutable
final class ReportTarget {
  const ReportTarget.post(this.id) : type = ReportTargetType.post;
  const ReportTarget.comment(this.id) : type = ReportTargetType.comment;
  const ReportTarget.user(this.id) : type = ReportTargetType.user;

  final ReportTargetType type;
  final int id;

  @override
  bool operator ==(Object other) =>
      other is ReportTarget && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

@immutable
final class ReportResult {
  const ReportResult({this.alreadyReported = false, this.hidden = false});

  factory ReportResult.fromJson(JsonMap json) => ReportResult(
    alreadyReported: json.readBool('alreadyReported'),
    hidden: json.readBool('hidden'),
  );

  /// The user had reported this before; it still counts once.
  final bool alreadyReported;

  /// Enough users reported it: it is now hidden until reviewed.
  final bool hidden;
}

/// A user the signed-in user blocked (`GET /api/users/blocked`).
@immutable
final class BlockedUser {
  const BlockedUser({
    required this.id,
    required this.name,
    this.profilePicture = '',
    this.blockedAt,
  });

  factory BlockedUser.fromJson(JsonMap json) => BlockedUser(
    id: json.readInt('id'),
    name: json.readString('name'),
    profilePicture: json.readString('profilePicture'),
    blockedAt: json.readDateTimeOrNull('blockedAt'),
  );

  final int id;
  final String name;
  final String profilePicture;
  final DateTime? blockedAt;
}
