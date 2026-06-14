import 'dart:async';
import 'dart:convert';

import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/data/remote/auth_token_store.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// The single `http.Client` shared by ALL API services.
///
/// Responsibilities:
/// - Attaches `Authorization: Bearer <token>` to every request except the
///   public endpoints (register / login / refresh and `GET /files/**`).
/// - On a 401, runs a **single-flight** refresh (`POST /auth/refresh`) so
///   concurrent 401s — e.g. the dashboard's parallel fetches — share one
///   refresh call, then retries the original request exactly once.
/// - If the refresh fails (or there is no refresh token), clears the session
///   and emits on [onAuthFailure] so the app can route back to the login page.
class AuthenticatedClient extends http.BaseClient {
  static final AuthenticatedClient _instance =
      AuthenticatedClient._(http.Client(), AuthTokenStore());

  factory AuthenticatedClient() => _instance;

  AuthenticatedClient._(this._inner, this._tokenStore);

  /// Test-only constructor so the refresh flow can be exercised with a mock
  /// inner client and token store.
  @visibleForTesting
  AuthenticatedClient.test(this._inner, this._tokenStore);

  final http.Client _inner;
  final AuthTokenStore _tokenStore;

  final _authFailureController = StreamController<void>.broadcast();

  /// Fires when a 401 could not be recovered by a token refresh. The app
  /// listens to this in `main.dart` and routes back to the auth page.
  Stream<void> get onAuthFailure => _authFailureController.stream;

  /// Shared in-flight refresh so concurrent 401s trigger only one
  /// `/auth/refresh` call.
  Future<bool>? _refreshing;

  bool _isPublic(http.BaseRequest request) {
    final path = request.url.path;
    if (path == ApiConfig.login ||
        path == ApiConfig.register ||
        path == ApiConfig.refresh) {
      return true;
    }
    // Proof media is publicly readable (GET /files/{year}/{month}/{name}),
    // but POST /files/upload requires auth.
    if (request.method == 'GET' &&
        path.startsWith(ApiConfig.filesPublicPrefix)) {
      return true;
    }
    return false;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (_isPublic(request)) return _inner.send(request);

    // Buffer the body so the request can be replayed after a token refresh
    // (a BaseRequest's stream can only be consumed once). This also covers
    // multipart uploads, which finalize to plain bytes.
    final bodyBytes = await request.finalize().toBytes();

    final token = await _tokenStore.accessToken();
    var response = await _send(request, bodyBytes, token);
    if (response.statusCode != 401) return response;

    final refreshed = await _refreshTokens();
    if (!refreshed) {
      await _tokenStore.clear();
      _authFailureController.add(null);
      return response; // surfaces as a 401 ApiException in the service layer
    }

    final newToken = await _tokenStore.accessToken();
    return _send(request, bodyBytes, newToken);
  }

  Future<http.StreamedResponse> _send(
    http.BaseRequest original,
    Uint8List bodyBytes,
    String? token,
  ) {
    final copy = http.Request(original.method, original.url)
      ..headers.addAll(original.headers)
      ..followRedirects = original.followRedirects
      ..maxRedirects = original.maxRedirects
      ..persistentConnection = original.persistentConnection
      ..bodyBytes = bodyBytes;
    if (token != null && token.isNotEmpty) {
      copy.headers['Authorization'] = 'Bearer $token';
    }
    return _inner.send(copy);
  }

  Future<bool> _refreshTokens() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final refreshToken = await _tokenStore.refreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final response = await _inner.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.refresh}'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final token = decoded['token'] as String?;
        final rotated = decoded['refreshToken'] as String?;
        if (token != null && rotated != null) {
          await _tokenStore.saveTokens(token: token, refreshToken: rotated);
          debugPrint('Access token refreshed');
          return true;
        }
      }
    } catch (e) {
      debugPrint('Token refresh failed: $e');
    }
    return false;
  }
}
