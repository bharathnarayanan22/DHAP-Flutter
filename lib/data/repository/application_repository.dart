import 'package:dhap_flutter_project/data/db/applicationdb_helper.dart';
import 'package:dhap_flutter_project/data/db/outboxdb_helper.dart';
import 'package:dhap_flutter_project/data/model/application_model.dart';
import 'package:dhap_flutter_project/data/model/outbox_op.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/application_api_service.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:flutter/cupertino.dart';

/// Offline-first seam for coordinator applications: applying is a safe write
/// (queued offline; the server 409s a duplicate at sync time), accept/reject
/// are contention-sensitive and online-only.
class ApplicationRepository {
  final ApplicationDbHelper _dbHelper = ApplicationDbHelper();
  final ApplicationApiService _api = ApplicationApiService();
  final ConnectivityService _connectivity = ConnectivityService();
  final OutboxDbHelper _outbox = OutboxDbHelper();

  /// Pulls applications from the server and upserts into Couchbase.
  Future<void> fetchApplications() async {
    if (!await _connectivity.isOnline) return;
    try {
      final applications = await _api.fetchAll();
      for (final application in applications) {
        await _dbHelper.upsertApplication(application);
      }
      // Drop local docs the server no longer has (server-side deletions).
      // CoordinatorApplication has no pendingSync flag, so skip ids still
      // queued in the outbox (optimistic offline applications not yet pushed).
      final serverIds = applications.map((a) => a.id).toSet();
      final pendingIds = (await _outbox.getAllPending())
          .where((op) => op.entityType == 'application')
          .map((op) => op.localId)
          .toSet();
      for (final local in await _dbHelper.getAllApplications()) {
        if (!pendingIds.contains(local.id) && !serverIds.contains(local.id)) {
          await _dbHelper.deleteApplication(local.id);
        }
      }
    } on ApiException catch (e) {
      debugPrint(
          'fetchApplications failed, serving local cache: ${e.message}');
    }
  }

  /// Safe write: `POST /applications` (identity from JWT) when online;
  /// queued in the outbox with an optimistic local doc when offline.
  Future<void> addApplication(String email, String message) async {
    if (await _connectivity.isOnline) {
      try {
        final created = await _api.create({'message': message});
        await _dbHelper.upsertApplication(created);
        return;
      } on ApiException catch (e) {
        if (e.statusCode != null) rethrow; // e.g. 409 already submitted
      }
    }

    final application = CoordinatorApplication(email: email, message: message);
    await _dbHelper.upsertApplication(application);
    await _outbox.enqueue(OutboxOp(
      op: 'submitApplication',
      entityType: 'application',
      localId: application.id,
      payload: application.toCreateJson(),
      extra: {'email': email},
    ));
  }

  /// Online-only: `PATCH /applications/{id}/accept` (server promotes the
  /// applicant to COORDINATOR), then mirror status + promotion locally.
  Future<void> acceptApplication(String applicationId, {bool promoteUser = true}) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to accept this application.");
    }
    final accepted = await _api.accept(applicationId);
    await _dbHelper.upsertApplication(accepted);
    if (promoteUser) {
      // Reuse the local promotion side-effect (role + isCoordinator).
      await _dbHelper.acceptApplication(applicationId, promoteUser: true);
    }
  }

  /// Online-only: `PATCH /applications/{id}/reject` (applicant can re-apply).
  Future<void> rejectApplication(String applicationId) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to reject this application.");
    }
    final rejected = await _api.reject(applicationId);
    await _dbHelper.upsertApplication(rejected);
  }

  Future<List<CoordinatorApplication>> getAllApplications() async {
    return await _dbHelper.getAllApplications();
  }
}
