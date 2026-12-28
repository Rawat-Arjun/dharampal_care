import 'package:dharampal_care/features/auth/domain/auth_service.dart';

/// Supplies Firebase ID tokens to the API layer through the existing
/// [AuthService] abstraction.
///
/// The provider does not cache or persist tokens itself. Firebase keeps the
/// current token in memory and [forceRefresh] asks it for a new token after a
/// backend rejects the current one with HTTP 401.
class AuthTokenProvider {
  const AuthTokenProvider(this._authService);

  final AuthService _authService;

  Future<String> getIdToken({bool forceRefresh = false}) {
    return _authService.getIdToken(forceRefresh: forceRefresh);
  }
}
