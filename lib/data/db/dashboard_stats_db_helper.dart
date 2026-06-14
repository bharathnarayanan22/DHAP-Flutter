import 'package:cbl/cbl.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/model/dashboard_stats.dart';
import 'package:flutter/cupertino.dart';

/// Caches the last successful `/dashboard/stats` response in a single
/// Couchbase document so the dashboard can render the last-known figures
/// while offline.
class DashboardStatsDbHelper {
  final _core = CouchbaseCoreHelper();
  static const _docId = 'dashboardStats';

  Future<void> save(DashboardStats stats) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = MutableDocument.withId(_docId, {
      'type': 'dashboardStats',
      'stats': stats.toMap(),
    });
    await collection.saveDocument(doc);
    debugPrint("Dashboard stats cached in Couchbase");
  }

  Future<DashboardStats?> get() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final doc = await collection.document(_docId);
    final stats = doc?.dictionary('stats')?.toPlainMap();
    if (stats == null) return null;
    return DashboardStats.fromMap(Map<String, dynamic>.from(stats));
  }
}
