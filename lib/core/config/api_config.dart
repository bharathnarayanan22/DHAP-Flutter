import 'dart:io' show Platform;

/// Central configuration for backend REST API endpoints.
///
/// The Spring Boot backend runs locally on `localhost:8080`. The Android
/// emulator cannot address the host as `localhost` (that points to the emulator
/// itself) — it reaches the host machine's `localhost` via `10.0.2.2`. On every
/// other target (iOS simulator, desktop) `localhost` is correct.
class ApiConfig {
  static const int _port = 8080;

  /// Compile-time override for the backend host. Physical devices can't use the
  /// emulator's `10.0.2.2` loopback alias, so pass the dev machine's LAN IP:
  ///   flutter run --dart-define=API_HOST=192.168.0.113
  /// (phone and machine on the same Wi-Fi). Left empty, the defaults below
  /// apply: `10.0.2.2` for the Android emulator, `localhost` elsewhere.
  static const String _envHost = String.fromEnvironment('API_HOST');

  static String get _host => _envHost.isNotEmpty
      ? _envHost
      : (Platform.isAndroid ? '10.0.2.2' : 'localhost');

  static String get baseUrl => 'http://$_host:$_port';

  /// The backend embeds its own loopback host (`localhost:8080`) in the media
  /// URLs it returns. That host is unreachable from the Android emulator or a
  /// physical device, so swap it for the host this client actually uses
  /// ([_host]). Local file paths (offline-pending proofs) and genuinely
  /// external URLs (e.g. a CDN/S3 in production) pass through unchanged.
  static String resolveMediaUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return url; // local file path, etc.
    const loopbackHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
    if (loopbackHosts.contains(uri.host)) {
      return uri.replace(host: _host, port: _port).toString();
    }
    return url;
  }

  // Auth (public: register / login / refresh)
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String me = '/auth/me';
  static const String logout = '/auth/logout';

  // Users
  static const String users = '/users';
  static String userById(String id) => '/users/$id';
  static String userRole(String id) => '/users/$id/role';
  static String userSubmissionStatus(String id) => '/users/$id/submission-status';

  // Tasks
  static const String tasks = '/tasks';
  static String taskById(String id) => '/tasks/$id';
  static String acceptTask(String id) => '/tasks/$id/accept';

  // Files (upload requires auth; GET /files/** is public)
  static const String filesUpload = '/files/upload';
  static const String filesPublicPrefix = '/files/';

  // Resources (donations)
  static const String resources = '/resources';
  static String resourceById(String id) => '/resources/$id';

  // Requests (coordinator needs)
  static const String requests = '/requests';
  static String requestResponses(String id) => '/requests/$id/responses';

  // Responses (donor pledges)
  static const String responses = '/responses';
  static String responseAssignTask(String id) => '/responses/$id/assign-task';

  // Dashboard (aggregated counts for the home dashboard)
  static const String dashboardStats = '/dashboard/stats';

  // Applications (become a coordinator)
  static const String applications = '/applications';
  static String applicationAccept(String id) => '/applications/$id/accept';
  static String applicationReject(String id) => '/applications/$id/reject';
}
