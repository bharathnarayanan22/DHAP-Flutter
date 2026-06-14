import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('task status mapping', () {
    test('API -> display produces the exact strings the UI compares', () {
      expect(taskStatusFromApi('PENDING'), 'Pending');
      expect(taskStatusFromApi('IN_PROGRESS'), 'In Progress');
      expect(taskStatusFromApi('IN_VERIFICATION'), 'In Verification');
      expect(taskStatusFromApi('COMPLETED'), 'Completed');
    });

    test('display -> API round-trips', () {
      expect(taskStatusToApi('Pending'), 'PENDING');
      expect(taskStatusToApi('In Progress'), 'IN_PROGRESS');
      expect(taskStatusToApi('In Verification'), 'IN_VERIFICATION');
      expect(taskStatusToApi('Completed'), 'COMPLETED');
    });
  });

  group('request status mapping', () {
    test('maps both directions', () {
      expect(requestStatusFromApi('PENDING'), 'Pending');
      expect(requestStatusFromApi('ACCEPTED'), 'Accepted');
      expect(requestStatusToApi('Accepted'), 'ACCEPTED');
    });
  });

  group('application status mapping', () {
    test('server SCREAMING -> local lowercase', () {
      expect(applicationStatusFromApi('PENDING'), 'pending');
      expect(applicationStatusFromApi('ACCEPTED'), 'accepted');
      expect(applicationStatusFromApi('REJECTED'), 'rejected');
    });

    test('local lowercase -> server SCREAMING', () {
      expect(applicationStatusToApi('pending'), 'PENDING');
      expect(applicationStatusToApi('rejected'), 'REJECTED');
    });
  });

  group('role mapping', () {
    test('maps both directions', () {
      expect(roleFromApi('VOLUNTEER'), 'Volunteer');
      expect(roleFromApi('DONOR'), 'Donor');
      expect(roleFromApi('COORDINATOR'), 'Coordinator');
      expect(roleToApi('Donor'), 'DONOR');
    });
  });

  group('resource type mapping', () {
    test('maps known values both directions', () {
      expect(resourceTypeFromApi('FOOD'), 'Food');
      expect(resourceTypeToApi('Medical'), 'MEDICAL');
      expect(resourceTypeToApi('WATER'), 'WATER');
    });

    test('unknown local value normalizes to OTHER', () {
      expect(resourceTypeToApi('Test'), 'OTHER');
    });
  });

  group('LatLng mapping', () {
    test('round-trips through the API object shape', () {
      const point = LatLng(13.0827, 80.2707);
      final json = latLngToJson(point);
      expect(json, {'latitude': 13.0827, 'longitude': 80.2707});
      expect(latLngFromJson(json), point);
    });

    test('tolerates missing fields', () {
      expect(latLngFromJson(const {}), const LatLng(0, 0));
    });
  });
}
