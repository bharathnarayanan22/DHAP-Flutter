import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/remote/base_api_service.dart';

/// Talks to the Spring Boot `/requests` endpoints (coordinator needs).
class RequestApiService extends BaseApiService {
  RequestApiService({super.client});

  /// `GET /requests` — every page.
  Future<List<Request>> fetchAll() {
    return fetchAllPages(ApiConfig.requests, Request.fromJson);
  }

  /// `POST /requests` — coordinator publishes a need.
  Future<Request> create(Map<String, dynamic> createBody) async {
    final json =
        await requestJson('POST', ApiConfig.requests, body: createBody);
    return Request.fromJson(json as Map<String, dynamic>);
  }

  /// `GET /requests/{id}/responses` — all pledges for one request.
  Future<List<ResponseModel>> fetchResponses(String requestId) {
    return fetchAllPages(
        ApiConfig.requestResponses(requestId), ResponseModel.fromJson);
  }
}
