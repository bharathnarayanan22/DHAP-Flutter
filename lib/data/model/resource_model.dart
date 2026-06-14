import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();
class ResourceModel {
 // static int _counter = 300;
  final String id;
  final String resource;
  final int quantity;
  final String address;
  final LatLng location;
  final String donorName;
  final String resourceType;

  /// Server id of the donating user (from JWT on the backend).
  final String donorId;

  /// True for donations created offline that are still waiting in the outbox.
  bool pendingSync;

  ResourceModel({
    String? id,
    required this.resource,
    required this.quantity,
    required this.address,
    required this.location,
    required this.donorName,
    required this.resourceType,
    this.donorId = '',
    this.pendingSync = false,
  }) : id = id ?? uuid.v4();

  /// Maps the backend `ResourceResponse` onto the local representation.
  factory ResourceModel.fromJson(Map<String, dynamic> json) => ResourceModel(
        id: (json['id'] ?? '') as String,
        resource: (json['resource'] ?? '') as String,
        quantity: (json['quantity'] ?? 0) as int,
        address: (json['address'] ?? '') as String,
        location: latLngFromJson(
            (json['location'] as Map<String, dynamic>?) ?? const {}),
        donorName: (json['donorName'] ?? '') as String,
        resourceType:
            resourceTypeFromApi((json['resourceType'] ?? 'OTHER') as String),
        donorId: (json['donorId'] ?? '') as String,
      );

  /// Body for `POST /resources` — donor identity comes from the JWT.
  Map<String, dynamic> toCreateJson() => {
        'resource': resource,
        'quantity': quantity,
        'address': address,
        'location': latLngToJson(location),
        'resourceType': resourceTypeToApi(resourceType),
      };
}
