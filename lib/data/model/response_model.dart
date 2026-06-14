import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class ResponseModel {
 // static int _counter = 500;
  final String id;
  final String requestId;
  final String responderName;
  final String message;
  final int quantityProvided;
  final String address;
  final LatLng location;
  bool taskAssigned;

  /// Server id of the pledging donor (from JWT on the backend).
  final String responderId;
  //final DateTime timestamp;

  ResponseModel({
    String? id,
    required this.requestId,
    required this.responderName,
    required this.message,
    required this.quantityProvided,
    required this.address,
    required this.location,
    this.taskAssigned = false,
    this.responderId = '',
    //DateTime? timestamp,
  })  : id = id ?? uuid.v4();

  /// Maps the backend `ResponseResponse` onto the local representation.
  factory ResponseModel.fromJson(Map<String, dynamic> json) => ResponseModel(
        id: (json['id'] ?? '') as String,
        requestId: (json['requestId'] ?? '') as String,
        responderName: (json['responderName'] ?? '') as String,
        message: (json['message'] ?? '') as String,
        quantityProvided: (json['quantityProvided'] ?? 0) as int,
        address: (json['address'] ?? '') as String,
        location: latLngFromJson(
            (json['location'] as Map<String, dynamic>?) ?? const {}),
        taskAssigned: (json['taskAssigned'] ?? false) as bool,
        responderId: (json['responderId'] ?? '') as String,
      );

  /// Body for `POST /responses` — responder identity comes from the JWT.
  Map<String, dynamic> toCreateJson() => {
        'requestId': requestId,
        'message': message,
        'quantityProvided': quantityProvided,
        'address': address,
        'location': latLngToJson(location),
      };
}
