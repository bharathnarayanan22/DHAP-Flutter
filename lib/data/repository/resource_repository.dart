import 'package:dhap_flutter_project/data/db/outboxdb_helper.dart';
import 'package:dhap_flutter_project/data/db/resourcedb_helper.dart';
import 'package:dhap_flutter_project/data/model/outbox_op.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:dhap_flutter_project/data/remote/paged_response.dart';
import 'package:dhap_flutter_project/data/remote/resource_api_service.dart';
import 'package:flutter/cupertino.dart';

import '../model/resource_model.dart';

/// Offline-first seam for donations: reads stay on Couchbase, [fetchResources]
/// upserts from the server, and donating is a safe write (queued offline).
class ResourceRepository {
  ResourceRepository();

  final ResourcedbHelper _dbHelper = ResourcedbHelper();
  final ResourceApiService _api = ResourceApiService();
  final ConnectivityService _connectivity = ConnectivityService();
  final OutboxDbHelper _outbox = OutboxDbHelper();

  /// Pulls donations from the server (optionally one donor's) and upserts
  /// into Couchbase. Best-effort: failures keep serving the local cache.
  Future<void> fetchResources({String? donorId}) async {
    if (!await _connectivity.isOnline) return;
    try {
      final resources = await _api.fetchAll(donorId: donorId);
      // Batched upsert: one watch notification for the whole pull instead of
      // one per doc (per-doc saves froze the UI with a re-parse/rebuild storm).
      await _dbHelper.addResources(resources);
      // Drop local docs the server no longer has (server-side deletions), but
      // only on a full pull (a donor-filtered fetch returns a subset) and never
      // an unsynced offline create.
      if (donorId == null) {
        final serverIds = resources.map((r) => r.id).toSet();
        final staleIds = [
          for (final local in await _dbHelper.getAllResources())
            if (!local.pendingSync && !serverIds.contains(local.id)) local.id,
        ];
        await _dbHelper.deleteResources(staleIds);
      }
    } on ApiException catch (e) {
      debugPrint('fetchResources failed, serving local cache: ${e.message}');
    }
  }

  /// Single-page pull for the infinite-scroll list screen. Upserts the page
  /// into Couchbase but does NOT reconcile/delete. Throws [OfflineException]
  /// offline so the caller can fall back to the local cache.
  Future<PagedResponse<ResourceModel>> fetchResourcesPage(
      {int page = 0, int size = 25, String? donorId}) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Showing locally cached resources.");
    }
    final result =
        await _api.fetchPaged(page: page, size: size, donorId: donorId);
    await _dbHelper.addResources(result.content);
    return result;
  }

  /// Safe write: donates on the server when online (donor from JWT); queues
  /// in the outbox with an optimistic local doc when offline.
  Future<String> addResource(ResourceModel resource) async {
    if (await _connectivity.isOnline) {
      try {
        final created = await _api.create(resource.toCreateJson());
        return await _dbHelper.addResource(created);
      } on ApiException catch (e) {
        if (e.statusCode != null) rethrow;
      }
    }

    resource.pendingSync = true;
    final String id = await _dbHelper.addResource(resource);
    await _outbox.enqueue(OutboxOp(
      op: 'donateResource',
      entityType: 'resource',
      localId: resource.id,
      payload: resource.toCreateJson(),
    ));
    return id;
  }

  Future<List<ResourceModel>> getAllResources() async {
    return await _dbHelper.getAllResources();
  }

  Stream<List<ResourceModel>> watchAllResources() async* {
    yield* _dbHelper.watchAllResources();
  }

  /// Online-only: `DELETE /resources/{id}` then remove the local doc.
  Future<void> deleteResource(String id) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to delete this donation.");
    }
    await _api.delete(id);
    await _dbHelper.deleteResource(id);
  }
}
