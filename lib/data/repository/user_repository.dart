import 'package:dhap_flutter_project/data/db/outboxdb_helper.dart';
import 'package:dhap_flutter_project/data/db/userdb_helper.dart';
import 'package:dhap_flutter_project/data/model/outbox_op.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:dhap_flutter_project/data/remote/paged_response.dart';
import 'package:dhap_flutter_project/data/remote/user_api_service.dart';
import 'package:flutter/cupertino.dart';

/// Offline-first seam for users: reads stay on Couchbase (doc id = email),
/// [fetchUsers] upserts from the server, profile edits are safe writes and
/// role changes are online-only.
class UserRepository {
  final UserDbHelper _dbHelper = UserDbHelper();
  final UserApiService _api = UserApiService();
  final ConnectivityService _connectivity = ConnectivityService();
  final OutboxDbHelper _outbox = OutboxDbHelper();

  /// Pulls users from the server and upserts into Couchbase, preserving the
  /// local-only fields (`password`, `taskIds`, `resourceIds`) from the
  /// cached doc — the server never returns them.
  Future<void> fetchUsers() async {
    if (!await _connectivity.isOnline) return;
    try {
      final users = await _api.fetchAll();
      for (final user in users) {
        final existing = await _dbHelper.getUserByEmail(user.email);
        await _dbHelper.saveUser(user.copyWith(
          password: existing?.password,
          taskIds: existing?.taskIds,
          resourceIds: existing?.resourceIds,
        ));
      }
      // Drop local users the server no longer has (server-side deletions).
      // Users are created online-only, so there are no unsynced local docs.
      final serverEmails = users.map((u) => u.email).toSet();
      for (final local in await _dbHelper.getAllUsers()) {
        if (!serverEmails.contains(local.email)) {
          await _dbHelper.deleteUser(local.email);
        }
      }
    } on ApiException catch (e) {
      debugPrint('fetchUsers failed, serving local cache: ${e.message}');
    }
  }

  /// Single-page pull for the infinite-scroll list screen. Upserts the page
  /// (preserving local-only fields) but does NOT reconcile/delete. Throws
  /// [OfflineException] offline so the caller can fall back to the local cache.
  Future<PagedResponse<User>> fetchUsersPage({int page = 0, int size = 25}) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Showing locally cached users.");
    }
    final result = await _api.fetchPaged(page: page, size: size);
    for (final user in result.content) {
      final existing = await _dbHelper.getUserByEmail(user.email);
      await _dbHelper.saveUser(user.copyWith(
        password: existing?.password,
        taskIds: existing?.taskIds,
        resourceIds: existing?.resourceIds,
      ));
    }
    return result;
  }

  Future<void> addUser(User user) async {
    await _dbHelper.saveUser(user);
  }

  Future<List<User>> getAllUsers() async {
    return await _dbHelper.getAllUsers();
  }

  Stream<List<User>> watchAllUsers() async* {
    yield* _dbHelper.watchAllUsers();
  }

  Future<User?> getUserByEmail(String email) async {
    return await _dbHelper.getUserByEmail(email);
  }

  Future<void> acceptTask(String taskId, String userEmail) async {
    await _dbHelper.acceptTask(taskId, userEmail);
  }

  Future<void> addResource(String resourceId, String userEmail) async {
    await _dbHelper.addResource(resourceId, userEmail);
  }

  /// Safe write: `PATCH /users/{id}` when online, outbox when offline (the
  /// local doc is updated optimistically either way).
  Future<void> updateProfile(User user) async {
    if (await _connectivity.isOnline && user.id.isNotEmpty) {
      try {
        final updated = await _api.patchProfile(user.id, user.toPatchJson());
        await _dbHelper.saveUser(updated.copyWith(
          password: user.password,
          taskIds: user.taskIds,
          resourceIds: user.resourceIds,
        ));
        return;
      } on ApiException catch (e) {
        if (e.statusCode != null) rethrow;
      }
    }

    await _dbHelper.saveUser(user);
    await _outbox.enqueue(OutboxOp(
      op: 'editProfile',
      entityType: 'user',
      localId: user.id,
      payload: user.toPatchJson(),
    ));
  }

  /// Online-only: `PATCH /users/{id}/role` (the role switch must be visible
  /// to the whole system), then mirror locally.
  Future<void> updateUserRole(String email, String newRole) async {
    final user = await _dbHelper.getUserByEmail(email);
    if (user != null && user.id.isNotEmpty) {
      if (!await _connectivity.isOnline) {
        throw const OfflineException(
            "You're offline. Connect to the internet to switch roles.");
      }
      await _api.patchRole(user.id, newRole);
    }
    await _dbHelper.updateUserRole(email, newRole);
  }

  Future<void> updateUserSubmissionStatus(String email, bool isSubmitted) async {
    // The server flips isSubmitted itself on POST /applications; this only
    // keeps the local cache in line.
    await _dbHelper.updateUserSubmissionStatus(email, isSubmitted);
  }
}
