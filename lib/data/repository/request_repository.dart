import 'package:dhap_flutter_project/data/db/outboxdb_helper.dart';
import 'package:dhap_flutter_project/data/db/requestdb_helper.dart';
import 'package:dhap_flutter_project/data/model/outbox_op.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:dhap_flutter_project/data/remote/request_api_service.dart';
import 'package:flutter/cupertino.dart';

/// Offline-first seam for coordinator requests: reads stay on Couchbase,
/// [fetchRequests] upserts from the server (which owns `quantityPledged` and
/// the auto-Accept), and creating is a safe write (queued offline).
class RequestRepository {
  RequestRepository();

  final RequestdbHelper _dbHelper = RequestdbHelper();
  final RequestApiService _api = RequestApiService();
  final ConnectivityService _connectivity = ConnectivityService();
  final OutboxDbHelper _outbox = OutboxDbHelper();

  /// Pulls requests from the server and upserts into Couchbase. Best-effort.
  Future<void> fetchRequests() async {
    if (!await _connectivity.isOnline) return;
    try {
      final requests = await _api.fetchAll();
      for (final request in requests) {
        await _dbHelper.addRequest(request);
      }
      // Drop local docs the server no longer has (server-side deletions),
      // skipping unsynced offline creates.
      final serverIds = requests.map((r) => r.id).toSet();
      for (final local in await _dbHelper.getAllRequests()) {
        if (!local.pendingSync && !serverIds.contains(local.id)) {
          await _dbHelper.deleteRequest(local.id);
        }
      }
    } on ApiException catch (e) {
      debugPrint('fetchRequests failed, serving local cache: ${e.message}');
    }
  }

  /// Safe write: publishes on the server when online; queues offline.
  Future<void> addRequest(Request request) async {
    if (await _connectivity.isOnline) {
      try {
        final created = await _api.create(request.toCreateJson());
        await _dbHelper.addRequest(created);
        return;
      } on ApiException catch (e) {
        if (e.statusCode != null) rethrow;
      }
    }

    request.pendingSync = true;
    await _dbHelper.addRequest(request);
    await _outbox.enqueue(OutboxOp(
      op: 'createRequest',
      entityType: 'request',
      localId: request.id,
      payload: request.toCreateJson(),
    ));
  }

  Future<List<Request>> getAllRequests() async {
    return await _dbHelper.getAllRequests();
  }

  Stream<List<Request>> watchAllRequests() async* {
    yield* _dbHelper.watchAllRequests();
  }

  /// `GET /requests/{id}/responses` — server-side pledge list for a request.
  Future<List<ResponseModel>> fetchResponsesForRequest(String requestId) {
    return _api.fetchResponses(requestId);
  }
}
