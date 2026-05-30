import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Proof {
  final String message;
  final List<String> mediaPaths;

  Proof({required this.message, this.mediaPaths = const []});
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
  }) : id = id ?? uuid.v4();
}
