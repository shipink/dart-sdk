import 'dart:async';

import 'json.dart';

/// Keeps the token while the app is closed, so the next start does not sign in again.
///
/// Implement it over the secure storage of your platform. An error thrown here
/// reaches the call that needed the token.
abstract interface class TokenStore {
  /// The token kept under [key], or null. [key] is different for each
  /// account and environment.
  FutureOr<StoredToken?> load(String key);

  FutureOr<void> save(String key, StoredToken token);
}

/// What a [TokenStore] keeps.
class StoredToken {
  const StoredToken({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  /// Null when [json] is not a kept token.
  static StoredToken? fromJson(Map<String, dynamic> json) {
    final expiresAt = asDate(json['expires_at']);
    if (expiresAt == null) return null;
    return StoredToken(
      accessToken: asString(json['access_token']),
      refreshToken: asString(json['refresh_token']),
      expiresAt: expiresAt,
    );
  }

  /// Null once the API rejected it.
  final String? accessToken;

  final String? refreshToken;

  /// When the SDK renews the access token, a little before it really expires.
  final DateTime expiresAt;

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'expires_at': expiresAt.toUtc().toIso8601String(),
      };
}
