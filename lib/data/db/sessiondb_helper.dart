import 'package:cbl/cbl.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:flutter/cupertino.dart';

class SessionDbHelper {
  final _core = CouchbaseCoreHelper();

  Future<void> saveSession(
    String email,
    String role, {
    String? token,
    String? refreshToken,
    String? userId,
  }) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = MutableDocument.withId(
      'session',
      {
        'type': 'session',
        'isLoggedIn': true,
        'email': email,
        'role': role,
        'token': token,
        'refreshToken': refreshToken,
        'userId': userId,
      },
    );
    await collection.saveDocument(sessionDoc);
    debugPrint("Session saved in Couchbase: $email ($role)");
  }

  /// The role the user is actively viewing (e.g. a coordinator who chose the
  /// Participant dashboard). Persisted so the chosen view survives a restart
  /// instead of resetting to the user's stored role. Empty for sessions saved
  /// before this field existed.
  Future<String> getUserRole() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    return sessionDoc?.string('role') ?? '';
  }

  /// Updates only the active-view `role` field without rewriting the rest of
  /// the session document (preserves token/refreshToken/userId). Used when a
  /// coordinator picks a dashboard at login or switches role later.
  Future<void> updateRole(String role) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    if (sessionDoc == null) return;

    final mutable = sessionDoc.toMutable()..setString(role, key: 'role');
    await collection.saveDocument(mutable);
    debugPrint("Session role updated in Couchbase: $role");
  }

  Future<bool> isLoggedIn() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    return sessionDoc?.boolean('isLoggedIn') ?? false;
  }

  Future<String> getUserEmail() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    //if (sessionDoc == null) return null;

    final email = sessionDoc?.string('email');
    return email ?? '';

  }

  Future<String?> getToken() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    return sessionDoc?.string('token');
  }

  Future<String?> getRefreshToken() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    return sessionDoc?.string('refreshToken');
  }

  Future<String?> getUserId() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    return sessionDoc?.string('userId');
  }

  /// Replaces the token pair after a successful `/auth/refresh` without
  /// rewriting the rest of the session document.
  Future<void> updateTokens(String token, String refreshToken) async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    if (sessionDoc == null) return;

    final mutable = sessionDoc.toMutable()
      ..setString(token, key: 'token')
      ..setString(refreshToken, key: 'refreshToken');
    await collection.saveDocument(mutable);
    debugPrint("Session tokens rotated in Couchbase");
  }

  Future<void> clearSession() async {
    final db = await _core.database;
    final collection = await db.defaultCollection;

    final sessionDoc = await collection.document('session');
    if(sessionDoc != null) {
      await collection.deleteDocument(sessionDoc);
      debugPrint("Session cleared in Couchbase");
    }
  }

}
