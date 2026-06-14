import 'package:cbl/cbl.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:latlong2/latlong.dart';

class ResourcedbHelper {
  final _core = CouchbaseCoreHelper();

  Map<String, dynamic> _resourceToDoc(ResourceModel resource) => {
        'type': 'resource',
        'id': resource.id,
        'resource': resource.resource,
        'quantity': resource.quantity,
        'address': resource.address,
        'DonorName': resource.donorName,
        'ResourceType': resource.resourceType,
        'location':
            '${resource.location.latitude},${resource.location.longitude}',
        'donorId': resource.donorId,
        'pendingSync': resource.pendingSync,
      };

  Future<String> addResource(ResourceModel resource) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = MutableDocument.withId(resource.id, _resourceToDoc(resource));

    await collection.saveDocument(doc);
    debugPrint("Resource saved in Couchbase: ${resource.resource}");
    return resource.id;
  }

  /// Bulk upsert inside a single batch so the live watch streams (the
  /// dashboard's combineLatest and any list watcher) are notified ONCE at the
  /// end instead of once per document. Saving server pulls one at a time
  /// triggered an emit/re-parse storm that froze the UI for the whole load —
  /// same problem [CouchbaseCoreHelper.clearAllData] solves on logout.
  Future<void> addResources(List<ResourceModel> resources) async {
    if (resources.isEmpty) return;
    final db = await _core.database;
    final collection = await db.defaultCollection;

    await db.inBatch(() async {
      for (final resource in resources) {
        await collection.saveDocument(
          MutableDocument.withId(resource.id, _resourceToDoc(resource)),
        );
      }
    });
    debugPrint("${resources.length} resources saved in Couchbase (batched)");
  }

  /// Batched counterpart to [deleteResource] — collapses the reconcile sweep's
  /// per-doc deletes into one watch notification.
  Future<void> deleteResources(List<String> ids) async {
    if (ids.isEmpty) return;
    final db = await _core.database;
    final collection = await db.defaultCollection;

    await db.inBatch(() async {
      for (final id in ids) {
        final doc = await collection.document(id);
        if (doc != null) await collection.deleteDocument(doc);
      }
    });
    debugPrint("${ids.length} resources deleted in Couchbase (batched)");
  }

  Future<List<ResourceModel>> getAllResources() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;


    final query = QueryBuilder.createAsync()
        .select(SelectResult.all())
        .from(DataSource.collection(collection))
        .where(
      Expression.property('type').equalTo(Expression.string('resource')),
    );

    final result = await query.execute();

    final List<ResourceModel> resources = [];

    await for (final row in result.asStream()) {
      final data = row.dictionary(collection.name);
      if (data == null) continue;

      final dataMap = Map<String, dynamic>.from(data.toPlainMap());

      double lat = 0.0, lng = 0.0;

      final locationRaw = dataMap['location'];
      if (locationRaw is String) {
        final parts = locationRaw.split(',');
        lat = double.tryParse(parts[0]) ?? 0.0;
        lng = double.tryParse(parts[1]) ?? 0.0;
      } else if (locationRaw is Map) {
        lat = (locationRaw['latitude'] as num?)?.toDouble() ?? 0.0;
        lng = (locationRaw['longitude'] as num?)?.toDouble() ?? 0.0;
      }

      resources.add(
        ResourceModel(
          id: data.string('id') ?? '',
          resource: data.string('resource') ?? '',
          quantity: data.integer('quantity'),
          address: data.string('address') ?? '',
          donorName: data.string('DonorName') ?? '',
          resourceType: data.string('ResourceType') ?? '',
          location: LatLng(lat, lng),
          donorId: data.string('donorId') ?? '',
          pendingSync: data.boolean('pendingSync'),
        ),
      );
    }

    return resources;
  }

  Stream<List<ResourceModel>> watchAllResources() async* {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final query = QueryBuilder.createAsync()
        .select(SelectResult.all())
        .from(DataSource.collection(collection))
        .where(Expression.property('type').equalTo(Expression.string('resource')));

    final listener = query.changes();

    await for (final change in listener.asBroadcastStream()) {
      final results = await change.results.allResults();
      final List<ResourceModel> resources = [];

      for (final row in results) {
        final data = row.dictionary(collection.name);
        if (data == null) continue;

        final dataMap = Map<String, dynamic>.from(data.toPlainMap());
        double lat = 0.0, lng = 0.0;

        final locationRaw = dataMap['location'];
        if (locationRaw is String) {
          final parts = locationRaw.split(',');
          lat = double.tryParse(parts[0]) ?? 0.0;
          lng = double.tryParse(parts[1]) ?? 0.0;
        } else if (locationRaw is Map) {
          lat = (locationRaw['latitude'] as num?)?.toDouble() ?? 0.0;
          lng = (locationRaw['longitude'] as num?)?.toDouble() ?? 0.0;
        }

        resources.add(ResourceModel(
          id: data.string('id') ?? '',
          resource: data.string('resource') ?? '',
          quantity: data.integer('quantity'),
          address: data.string('address') ?? '',
          donorName: data.string('DonorName') ?? '',
          resourceType: data.string('ResourceType') ?? '',
          location: LatLng(lat, lng),
          donorId: data.string('donorId') ?? '',
          pendingSync: data.boolean('pendingSync'),
        ));
      }
    
      debugPrint("Updated Resources (${resources.length})");
      yield resources;
    }
  }


  Future<void> deleteResource(String id) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = await collection.document(id);
    if (doc != null) {
      await collection.deleteDocument(doc);
      debugPrint("Task deleted: $id");
    }
  }
}
