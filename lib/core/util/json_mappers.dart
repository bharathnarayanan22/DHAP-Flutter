import 'package:latlong2/latlong.dart';

/// The ONE place for all API-boundary conversions.
///
/// The backend speaks SCREAMING_CASE enums and `{latitude, longitude}`
/// objects; the app's UI compares Title-Case status strings (and lowercase
/// application statuses) in dozens of widgets, and Couchbase stores locations
/// as `"lat,lng"` strings. Converting here — and only here — means neither
/// side needs to change.

// ---------------------------------------------------------------------------
// LatLng
// ---------------------------------------------------------------------------

LatLng latLngFromJson(Map<String, dynamic> json) => LatLng(
      (json['latitude'] as num?)?.toDouble() ?? 0,
      (json['longitude'] as num?)?.toDouble() ?? 0,
    );

Map<String, double> latLngToJson(LatLng point) => {
      'latitude': point.latitude,
      'longitude': point.longitude,
    };

// ---------------------------------------------------------------------------
// Generic two-way string mapping with passthrough on unknown values
// ---------------------------------------------------------------------------

String _fromApi(Map<String, String> table, String api) =>
    table[api.toUpperCase()] ?? _titleCase(api);

String _toApi(Map<String, String> table, String local) {
  for (final entry in table.entries) {
    if (entry.value.toLowerCase() == local.toLowerCase()) return entry.key;
  }
  return local.toUpperCase();
}

String _titleCase(String value) {
  if (value.isEmpty) return value;
  return value
      .split('_')
      .map((w) => w.isEmpty
          ? w
          : w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');
}

// ---------------------------------------------------------------------------
// Task status: PENDING | IN_PROGRESS | IN_VERIFICATION | COMPLETED
// UI compares 'Pending' / 'In Progress' / 'In Verification' / 'Completed'.
// ---------------------------------------------------------------------------

const Map<String, String> _taskStatus = {
  'PENDING': 'Pending',
  'IN_PROGRESS': 'In Progress',
  'IN_VERIFICATION': 'In Verification',
  'COMPLETED': 'Completed',
};

String taskStatusFromApi(String api) => _fromApi(_taskStatus, api);

String taskStatusToApi(String local) => _toApi(_taskStatus, local);

// ---------------------------------------------------------------------------
// Request status: PENDING | ACCEPTED  (UI's 'Responded' chip is UI-local,
// not a backend status — never mapped.)
// ---------------------------------------------------------------------------

const Map<String, String> _requestStatus = {
  'PENDING': 'Pending',
  'ACCEPTED': 'Accepted',
};

String requestStatusFromApi(String api) => _fromApi(_requestStatus, api);

String requestStatusToApi(String local) => _toApi(_requestStatus, local);

// ---------------------------------------------------------------------------
// Application status: server PENDING|ACCEPTED|REJECTED <-> local lowercase
// ('pending'/'accepted'/'rejected' — co_application_page compares lowercase).
// ---------------------------------------------------------------------------

const Map<String, String> _applicationStatus = {
  'PENDING': 'pending',
  'ACCEPTED': 'accepted',
  'REJECTED': 'rejected',
};

String applicationStatusFromApi(String api) =>
    _applicationStatus[api.toUpperCase()] ?? api.toLowerCase();

String applicationStatusToApi(String local) =>
    _toApi(_applicationStatus, local);

// ---------------------------------------------------------------------------
// Role: VOLUNTEER | DONOR | COORDINATOR <-> 'Volunteer'/'Donor'/'Coordinator'
// ---------------------------------------------------------------------------

const Map<String, String> _role = {
  'VOLUNTEER': 'Volunteer',
  'DONOR': 'Donor',
  'COORDINATOR': 'Coordinator',
};

String roleFromApi(String api) => _fromApi(_role, api);

String roleToApi(String local) => _toApi(_role, local);

// ---------------------------------------------------------------------------
// Resource type: FOOD | WATER | MEDICINE | SHELTER | CLOTHING | OTHER
// Unknown local values normalize to OTHER on the way out (the donor form has
// historically allowed free text).
// ---------------------------------------------------------------------------

const Map<String, String> _resourceType = {
  'FOOD': 'Food',
  'MEDICINE': 'Medicine',
  'CLOTHING': 'Clothing',
  'SHELTER': 'Shelter',
  'WATER': 'Water',
  'OTHER': 'Other',
};

String resourceTypeFromApi(String api) => _fromApi(_resourceType, api);

String resourceTypeToApi(String local) {
  for (final entry in _resourceType.entries) {
    if (entry.value.toLowerCase() == local.toLowerCase() ||
        entry.key == local.toUpperCase()) {
      return entry.key;
    }
  }
  return 'OTHER';
}
