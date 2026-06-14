import 'dart:async';

import 'package:dhap_flutter_project/data/db/outboxdb_helper.dart';
import 'package:dhap_flutter_project/data/db/taskdb_helper.dart';
import 'package:dhap_flutter_project/data/model/outbox_op.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:dhap_flutter_project/data/remote/file_api_service.dart';
import 'package:dhap_flutter_project/data/remote/paged_response.dart';
import 'package:dhap_flutter_project/data/remote/task_api_service.dart';
import 'package:flutter/cupertino.dart';

import '../model/task_model.dart';

/// Offline-first seam for tasks:
/// - reads come from Couchbase (watch streams / getAllTasks) — unchanged;
/// - [fetchTasks] pulls from the server and upserts into Couchbase;
/// - safe writes (create, proof) call the API when online and queue in the
///   outbox when offline;
/// - contention-sensitive writes (accept, complete, delete) are online-only
///   and throw [OfflineException] when there is no connectivity.
class TaskRepository {
  final TaskdbHelper _dbHelper = TaskdbHelper();
  final TaskApiService _api = TaskApiService();
  final FileApiService _fileApi = FileApiService();
  final ConnectivityService _connectivity = ConnectivityService();
  final OutboxDbHelper _outbox = OutboxDbHelper();

  final _taskController = StreamController<List<Task>>.broadcast();
  StreamSubscription<List<Task>>? _dbSubscription;

  TaskRepository() {
    _dbSubscription = _dbHelper.watchAllTasks().listen((tasks) {
      _taskController.add(tasks);
    });
  }

  Stream<List<Task>> watchAllTasks() => _taskController.stream;

  Future<List<Task>> getAllTasks() async {
    final tasks = await _dbHelper.getAllTasks();
    debugPrint("Fetched tasks: $tasks");
    return tasks;
  }

  /// Pulls tasks from the server and upserts into Couchbase so the watch
  /// streams refresh. Best-effort: offline or server-down keeps serving the
  /// local cache silently.
  Future<void> fetchTasks({String? status, String? volunteerId}) async {
    if (!await _connectivity.isOnline) return;
    try {
      final tasks =
          await _api.fetchAll(status: status, volunteerId: volunteerId);
      // Batched upsert: one watch notification for the whole pull instead of
      // one per doc (per-doc saves froze the UI with a re-parse/rebuild storm).
      await _dbHelper.addTasks(tasks);
      // Drop local docs the server no longer has (server-side deletions), but
      // only on a full pull (a filtered fetch returns a subset) and never an
      // unsynced offline create.
      if (status == null && volunteerId == null) {
        final serverIds = tasks.map((t) => t.id).toSet();
        final staleIds = [
          for (final local in await _dbHelper.getAllTasks())
            if (!local.pendingSync && !serverIds.contains(local.id)) local.id,
        ];
        await _dbHelper.deleteTasks(staleIds);
      }
    } on ApiException catch (e) {
      debugPrint('fetchTasks failed, serving local cache: ${e.message}');
    }
  }

  /// Single-page pull for the infinite-scroll list screen. Upserts the page
  /// into Couchbase (keeps the cache warm) but does NOT reconcile/delete —
  /// pruning stays in the full [fetchTasks]. Throws [OfflineException] offline
  /// so the caller can fall back to the local cache.
  Future<PagedResponse<Task>> fetchTasksPage(
      {int page = 0, int size = 25, String? status, String? volunteerId}) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Showing locally cached tasks.");
    }
    final result = await _api.fetchPaged(
        page: page, size: size, status: status, volunteerId: volunteerId);
    await _dbHelper.addTasks(result.content);
    return result;
  }

  /// Safe write: creates on the server when online; queues in the outbox
  /// (optimistic local doc with `pendingSync: true`) when offline.
  Future<void> addTask(Task task) async {
    if (await _connectivity.isOnline) {
      try {
        final created = await _api.create(task.toCreateJson());
        await _dbHelper.addTask(created);
        return;
      } on ApiException catch (e) {
        // Server rejected the request — surface it. A network blip (no
        // status code) falls through to the offline queue instead.
        if (e.statusCode != null) rethrow;
      }
    }

    task.pendingSync = true;
    await _dbHelper.addTask(task);
    await _outbox.enqueue(OutboxOp(
      op: 'createTask',
      entityType: 'task',
      localId: task.id,
      payload: task.toCreateJson(),
    ));
  }

  /// Contention-sensitive: `POST /tasks/{id}/accept` (identity from JWT).
  /// Throws [OfflineException] offline; 409 = full / already accepted.
  Future<Task> acceptTask(String taskId) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to accept this task.");
    }
    final updated = await _api.accept(taskId);
    await _dbHelper.addTask(updated);
    return updated;
  }

  /// Safe write: uploads proof media and PATCHes the task to
  /// `In Verification` when online; queues (with local file paths) offline.
  Future<void> submitProof(
      String taskId, String message, List<String> files) async {
    if (await _connectivity.isOnline) {
      try {
        final urls = <String>[
          for (final path in files)
            path.startsWith('http') ? path : await _fileApi.upload(path),
        ];
        final task = await _dbHelper.getTaskById(taskId);
        final proofs = [
          ...task.proofs,
          Proof(message: message, mediaPaths: urls),
        ];
        final updated = await _api.patch(taskId,
            status: 'In Verification', proofs: proofs);
        await _dbHelper.addTask(updated);
        return;
      } on ApiException catch (e) {
        if (e.statusCode != null) rethrow;
      }
    }

    // Offline: optimistic local update with the local file paths; the sync
    // replay uploads them and swaps in the URLs.
    final task = await _dbHelper.getTaskById(taskId);
    task.proofs = [...task.proofs, Proof(message: message, mediaPaths: files)];
    task.status = 'In Verification';
    task.pendingSync = true;
    await _dbHelper.addTask(task);
    await _outbox.enqueue(OutboxOp(
      op: 'submitProof',
      entityType: 'task',
      localId: taskId,
      payload: {'message': message},
      extra: {'localMediaPaths': files},
    ));
  }

  /// Contention-sensitive: coordinator approves completion. The server
  /// clears `inTask` for all assigned volunteers.
  Future<Task> completeTask(String taskId) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to verify this task.");
    }
    final updated = await _api.patch(taskId, status: 'Completed');
    // updateTask (not addTask) keeps the local inTask sweep for cached users.
    await _dbHelper.updateTask(updated);
    return updated;
  }

  /// Contention-sensitive (online-only, simplest): `DELETE /tasks/{id}`.
  Future<void> deleteTask(String id) async {
    if (!await _connectivity.isOnline) {
      throw const OfflineException(
          "You're offline. Connect to the internet to delete this task.");
    }
    await _api.delete(id);
    await _dbHelper.deleteTask(id);
  }

  /// Local-only legacy update (used by the edit-task page); server fields
  /// like status/proofs go through the dedicated methods above.
  Future<void> updateTask(Task updatedTask) async {
    await _dbHelper.updateTask(updatedTask);
  }

  void dispose() {
    _dbSubscription?.cancel();
    _taskController.close();
  }
}
