import 'package:dhap_flutter_project/data/db/dashboard_stats_db_helper.dart';
import 'package:dhap_flutter_project/data/model/dashboard_stats.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:dhap_flutter_project/data/remote/dashboard_api_service.dart';
import 'package:flutter/cupertino.dart';

/// Offline-first seam for the dashboard counts: online pulls fresh stats from
/// `/dashboard/stats` and caches them; offline (or on error) serves the last
/// cached stats so the dashboard still shows the last-known figures.
class DashboardRepository {
  final DashboardApiService _api = DashboardApiService();
  final DashboardStatsDbHelper _cache = DashboardStatsDbHelper();
  final ConnectivityService _connectivity = ConnectivityService();

  Future<DashboardStats?> fetchStats() async {
    if (!await _connectivity.isOnline) {
      return _cache.get();
    }
    try {
      final stats = await _api.fetch();
      await _cache.save(stats);
      return stats;
    } on ApiException catch (e) {
      debugPrint('fetchStats failed, serving cached stats: ${e.message}');
      return _cache.get();
    }
  }
}
