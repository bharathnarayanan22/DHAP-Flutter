import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/remote/base_api_service.dart';
import 'package:dhap_flutter_project/data/remote/paged_response.dart';

/// Talks to the Spring Boot `/tasks` endpoints.
class TaskApiService extends BaseApiService {
  TaskApiService({super.client});

  /// Fetches every page of `GET /tasks`. [status] takes the app's display
  /// string (e.g. `'Pending'`) and is converted to the API enum.
  Future<List<Task>> fetchAll({String? status, String? volunteerId}) {
    return fetchAllPages(ApiConfig.tasks, Task.fromJson, query: {
      if (status != null) 'status': taskStatusToApi(status),
      if (volunteerId != null) 'volunteerId': volunteerId,
    });
  }

  /// Fetches a single page of `GET /tasks` for infinite-scroll list screens.
  Future<PagedResponse<Task>> fetchPaged(
      {int page = 0, int size = 25, String? status, String? volunteerId}) {
    return fetchPage<Task>(ApiConfig.tasks, Task.fromJson,
        page: page,
        size: size,
        query: {
          if (status != null) 'status': taskStatusToApi(status),
          if (volunteerId != null) 'volunteerId': volunteerId,
        });
  }

  /// `POST /tasks` — coordinator creates a task.
  Future<Task> create(Map<String, dynamic> createBody) async {
    final json = await requestJson('POST', ApiConfig.tasks, body: createBody);
    return Task.fromJson(json as Map<String, dynamic>);
  }

  /// `POST /tasks/{id}/accept` — volunteer accepts (identity from JWT).
  /// 409 = task full / already accepted.
  Future<Task> accept(String taskId) async {
    final json = await requestJson('POST', ApiConfig.acceptTask(taskId));
    return Task.fromJson(json as Map<String, dynamic>);
  }

  /// `PATCH /tasks/{id}` — proof submission (`IN_VERIFICATION` + proofs) or
  /// completion (`COMPLETED`). [status] is the app's display string.
  Future<Task> patch(String taskId,
      {required String status, List<Proof>? proofs}) async {
    final json = await requestJson('PATCH', ApiConfig.taskById(taskId), body: {
      'status': taskStatusToApi(status),
      if (proofs != null) 'proofs': proofs.map((p) => p.toJson()).toList(),
    });
    return Task.fromJson(json as Map<String, dynamic>);
  }

  /// `DELETE /tasks/{id}` → 204.
  Future<void> delete(String taskId) =>
      requestJson('DELETE', ApiConfig.taskById(taskId));
}
