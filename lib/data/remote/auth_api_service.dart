import 'dart:convert';
import 'dart:io';

import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:dhap_flutter_project/data/model/auth_response.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/data/remote/authenticated_client.dart';
import 'package:http/http.dart' as http;

export 'package:dhap_flutter_project/data/remote/api_exception.dart';

import 'package:dhap_flutter_project/data/remote/api_exception.dart';

/// Talks to the Spring Boot `/auth/**` endpoints.
class AuthApiService {
  final http.Client _client;

  AuthApiService({http.Client? client})
      : _client = client ?? AuthenticatedClient();

  Future<AuthResponse> login(String email, String password) {
    return _postAuth(ApiConfig.login, {
      'email': email,
      'password': password,
    });
  }

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    required String mobile,
    required String addressLine,
    required String city,
    required String country,
    required String pincode,
    required String role,
  }) {
    return _postAuth(ApiConfig.register, {
      'name': name,
      'email': email,
      'password': password,
      'mobile': mobile,
      'addressLine': addressLine,
      'city': city,
      'country': country,
      'pincode': pincode,
      // Backend uses an UPPERCASE role enum (per the login response).
      'role': role.toUpperCase(),
    });
  }

  /// Exchanges the stored refresh token for a rotated token pair.
  /// (The [AuthenticatedClient] does this automatically on 401 — this method
  /// exists for explicit flows/tests.)
  Future<AuthResponse> refresh(String refreshToken) {
    return _postAuth(ApiConfig.refresh, {'refreshToken': refreshToken});
  }

  /// Fetches the logged-in user's full profile (`GET /auth/me`) and maps it
  /// onto the local [User] model. [password] is local-only — the backend
  /// never returns it — so callers pass what they have (or empty).
  Future<User> me({String password = ''}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.me}');

    http.Response response;
    try {
      response = await _client.get(uri);
    } on SocketException {
      throw const AuthApiException('Cannot reach server. Is the backend running?');
    } on http.ClientException {
      throw const AuthApiException('Cannot reach server. Is the backend running?');
    }

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return User(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        password: password,
        mobile: (json['mobile'] ?? '') as String,
        addressLine: (json['addressLine'] ?? '') as String,
        city: (json['city'] ?? '') as String,
        country: (json['country'] ?? '') as String,
        pincode: (json['pincode'] ?? '') as String,
        role: roleFromApi((json['role'] ?? '') as String),
        isSubmitted: (json['isSubmitted'] ?? false) as bool,
      );
    }

    throw AuthApiException(_errorMessage(response),
        statusCode: response.statusCode);
  }

  /// Best-effort server-side logout. The backend is stateless — the client
  /// discards the token regardless, so callers may ignore failures.
  Future<void> logout() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.logout}');
    try {
      await _client.post(uri);
    } on SocketException {
      // Offline logout is fine — local session is cleared by the caller.
    } on http.ClientException {
      // Same as above.
    }
  }

  Future<AuthResponse> _postAuth(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    http.Response response;
    try {
      response = await _client.post(
        uri,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    } on SocketException {
      throw const AuthApiException(
        'Cannot reach server. Is the backend running?',
      );
    } on http.ClientException {
      throw const AuthApiException(
        'Cannot reach server. Is the backend running?',
      );
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return AuthResponse.fromJson(decoded);
    }

    throw AuthApiException(_errorMessage(response),
        statusCode: response.statusCode);
  }

  /// Extracts a user-friendly error from a non-2xx response.
  String _errorMessage(http.Response response) {
    // Try to read a `message` / `error` field from a JSON error body.
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final msg = decoded['message'] ?? decoded['error'];
        if (msg is String && msg.isNotEmpty) return msg;
      }
    } catch (_) {
      // Body wasn't JSON — fall through to status-based defaults.
    }

    switch (response.statusCode) {
      case 400:
        return 'Invalid request. Please check your details.';
      case 401:
        return 'Invalid email or password';
      case 409:
        return 'Email already registered';
      default:
        return 'Something went wrong (${response.statusCode}). Please try again.';
    }
  }
}
