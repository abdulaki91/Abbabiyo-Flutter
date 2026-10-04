import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// The AbbAbiyo user as returned by login, signup and `/api/users/profile`.
@immutable
final class User {
  const User({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.profilePicture = '',
    this.region = '',
    this.zone = '',
    this.woreda = '',
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(JsonMap json) {
    return User(
      id: json.readInt('id'),
      name: json.readString('name'),
      phoneNumber: json.readString('phoneNumber'),
      profilePicture: json.readString('profilePicture'),
      region: json.readString('region'),
      zone: json.readString('zone'),
      woreda: json.readString('woreda'),
      createdAt: json.readDateTimeOrNull('createdAt'),
      updatedAt: json.readDateTimeOrNull('updatedAt'),
    );
  }

  final int id;
  final String name;
  final String phoneNumber;

  /// Absolute URL, or `''` when the user has no avatar.
  final String profilePicture;
  final String region;
  final String zone;
  final String woreda;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasProfilePicture => profilePicture.isNotEmpty;

  /// "Woreda, Zone, Region" (skipping empty parts).
  String get locationLabel =>
      [woreda, zone, region].where((p) => p.trim().isNotEmpty).join(', ');

  JsonMap toJson() => {
    'id': id,
    'name': name,
    'phoneNumber': phoneNumber,
    'profilePicture': profilePicture,
    'region': region,
    'zone': zone,
    'woreda': woreda,
    'createdAt': createdAt?.toUtc().toIso8601String(),
    'updatedAt': updatedAt?.toUtc().toIso8601String(),
  };

  User copyWith({
    String? name,
    String? profilePicture,
    String? region,
    String? zone,
    String? woreda,
    DateTime? updatedAt,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      phoneNumber: phoneNumber,
      profilePicture: profilePicture ?? this.profilePicture,
      region: region ?? this.region,
      zone: zone ?? this.zone,
      woreda: woreda ?? this.woreda,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is User &&
      other.id == id &&
      other.name == name &&
      other.phoneNumber == phoneNumber &&
      other.profilePicture == profilePicture &&
      other.region == region &&
      other.zone == zone &&
      other.woreda == woreda &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phoneNumber,
    profilePicture,
    region,
    zone,
    woreda,
    updatedAt,
  );
}

/// Result of a successful login or registration.
@immutable
final class AuthSession {
  const AuthSession({required this.token, required this.user});

  factory AuthSession.fromJson(JsonMap json) => AuthSession(
    token: json.readString('token'),
    user: User.fromJson(json.readMapOrNull('user') ?? const {}),
  );

  final String token;
  final User user;
}

/// Registration form data. The backend expects location nested.
@immutable
final class RegistrationRequest {
  const RegistrationRequest({
    required this.name,
    required this.phoneNumber,
    required this.password,
    required this.region,
    required this.zone,
    required this.woreda,
  });

  final String name;
  final String phoneNumber;
  final String password;
  final String region;
  final String zone;
  final String woreda;

  JsonMap toJson() => {
    'name': name,
    'phoneNumber': phoneNumber,
    'password': password,
    'location': {'region': region, 'zone': zone, 'woreda': woreda},
  };
}
