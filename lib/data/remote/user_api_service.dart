import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/data/remote/base_api_service.dart';
import 'package:dhap_flutter_project/data/remote/paged_response.dart';

/// Talks to the Spring Boot `/users` endpoints.
class UserApiService extends BaseApiService {
  UserApiService({super.client});

  /// `GET /users` — every page.
  Future<List<User>> fetchAll() {
    return fetchAllPages(ApiConfig.users, User.fromJson);
  }

  /// Fetches a single page of `GET /users` for infinite-scroll lists.
  Future<PagedResponse<User>> fetchPaged({int page = 0, int size = 25}) {
    return fetchPage<User>(ApiConfig.users, User.fromJson,
        page: page, size: size);
  }

  /// `GET /users/{id}`.
  Future<User> fetchById(String id) async {
    final json = await requestJson('GET', ApiConfig.userById(id));
    return User.fromJson(json as Map<String, dynamic>);
  }

  /// `PATCH /users/{id}` — partial profile update (non-null fields applied).
  Future<User> patchProfile(String id, Map<String, dynamic> patchBody) async {
    final json =
        await requestJson('PATCH', ApiConfig.userById(id), body: patchBody);
    return User.fromJson(json as Map<String, dynamic>);
  }

  /// `PATCH /users/{id}/role` — [role] is the app's display string
  /// (`Donor`/`Volunteer` only; coordinator comes via application acceptance).
  Future<User> patchRole(String id, String role) async {
    final json = await requestJson('PATCH', ApiConfig.userRole(id),
        body: {'role': roleToApi(role)});
    return User.fromJson(json as Map<String, dynamic>);
  }

  /// `PATCH /users/{id}/submission-status`.
  Future<User> patchSubmissionStatus(String id, bool isSubmitted) async {
    final json = await requestJson('PATCH', ApiConfig.userSubmissionStatus(id),
        body: {'isSubmitted': isSubmitted});
    return User.fromJson(json as Map<String, dynamic>);
  }
}
