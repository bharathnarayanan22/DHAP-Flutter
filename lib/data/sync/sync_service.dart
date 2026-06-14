import 'dart:async';

import 'package:dhap_flutter_project/data/db/applicationdb_helper.dart';
import 'package:dhap_flutter_project/data/db/outboxdb_helper.dart';
import 'package:dhap_flutter_project/data/db/requestdb_helper.dart';
import 'package:dhap_flutter_project/data/db/resourcedb_helper.dart';
import 'package:dhap_flutter_project/data/db/taskdb_helper.dart';
import 'package:dhap_flutter_project/data/db/userdb_helper.dart';
import 'package:dhap_flutter_project/data/model/outbox_op.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/application_api_service.dart';
import 'package:dhap_flutter_project/data/remote/connectivity_service.dart';
import 'package:dhap_flutter_project/data/remote/file_api_service.dart';
import 'package:dhap_flutter_project/data/remote/request_api_service.dart';
import 'package:dhap_flutter_project/data/remote/resource_api_service.dart';
import 'package:dhap_flutter_project/data/remote/task_api_service.dart';
import 'package:dhap_flutter_project/data/remote/user_api_service.dart';
import 'package:flutter/foundation.dart';

/// Drains the offline outbox FIFO when connectivity returns.
///
/// Replay outcomes:
/// - 2xx → apply the server response locally (re-keying optimistic client
///   UUIDs to server ids) and delete the outbox entry.
/// - network error / 5xx → stop this run; remaining entries wait for the
///   next trigger.
/// - permanent 4xx (validation/conflict) → roll back the optimistic local
///   doc, drop the entry so the queue never wedges, and emit on
///   [onSyncError] so the UI can show a non-blocking message.
class SyncService {
  static final SyncService _instance = SyncService._internal();

  factory SyncService() => _instance;

  SyncService._internal();

  final _outbox = OutboxDbHelper();
  final _connectivity = ConnectivityService();

  final _taskDb = TaskdbHelper();
  final _taskApi = TaskApiService();
  final _fileApi = FileApiService();
  final _resourceDb = ResourcedbHelper();
  final _resourceApi = ResourceApiService();
  final _requestDb = RequestdbHelper();
  final _requestApi = RequestApiService();
  final _applicationDb = ApplicationDbHelper();
  final _applicationApi = ApplicationApiService();
  final _userDb = UserDbHelper();
  final _userApi = UserApiService();

  final _syncErrorController = StreamController<String>.broadcast();

  /// Non-blocking sync failures ("Couldn't sync your task — …").
  Stream<String> get onSyncError => _syncErrorController.stream;

  StreamSubscription<bool>? _connectivitySub;
  bool _running = false;

  /// Call once at app start: runs an initial sync and re-syncs on every
  /// offline → online transition.
  void start() {
    unawaited(runSync());
    _connectivitySub ??= _connectivity.onStatusChange.listen((online) {
      if (online) unawaited(runSync());
    });
  }

  Future<void> runSync() async {
    if (_running) return;
    if (!await _connectivity.isOnline) return;
    _running = true;

    // localId -> serverId resolved during this run, so dependent ops (e.g. a
    // proof on an offline-created task) target the right server id.
    final idRemap = <String, String>{};

    try {
      final pending = await _outbox.getAllPending();
      if (pending.isEmpty) return;
      debugPrint('SyncService: replaying ${pending.length} queued op(s)');

      for (final op in pending) {
        try {
          await _replay(op, idRemap);
          await _outbox.delete(op.id);
        } on ApiException catch (e) {
          final code = e.statusCode;
          final permanent = code != null && code >= 400 && code < 500;
          if (permanent) {
            await _rollback(op);
            await _outbox.delete(op.id);
            _syncErrorController
                .add("Couldn't sync your ${op.entityType}: ${e.message}");
            debugPrint('SyncService: dropped ${op.op} (${e.message})');
          } else {
            // Network / server error — keep the entry, stop this run.
            await _outbox.markFailed(op.id, e.message);
            debugPrint('SyncService: paused (${e.message})');
            return;
          }
        }
      }
    } finally {
      _running = false;
    }
  }

  Future<void> _replay(OutboxOp op, Map<String, String> idRemap) async {
    switch (op.op) {
      case 'createTask':
        final created = await _taskApi.create(op.payload);
        await _taskDb.deleteTask(op.localId);
        await _taskDb.addTask(created);
        idRemap[op.localId] = created.id;
        break;

      case 'submitProof':
        final taskId = idRemap[op.localId] ?? op.localId;
        final localPaths =
            List<String>.from(op.extra['localMediaPaths'] ?? []);
        final urls = <String>[
          for (final path in localPaths)
            path.startsWith('http') ? path : await _fileApi.upload(path),
        ];
        final message = (op.payload['message'] ?? '') as String;

        // Build the full proof list from the current local doc, replacing
        // the optimistic local-path proof with the uploaded URLs.
        final task = await _taskDb.getTaskById(taskId);
        final proofs = [
          ...task.proofs.where(
            (p) => !(p.message == message &&
                p.mediaPaths.length == localPaths.length),
          ),
          Proof(message: message, mediaPaths: urls),
        ];

        final updated = await _taskApi.patch(taskId,
            status: 'In Verification', proofs: proofs);
        await _taskDb.addTask(updated);
        break;

      case 'donateResource':
        final created = await _resourceApi.create(op.payload);
        await _resourceDb.deleteResource(op.localId);
        await _resourceDb.addResource(created);
        idRemap[op.localId] = created.id;
        break;

      case 'createRequest':
        final created = await _requestApi.create(op.payload);
        await _requestDb.deleteRequest(op.localId);
        await _requestDb.addRequest(created);
        idRemap[op.localId] = created.id;
        break;

      case 'submitApplication':
        final created = await _applicationApi.create(op.payload);
        await _applicationDb.deleteApplication(op.localId);
        await _applicationDb.upsertApplication(created);
        idRemap[op.localId] = created.id;
        break;

      case 'editProfile':
        final updated = await _userApi.patchProfile(op.localId, op.payload);
        final existing = await _userDb.getUserByEmail(updated.email);
        await _userDb.saveUser(updated.copyWith(
          password: existing?.password,
          taskIds: existing?.taskIds,
          resourceIds: existing?.resourceIds,
        ));
        break;

      default:
        debugPrint('SyncService: unknown op ${op.op} — dropping');
    }
  }

  /// Removes/repairs the optimistic local doc after a permanent rejection.
  Future<void> _rollback(OutboxOp op) async {
    switch (op.op) {
      case 'createTask':
        await _taskDb.deleteTask(op.localId);
        break;
      case 'donateResource':
        await _resourceDb.deleteResource(op.localId);
        break;
      case 'createRequest':
        await _requestDb.deleteRequest(op.localId);
        break;
      case 'submitProof':
        // Revert the optimistic 'In Verification' flip; the proof stays
        // local-only until the volunteer retries.
        try {
          final task = await _taskDb.getTaskById(op.localId);
          task.status = 'In Progress';
          task.pendingSync = false;
          await _taskDb.addTask(task);
        } catch (_) {
          // Task no longer exists locally — nothing to roll back.
        }
        break;
      case 'submitApplication':
        // e.g. 409 already submitted — drop the optimistic doc and reset the
        // local isSubmitted flag so the user can act again.
        await _applicationDb.deleteApplication(op.localId);
        final email = (op.extra['email'] ?? '') as String;
        if (email.isNotEmpty) {
          await _userDb.updateUserSubmissionStatus(email, false);
        }
        break;
      // editProfile: nothing to roll back — the optimistic local profile
      // simply stays until the next successful fetch.
    }
  }
}
