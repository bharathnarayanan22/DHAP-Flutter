import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:dhap_flutter_project/data/remote/base_api_service.dart';
import 'package:dhap_flutter_project/data/remote/paged_response.dart';

/// Talks to the Spring Boot `/resources` endpoints (donations).
class ResourceApiService extends BaseApiService {
  ResourceApiService({super.client});

  /// `GET /resources[?donorId=]` — all donations, or one donor's
  /// "My Contributions".
  Future<List<ResourceModel>> fetchAll({String? donorId}) {
    return fetchAllPages(ApiConfig.resources, ResourceModel.fromJson, query: {
      if (donorId != null) 'donorId': donorId,
    });
  }

  /// Fetches a single page of `GET /resources` for infinite-scroll lists.
  Future<PagedResponse<ResourceModel>> fetchPaged(
      {int page = 0, int size = 25, String? donorId}) {
    return fetchPage<ResourceModel>(ApiConfig.resources, ResourceModel.fromJson,
        page: page,
        size: size,
        query: {if (donorId != null) 'donorId': donorId});
  }

  /// `POST /resources` — donor identity from JWT.
  Future<ResourceModel> create(Map<String, dynamic> createBody) async {
    final json =
        await requestJson('POST', ApiConfig.resources, body: createBody);
    return ResourceModel.fromJson(json as Map<String, dynamic>);
  }

  /// `DELETE /resources/{id}` → 204.
  Future<void> delete(String id) =>
      requestJson('DELETE', ApiConfig.resourceById(id));
}
