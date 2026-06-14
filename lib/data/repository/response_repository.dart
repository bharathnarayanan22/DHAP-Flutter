import 'package:dhap_flutter_project/data/db/responsedb_helper.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:dhap_flutter_project/data/remote/response_api_service.dart';
import 'package:flutter/cupertino.dart';

/// Offline-first seam for donor pledges. Pledging is contention-sensitive
/// (it fills the parent request's quantity server-side), so it is online-only.
class ResponseRepository {
  final ResponsedbHelper _dbHelper = ResponsedbHelper();
  final ResponseApiService _api = ResponseApiService();
  final ConnectivityService _connectivity = ConnectivityService();

  /// Pulls all pledges from the server and upserts into Couchbase.
  Future<void> fetchResponses() async {
    if (!await _connectivity.isOnline) return;
    try {
      final responses = await _api.fetchAll();
      for (final response in responses) {
        await _dbHelper.addResponse(response);
      }
      // Drop local docs the server no longer has (server-side deletions).
      // Responses are created online-only, so there are no unsynced local docs.
      final serverIds = responses.map((r) => r.id).toSet();
      for (final local in await _dbHelper.getAllResponses()) {
        if (!serverIds.contains(local.id)) {
          await _dbHelper.deleteResponse(local.id);
        }
      }
    } on ApiException catch (e) {
      debugPrint('fetchResponses failed, serving local cache: ${e.message}');
    }
  }

  /// Contention-sensitive: `POST /responses` (responder from JWT). The server
  /// updates the parent request's `quantityPledged`/status — refresh requests
  /// afterwards. Throws [OfflineException] when offline.
  Future<String> addResponse(ResponseModel response) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to respond to this request.");
    }
    final created = await _api.create(response.toCreateJson());
    debugPrint("Response added: ${created.id}, ${created.requestId}");
    return await _dbHelper.addResponse(created);
  }

  Future<List<ResponseModel>> getAllResponses() async {
    return await _dbHelper.getAllResponses();
  }

  Stream<List<ResponseModel>> watchAllResponses() async* {
    yield* _dbHelper.watchAllResponses();
  }

  Future<List<ResponseModel>> getResponsesForRequest(String requestId) {
    return _dbHelper.getResponsesForRequest(requestId);
  }

  /// Contention-sensitive: `PATCH /responses/{id}/assign-task` (online-only).
  Future<void> assignTaskFromResponse(String responseId) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to assign this task.");
    }
    final updated = await _api.assignTask(responseId);
    await _dbHelper.addResponse(updated);
  }
}
