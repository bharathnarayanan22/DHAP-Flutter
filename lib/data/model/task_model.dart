import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Proof {
  final String message;
  final List<String> mediaPaths;

  Proof({required this.message, this.mediaPaths = const []});

  factory Proof.fromJson(Map<String, dynamic> json) => Proof(
        message: (json['message'] ?? '') as String,
        mediaPaths: List<String>.from(json['mediaPaths'] ?? []),
      );

  Map<String, dynamic> toJson() => {
        'message': message,
        'mediaPaths': mediaPaths,
      };
}

class Task {
  final String id;
  final String title;
  final String description;
  final int volunteer;
  int volunteersAccepted;
  final String startAddress;
  final String endAddress;
  final LatLng startLocation;
  final LatLng endLocation;
  String status;
  List<Proof> proofs;
  List<String> assignedUserIds;

  /// True for documents created offline that are still waiting in the outbox.
  bool pendingSync;

  Task({
    String? id,
    required this.title,
    required this.description,
    required this.volunteer,
    this.volunteersAccepted = 0,
    required this.startAddress,
    required this.endAddress,
    required this.startLocation,
    required this.endLocation,
    this.status = "Pending",
    this.proofs = const [],
    List<String>? assignedUserIds,
    this.pendingSync = false,
  })  : id = id ?? uuid.v4(),
        assignedUserIds = assignedUserIds ?? [];

  /// Maps the backend `TaskResponse` (SCREAMING status, `{latitude,longitude}`
  /// locations) onto the app's local representation.
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: (json['id'] ?? '') as String,
        title: (json['title'] ?? '') as String,
        description: (json['description'] ?? '') as String,
        volunteer: (json['volunteer'] ?? 0) as int,
        volunteersAccepted: (json['volunteersAccepted'] ?? 0) as int,
        startAddress: (json['startAddress'] ?? '') as String,
        endAddress: (json['endAddress'] ?? '') as String,
        startLocation: latLngFromJson(
            (json['startLocation'] as Map<String, dynamic>?) ?? const {}),
        endLocation: latLngFromJson(
            (json['endLocation'] as Map<String, dynamic>?) ?? const {}),
        status: taskStatusFromApi((json['status'] ?? 'PENDING') as String),
        proofs: (json['proofs'] as List<dynamic>? ?? [])
            .map((e) => Proof.fromJson(e as Map<String, dynamic>))
            .toList(),
        assignedUserIds: List<String>.from(json['assignedUserIds'] ?? []),
      );

  /// Body for `POST /tasks` — the create contract has no status/proofs.
  Map<String, dynamic> toCreateJson() => {
        'title': title,
        'description': description,
        'volunteer': volunteer,
        'startAddress': startAddress,
        'endAddress': endAddress,
        'startLocation': latLngToJson(startLocation),
        'endLocation': latLngToJson(endLocation),
      };

  /// Body for `PATCH /tasks/{id}` — status change and/or proof submission.
  Map<String, dynamic> toPatchJson() => {
        'status': taskStatusToApi(status),
        'proofs': proofs.map((p) => p.toJson()).toList(),
      };
}
