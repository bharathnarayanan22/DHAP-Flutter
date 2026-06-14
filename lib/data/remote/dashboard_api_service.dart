import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/data/model/dashboard_stats.dart';
import 'package:dhap_flutter_project/data/remote/base_api_service.dart';

/// Talks to the Spring Boot `GET /dashboard/stats` endpoint — aggregated
/// counts for the home dashboard in a single call.
class DashboardApiService extends BaseApiService {
  DashboardApiService({super.client});

  Future<DashboardStats> fetch() async {
    final json = await requestJson('GET', ApiConfig.dashboardStats);
    return DashboardStats.fromJson(json as Map<String, dynamic>);
  }
}
