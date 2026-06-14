import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/remote/base_api_service.dart';

/// Talks to the Spring Boot `/responses` endpoints (donor pledges).
class ResponseApiService extends BaseApiService {
  ResponseApiService({super.client});

  /// `GET /responses` — every page.
  Future<List<ResponseModel>> fetchAll() {
    return fetchAllPages(ApiConfig.responses, ResponseModel.fromJson);
  }

  /// `POST /responses` — pledge against a request (identity from JWT).
  /// Side effect server-side: the parent request's `quantityPledged` grows
  /// and auto-flips to ACCEPTED when filled.
  Future<ResponseModel> create(Map<String, dynamic> createBody) async {
    final json =
        await requestJson('POST', ApiConfig.responses, body: createBody);
    return ResponseModel.fromJson(json as Map<String, dynamic>);
  }

  /// `PATCH /responses/{id}/assign-task` → `taskAssigned: true`.
  Future<ResponseModel> assignTask(String id) async {
    final json =
        await requestJson('PATCH', ApiConfig.responseAssignTask(id));
    return ResponseModel.fromJson(json as Map<String, dynamic>);
  }
}
