import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// One queued offline write, persisted in Couchbase (`type: 'outbox'`) and
/// replayed FIFO by the SyncService when connectivity returns.
class OutboxOp {
  /// `createTask`, `submitProof`, `donateResource`, `createRequest`,
  /// `submitApplication`, `editProfile`.
  final String op;
  final String id;
  final String entityType;

  /// Client UUID of the optimistic local doc — re-keyed to the server id
  /// after a successful replay.
  final String localId;

  /// The API-shaped request body.
  final Map<String, dynamic> payload;

  /// Op-specific data; e.g. `{'localMediaPaths': [...]}` for `submitProof`.
  final Map<String, dynamic> extra;

  final DateTime createdAt;
  final int attempts;
  final String? lastError;

  OutboxOp({
    String? id,
    required this.op,
    required this.entityType,
    required this.localId,
    required this.payload,
    this.extra = const {},
    DateTime? createdAt,
    this.attempts = 0,
    this.lastError,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  factory OutboxOp.fromMap(Map<String, dynamic> map) => OutboxOp(
        id: (map['id'] ?? '') as String,
        op: (map['op'] ?? '') as String,
        entityType: (map['entityType'] ?? '') as String,
        localId: (map['localId'] ?? '') as String,
        payload: Map<String, dynamic>.from(map['payload'] ?? {}),
        extra: Map<String, dynamic>.from(map['extra'] ?? {}),
        createdAt:
            DateTime.tryParse((map['createdAt'] ?? '') as String) ??
                DateTime.now(),
        attempts: (map['attempts'] ?? 0) as int,
        lastError: map['lastError'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'type': 'outbox',
        'id': id,
        'op': op,
        'entityType': entityType,
        'localId': localId,
        'payload': payload,
        'extra': extra,
        'createdAt': createdAt.toIso8601String(),
        'attempts': attempts,
        'lastError': lastError,
      };
}
