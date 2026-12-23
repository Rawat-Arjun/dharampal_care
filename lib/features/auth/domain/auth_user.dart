import 'package:flutter/foundation.dart';

/// A signed-in Firebase Authentication user, reduced to the fields the
/// patient app needs.
///
/// No tokens, passwords, OTPs or provider internals are stored on this model.
@immutable
class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
    this.phoneNumber,
    this.displayName,
    this.providerIds = const <String>{},
  });

  final String uid;
  final String? email;
  final String? phoneNumber;
  final String? displayName;

  /// Firebase provider IDs linked to this account, for example `password` and
  /// `phone`.
  final Set<String> providerIds;

  bool get hasEmailProvider => providerIds.contains('password');
  bool get hasPhoneProvider => providerIds.contains('phone');

  AuthUser copyWith({
    String? email,
    String? phoneNumber,
    String? displayName,
    Set<String>? providerIds,
  }) {
    return AuthUser(
      uid: uid,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      providerIds: providerIds ?? this.providerIds,
    );
  }
}
