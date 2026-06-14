import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Request {
  //static int _counter = 400;
  final String id;
  final String resource;
  final int quantity;
  final String description;
  final String address;
  final LatLng location;
  String status;

  /// Server-computed total pledged by donors; the request auto-flips to
  /// `Accepted` when it reaches [quantity].
  int quantityPledged;

  /// Local-only legacy linkage — the server exposes
  /// `GET /requests/{id}/responses` instead.
  final List<String> responseIds;

  /// True for requests created offline that are still waiting in the outbox.
  bool pendingSync;

  Request({
    String? id,
    required this.resource,
    required this.quantity,
    required this.description,
    required this.address,
    required this.location,
    this.status = 'Pending',
    this.quantityPledged = 0,
    List<String>? responseIds,
    this.pendingSync = false,
  }) : id = id ?? uuid.v4(),
        responseIds = responseIds ?? [];

  /// Maps the backend `RequestResponse` onto the local representation.
  factory Request.fromJson(Map<String, dynamic> json) => Request(
        id: (json['id'] ?? '') as String,
        resource: (json['resource'] ?? '') as String,
        quantity: (json['quantity'] ?? 0) as int,
        description: (json['description'] ?? '') as String,
        address: (json['address'] ?? '') as String,
        location: latLngFromJson(
            (json['location'] as Map<String, dynamic>?) ?? const {}),
        status: requestStatusFromApi((json['status'] ?? 'PENDING') as String),
        quantityPledged: (json['quantityPledged'] ?? 0) as int,
      );

  /// Body for `POST /requests`.
  Map<String, dynamic> toCreateJson() => {
        'resource': resource,
        'quantity': quantity,
        'description': description,
        'address': address,
        'location': latLngToJson(location),
      };
}
