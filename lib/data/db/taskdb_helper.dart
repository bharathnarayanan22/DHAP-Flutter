import 'package:cbl/cbl.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

class TaskdbHelper {
  final _core = CouchbaseCoreHelper();

  /// Couchbase document shape for a task. Doc keys for address/location/status
  /// are Capitalized (`Status`, `StartLocation`, …) — a pre-existing
  /// convention all read paths depend on.
  Map<String, dynamic> _taskToDoc(Task task) => {
        'type': 'task',
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'volunteer': task.volunteer,
        'volunteersAccepted': task.volunteersAccepted,
        'StartAddress': task.startAddress,
        'EndAddress': task.endAddress,
        'StartLocation':
            '${task.startLocation.latitude},${task.startLocation.longitude}',
        'EndLocation':
            '${task.endLocation.latitude},${task.endLocation.longitude}',
        'Status': task.status,
        'proofs': task.proofs
            .map((p) => {'message': p.message, 'mediaPaths': p.mediaPaths})
            .toList(),
        'assignedUserIds': task.assignedUserIds,
        'pendingSync': task.pendingSync,
      };

  Task _taskFromMap(Map<String, dynamic> dataMap) {
    LatLng parseLatLng(dynamic value) {
      final parts = (value as String? ?? "0,0").split(',');
      return LatLng(
        double.tryParse(parts[0]) ?? 0.0,
        parts.length > 1 ? (double.tryParse(parts[1]) ?? 0.0) : 0.0,
      );
    }

    return Task(
      id: dataMap['id'] as String?,
      title: dataMap['title'] as String? ?? '',
      description: dataMap['description'] as String? ?? '',
      volunteer: (dataMap['volunteer'] ?? 0) as int,
      volunteersAccepted: (dataMap['volunteersAccepted'] ?? 0) as int,
      startAddress: dataMap['StartAddress'] as String? ?? '',
      endAddress: dataMap['EndAddress'] as String? ?? '',
      startLocation: parseLatLng(dataMap['StartLocation']),
      endLocation: parseLatLng(dataMap['EndLocation']),
      status: dataMap['Status'] as String? ?? '',
      proofs: (dataMap['proofs'] as List<dynamic>? ?? [])
          .map(
            (e) => Proof(
              message: e['message'] ?? '',
              mediaPaths: List<String>.from(e['mediaPaths'] ?? []),
            ),
          )
          .toList(),
      assignedUserIds:
          List<String>.from(dataMap['assignedUserIds'] as List? ?? []),
      pendingSync: (dataMap['pendingSync'] ?? false) as bool,
    );
  }

  /// Insert-or-overwrite keyed by [Task.id] — also the upsert path for
  /// documents fetched from the server (doc id == server id).
  Future<void> addTask(Task task) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = MutableDocument.withId(task.id, _taskToDoc(task));
    await collection.saveDocument(doc);
    debugPrint("Task saved in Couchbase: ${task.title}");
  }

  /// Bulk upsert inside a single batch so the live watch streams (this
  /// repository's subscription and the dashboard's combineLatest) are notified
  /// ONCE at the end instead of once per document. Saving server pulls one at a
  /// time triggered an emit/re-parse storm that froze the UI for the whole load
  /// — same problem [CouchbaseCoreHelper.clearAllData] solves on logout.
  Future<void> addTasks(List<Task> tasks) async {
    if (tasks.isEmpty) return;
    final db = await _core.database;
    final collection = await db.defaultCollection;

    await db.inBatch(() async {
      for (final task in tasks) {
        await collection.saveDocument(
          MutableDocument.withId(task.id, _taskToDoc(task)),
        );
      }
    });
    debugPrint("${tasks.length} tasks saved in Couchbase (batched)");
  }

  /// Batched counterpart to [deleteTask] — collapses the reconcile sweep's
  /// per-doc deletes into one watch notification.
  Future<void> deleteTasks(List<String> ids) async {
    if (ids.isEmpty) return;
    final db = await _core.database;
    final collection = await db.defaultCollection;

    await db.inBatch(() async {
      for (final id in ids) {
        final doc = await collection.document(id.toString());
        if (doc != null) await collection.deleteDocument(doc);
      }
    });
    debugPrint("${ids.length} tasks deleted in Couchbase (batched)");
  }

  Future<List<Task>> getAllTasks() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final query = QueryBuilder.createAsync()
        .select(SelectResult.all())
        .from(DataSource.collection(collection))
        .where(Expression.property('type').equalTo(Expression.string('task')));

    final result = await query.execute();

    final List<Task> tasks = [];

    await for (final row in result.asStream()) {
      final data = row.dictionary(collection.name);
      if (data != null) {
        tasks.add(_taskFromMap(Map<String, dynamic>.from(data.toPlainMap())));
      }
    }

    return tasks;
  }

  Stream<List<Task>> watchAllTasks() async* {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final query = QueryBuilder.createAsync()
        .select(SelectResult.all())
        .from(DataSource.collection(collection))
        .where(Expression.property('type').equalTo(Expression.string('task')));

    final listener = query.changes();

    await for (final change in listener.asBroadcastStream()) {
      final results = await change.results.allResults();
      final List<Task> tasks = [];

      for (final row in results) {
        final data = row.dictionary(collection.name);
        if (data == null) continue;
        tasks.add(_taskFromMap(Map<String, dynamic>.from(data.toPlainMap())));
      }

      yield tasks;
    }
  }

  Future<void> deleteTask(String id) async {
    debugPrint("Deleting task with id: $id");
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = await collection.document(id.toString());
    debugPrint("Task to be deleted: $doc");
    if (doc != null) {
      await collection.deleteDocument(doc);
      debugPrint("Task deleted: $id");
    }
  }

  Future<Task> getTaskById(String id) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = await collection.document(id);
    if (doc == null) {
      throw Exception('Task not found');
    }
    // Direct document fetches expose fields at the top level (unlike query
    // rows, which nest them under the collection name).
    return _taskFromMap(Map<String, dynamic>.from(doc.toPlainMap()));
  }

  Future<void> updateTask(Task updatedTask) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = MutableDocument.withId(updatedTask.id, _taskToDoc(updatedTask));

    await collection.saveDocument(doc);
    debugPrint("Task updated in Couchbase: ${updatedTask.title}");

    if (updatedTask.status == 'Completed') {
      final query = QueryBuilder.createAsync()
          .selectAllDistinct([SelectResult.expression(Meta.id)])
          .from(DataSource.collection(collection))
          .where(
            Expression.property('type')
                .equalTo(Expression.string('user'))
                .and(
                  ArrayFunction.contains(
                    Expression.property('taskIds'),
                    value: Expression.string(updatedTask.id),
                  ),
                ),
          );

      final resultSet = await query.execute();

      final results = await resultSet.allResults();
      for (final result in results) {
        final userId = result.string('id');
        if (userId == null) continue;
        final userDoc = await collection.document(userId);
        if (userDoc != null) {
          final mutableUser = userDoc.toMutable();

          mutableUser.setBoolean(key: 'inTask', false);

          await collection.saveDocument(mutableUser);
          debugPrint("👤 User $userId updated — inTask: false, task removed");
        }
      }
    }
  }
}
