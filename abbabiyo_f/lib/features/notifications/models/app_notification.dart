import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

enum NotificationKind { welcome, weatherAlert, diagnosis, communityActivity }

/// An item in the on-device notifications inbox.
///
/// Stores structured [data] rather than text, so it is rendered in the
/// current app language (see `NotificationContent`).
@immutable
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.isRead = false,
    this.data = const {},
  });

  factory AppNotification.fromJson(JsonMap json) {
    final kindName = json.readString('kind');
    return AppNotification(
      id: json.readString('id'),
      kind: NotificationKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => NotificationKind.welcome,
      ),
      createdAt: json.readDateTimeOrNull('createdAt') ?? DateTime.now(),
      isRead: json.readBool('isRead'),
      data: json.readMapOrNull('data') ?? const {},
    );
  }

  /// Stable id used for de-duplication (e.g. one alert per day and type).
  final String id;
  final NotificationKind kind;
  final DateTime createdAt;
  final bool isRead;
  final JsonMap data;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    kind: kind,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
    data: data,
  );

  JsonMap toJson() => {
    'id': id,
    'kind': kind.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'isRead': isRead,
    'data': data,
  };
}
