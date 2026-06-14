import 'package:cbl/cbl.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/model/outbox_op.dart';
import 'package:flutter/foundation.dart';

/// Persists queued offline writes (`type: 'outbox'`) in the existing
/// Couchbase database, FIFO by `createdAt`.
class OutboxDbHelper {
  final _core = CouchbaseCoreHelper();

  Future<void> enqueue(OutboxOp op) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = MutableDocument.withId(op.id, op.toMap());
    await collection.saveDocument(doc);
    debugPrint("Outbox op queued: ${op.op} (${op.localId})");
  }

  Future<List<OutboxOp>> getAllPending() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final query = QueryBuilder.createAsync()
        .select(SelectResult.all())
        .from(DataSource.collection(collection))
        .where(
          Expression.property('type').equalTo(Expression.string('outbox')),
        )
        .orderBy(Ordering.property('createdAt').ascending());

    final result = await query.execute();
    final List<OutboxOp> ops = [];

    await for (final row in result.asStream()) {
      final data = row.dictionary(collection.name);
      if (data != null) {
        ops.add(OutboxOp.fromMap(Map<String, dynamic>.from(data.toPlainMap())));
      }
    }
    return ops;
  }

  Future<void> delete(String opId) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = await collection.document(opId);
    if (doc != null) {
      await collection.deleteDocument(doc);
      debugPrint("Outbox op removed: $opId");
    }
  }

  Future<void> markFailed(String opId, String error) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = await collection.document(opId);
    if (doc != null) {
      final mutable = doc.toMutable()
        ..setInteger(doc.integer('attempts') + 1, key: 'attempts')
        ..setString(error, key: 'lastError');
      await collection.saveDocument(mutable);
    }
  }

  /// Emits the number of pending outbox ops — drives "pending sync" badges.
  Stream<int> watchPendingCount() async* {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final query = QueryBuilder.createAsync()
        .select(SelectResult.expression(Meta.id))
        .from(DataSource.collection(collection))
        .where(
          Expression.property('type').equalTo(Expression.string('outbox')),
        );

    await for (final change in query.changes().asBroadcastStream()) {
      final results = await change.results.allResults();
      yield results.length;
    }
  }
}
