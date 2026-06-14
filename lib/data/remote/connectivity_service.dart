import 'package:connectivity_plus/connectivity_plus.dart';

/// Singleton wrapper over `connectivity_plus`. "Connected to a network" is
/// treated as online — no active reachability probing, keeping it simple.
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();

  factory ConnectivityService() => _instance;

  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();

  Future<bool> get isOnline async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Emits `true`/`false` on connectivity transitions (deduplicated), used to
  /// trigger an outbox sync when the device comes back online.
  Stream<bool> get onStatusChange => _connectivity.onConnectivityChanged
      .map((results) => results.any((r) => r != ConnectivityResult.none))
      .distinct();
}
