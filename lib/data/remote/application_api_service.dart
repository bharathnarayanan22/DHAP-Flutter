import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:dhap_flutter_project/data/model/application_model.dart';
import 'package:dhap_flutter_project/data/remote/base_api_service.dart';

/// Talks to the Spring Boot `/applications` endpoints (become a coordinator).
class ApplicationApiService extends BaseApiService {
  ApplicationApiService({super.client});

  /// `GET /applications[?status=]` — [status] is the app's lowercase string.
  Future<List<CoordinatorApplication>> fetchAll({String? status}) {
    return fetchAllPages(
        ApiConfig.applications, CoordinatorApplication.fromJson,
        query: {
          if (status != null) 'status': applicationStatusToApi(status),
        });
  }

  /// `POST /applications` — apply (identity from JWT). Side effect: the
  /// applicant's `isSubmitted` flips to true. 409 = already submitted /
  /// already a coordinator.
  Future<CoordinatorApplication> create(Map<String, dynamic> createBody) async {
    final json =
        await requestJson('POST', ApiConfig.applications, body: createBody);
    return CoordinatorApplication.fromJson(json as Map<String, dynamic>);
  }

  /// `PATCH /applications/{id}/accept` — applicant's role → COORDINATOR.
  Future<CoordinatorApplication> accept(String id) async {
    final json = await requestJson('PATCH', ApiConfig.applicationAccept(id));
    return CoordinatorApplication.fromJson(json as Map<String, dynamic>);
  }

  /// `PATCH /applications/{id}/reject` — applicant can re-apply.
  Future<CoordinatorApplication> reject(String id) async {
    final json = await requestJson('PATCH', ApiConfig.applicationReject(id));
    return CoordinatorApplication.fromJson(json as Map<String, dynamic>);
  }
}
