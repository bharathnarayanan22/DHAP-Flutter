import 'package:dhap_flutter_project/core/util/json_mappers.dart';

/// Response returned by the Spring Boot `/auth/login`, `/auth/register` and
/// `/auth/refresh` endpoints, e.g.
/// `{ "id": "8d3f…", "email": "...", "role": "VOLUNTEER",
///    "token": "&lt;JWT&gt;", "refreshToken": "&lt;JWT&gt;" }`.
class AuthResponse {
  final String id;
  final String email;
  final String role;
  final String token;
  final String refreshToken;

  const AuthResponse({
    required this.id,
    required this.email,
    required this.role,
    required this.token,
    required this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      id: (json['id'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      role: (json['role'] ?? '') as String,
      token: (json['token'] ?? '') as String,
      refreshToken: (json['refreshToken'] ?? '') as String,
    );
  }

  /// The backend sends roles as UPPERCASE enum values (e.g. `VOLUNTEER`), but
  /// the app's UI and routing compare against `Volunteer` / `Donor` /
  /// `Coordinator`. Normalized via the shared json_mappers table.
  String get normalizedRole => role.isEmpty ? role : roleFromApi(role);
}
