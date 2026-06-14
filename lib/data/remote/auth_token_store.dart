import 'package:dhap_flutter_project/data/db/sessiondb_helper.dart';

/// Single point of access to the persisted token pair and user id, so the
/// HTTP client and refresh flow never reach into the session document
/// directly.
class AuthTokenStore {
  final SessionDbHelper _session;

  AuthTokenStore({SessionDbHelper? session})
      : _session = session ?? SessionDbHelper();

  Future<String?> accessToken() => _session.getToken();

  Future<String?> refreshToken() => _session.getRefreshToken();

  Future<String?> userId() => _session.getUserId();

  Future<void> saveTokens({
    required String token,
    required String refreshToken,
  }) =>
      _session.updateTokens(token, refreshToken);

  Future<void> clear() => _session.clearSession();
}
