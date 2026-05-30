import 'package:cbl/cbl.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/foundation.dart';

class TaskdbHelper {
  final _core = CouchbaseCoreHelper();

  Future<void> addTask(Task task) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = MutableDocument.withId(task.id, {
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
    });

    await collection.saveDocument(doc);
    debugPrint("Task saved in Couchbase: ${task.title}");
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
        final dataMap = Map<String, dynamic>.from(data.toPlainMap());
        final startParts = (dataMap['StartLocation'] as String? ?? "0,0").split(
          ',',
        );
        final endParts = (dataMap['EndLocation'] as String? ?? "0,0").split(
          ',',
        );

        tasks.add(
          Task(
            id: data.string('id'),
            title: data.string('title') ?? '',
            description: data.string('description') ?? '',
            volunteer: data.integer('volunteer'),
            volunteersAccepted: data.integer('volunteersAccepted'),
            startAddress: data.string('StartAddress') ?? '',
            endAddress: data.string('EndAddress') ?? '',
            startLocation: LatLng(
              double.tryParse(startParts[0]) ?? 0.0,
              double.tryParse(startParts[1]) ?? 0.0,
            ),
            endLocation: LatLng(
              double.tryParse(endParts[0]) ?? 0.0,
              double.tryParse(endParts[1]) ?? 0.0,
            ),
            status: data.string('Status') ?? '',
            proofs: (dataMap['proofs'] as List<dynamic>? ?? [])
                .map(
                  (e) => Proof(
                    message: e['message'] ?? '',
                    mediaPaths: List<String>.from(e['mediaPaths'] ?? []),
                  ),
                )
                .toList(),
          ),
        );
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

        final dataMap = Map<String, dynamic>.from(data.toPlainMap());
        final startParts = (dataMap['StartLocation'] as String? ?? "0,0").split(',');
        final endParts = (dataMap['EndLocation'] as String? ?? "0,0").split(',');

        tasks.add(Task(
          id: data.string('id'),
          title: data.string('title') ?? '',
          description: data.string('description') ?? '',
          volunteer: data.integer('volunteer'),
          volunteersAccepted: data.integer('volunteersAccepted'),
          startAddress: data.string('StartAddress') ?? '',
          endAddress: data.string('EndAddress') ?? '',
          startLocation: LatLng(
            double.tryParse(startParts[0]) ?? 0.0,
            double.tryParse(startParts[1]) ?? 0.0,
          ),
          endLocation: LatLng(
            double.tryParse(endParts[0]) ?? 0.0,
            double.tryParse(endParts[1]) ?? 0.0,
          ),
          status: data.string('Status') ?? '',
          proofs: (dataMap['proofs'] as List<dynamic>? ?? [])
              .map((e) => Proof(
            message: e['message'] ?? '',
            mediaPaths: List<String>.from(e['mediaPaths'] ?? []),
          ))
              .toList(),
        ));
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
    final data = doc.dictionary('dhap');
    final startParts = (data?['StartLocation'] as String? ?? "0,0").split(',');
    final endParts = (data?['EndLocation'] as String? ?? "0,0").split(',');

    return Task(
      id: data?.string('id'),
      title: data?.string('title') ?? '',
      description: data?.string('description') ?? '',
      volunteer: data?.integer('volunteer') ?? 0,
      volunteersAccepted: data?.integer('volunteersAccepted') ?? 0,
      startAddress: data?.string('StartAddress') ?? '',
      endAddress: data?.string('EndAddress') ?? '',
      startLocation: LatLng(
        double.tryParse(startParts[0]) ?? 0.0,
        double.tryParse(startParts[1]) ?? 0.0,
      ),
      endLocation: LatLng(
        double.tryParse(endParts[0]) ?? 0.0,
        double.tryParse(endParts[1]) ?? 0.0,
      ),
      status: data?.string('Status') ?? '',
      proofs: (data?['proofs'] as List<dynamic>? ?? [])
          .map(
            (e) => Proof(
              message: e['message'] ?? '',
              mediaPaths: List<String>.from(e['mediaPaths'] ?? []),
            ),
          )
          .toList(),
    );
  }


  Future<void> updateTask(Task updatedTask) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = MutableDocument.withId(updatedTask.id, {
      'type': 'task',
      'id': updatedTask.id,
      'title': updatedTask.title,
      'description': updatedTask.description,
      'volunteer': updatedTask.volunteer,
      'volunteersAccepted': updatedTask.volunteersAccepted,
      'StartAddress': updatedTask.startAddress,
      'EndAddress': updatedTask.endAddress,
      'StartLocation':
          '${updatedTask.startLocation.latitude},${updatedTask.startLocation.longitude}',
      'EndLocation':
          '${updatedTask.endLocation.latitude},${updatedTask.endLocation.longitude}',
      'Status': updatedTask.status,
      'proofs': updatedTask.proofs
          .map(
            (proof) => {
              'message': proof.message,
              'mediaPaths': proof.mediaPaths,
            },
          )
          .toList(),
    });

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
