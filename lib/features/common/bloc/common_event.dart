import 'package:latlong2/latlong.dart';

abstract class CommonEvent {}

class FetchUserData extends CommonEvent {}

class LogoutSubmitted extends CommonEvent {}

class SwitchRoleSubmitted extends CommonEvent {
  final String email;
  final String newRole;
  SwitchRoleSubmitted({required this.email, required this.newRole});
}

class FetchDataEvent extends CommonEvent {}

/// On-demand server pull (e.g. pull-to-refresh, app resume). Runs only the
/// `fetch*()` pulls and relies on the live watch stream set up by
/// [FetchDataEvent] to push the refreshed data to the UI — so it must not
/// start its own watch subscription.
class RefreshDataEvent extends CommonEvent {}

class BecomeCoSubmitted extends CommonEvent {
  final String message;
  final String email;
  BecomeCoSubmitted({required this.message, required this.email});
}

class CreateTaskEvent extends CommonEvent {
  final String title;
  final String description;
  final int volunteer;
  final String startAddress;
  final String endAddress;
  final LatLng startLocation;
  final LatLng endLocation;

  CreateTaskEvent({
    required this.title,
    required this.description,
    required this.volunteer,
    required this.startAddress,
    required this.endAddress,
    required this.startLocation,
    required this.endLocation,
  });
}

class CreateResourceRequestEvent extends CommonEvent {
  final String resource;
  final int quantity;
  final String description;
  final String address;
  final LatLng location;

  CreateResourceRequestEvent({
    required this.resource,
    required this.quantity,
    required this.description,
    required this.address,
    required this.location,
  });
}

class FetchNewsEvent extends CommonEvent {}
