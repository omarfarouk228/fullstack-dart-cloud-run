import 'dart:convert';

import 'package:http/http.dart' as http;

/// Verifies Firebase Authentication ID tokens from the backend.
///
/// There is no official Firebase Admin SDK for Dart, so verification can't
/// go through `firebase-admin`'s `verifyIdToken` like it would on Node/Python/
/// Go/Java. The two options that work from plain Dart are:
///
///  1. Verify the JWT signature locally against Google's rotating public
///     keys (fastest, no network round-trip per request, but requires a JWT
///     library, key-fetching/caching logic, and clock-skew handling).
///  2. Ask Google to verify it: `accounts:lookup` on the Identity Toolkit
///     REST API accepts an ID token and returns the associated account, or
///     an error if the token is invalid/expired. This is the approach
///     Firebase's own docs recommend for backends without an Admin SDK.
///
/// This demo uses option 2 for simplicity. For a high-traffic production
/// service, prefer option 1 (local JWKS verification) to avoid a network
/// call on every authenticated request.
class FirebaseAuthVerifier {
  FirebaseAuthVerifier({required this.apiKey, http.Client? client})
      : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  static const _lookupUrl =
      'https://identitytoolkit.googleapis.com/v1/accounts:lookup';

  /// Returns the verified user ID (`localId`), or `null` if the token is
  /// missing, malformed, expired, or otherwise rejected by Google.
  Future<String?> verifyIdToken(String? idToken) async {
    if (idToken == null || idToken.isEmpty) return null;

    final response = await _client.post(
      Uri.parse('$_lookupUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );

    if (response.statusCode != 200) return null;

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final users = body['users'] as List<dynamic>?;
    if (users == null || users.isEmpty) return null;

    return (users.first as Map<String, dynamic>)['localId'] as String?;
  }
}
