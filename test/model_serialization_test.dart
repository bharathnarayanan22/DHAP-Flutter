import 'package:dhap_flutter_project/data/model/application_model.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('Task', () {
    test('fromJson maps the backend TaskResponse contract', () {
      final task = Task.fromJson({
        'id': 'a1b2',
        'title': 'Deliver food packets',
        'description': 'Pick up 50 packets',
        'volunteer': 3,
        'volunteersAccepted': 1,
        'startAddress': 'Depot',
        'endAddress': 'Shelter',
        'startLocation': {'latitude': 13.0827, 'longitude': 80.2707},
        'endLocation': {'latitude': 13.05, 'longitude': 80.2121},
        'status': 'IN_VERIFICATION',
        'assignedUserIds': ['u1'],
        'proofs': [
          {
            'message': 'Delivered',
            'mediaPaths': ['http://localhost:8080/files/2026/06/x.jpg'],
          },
        ],
      });

      expect(task.id, 'a1b2');
      expect(task.status, 'In Verification');
      expect(task.startLocation, const LatLng(13.0827, 80.2707));
      expect(task.assignedUserIds, ['u1']);
      expect(task.proofs.single.mediaPaths.single,
          'http://localhost:8080/files/2026/06/x.jpg');
      expect(task.pendingSync, isFalse);
    });

    test('toCreateJson emits the POST /tasks contract (no status/proofs)', () {
      final task = Task(
        title: 'T',
        description: 'D',
        volunteer: 2,
        startAddress: 'A',
        endAddress: 'B',
        startLocation: const LatLng(1, 2),
        endLocation: const LatLng(3, 4),
      );
      final json = task.toCreateJson();

      expect(json['volunteer'], 2);
      expect(json['startLocation'], {'latitude': 1.0, 'longitude': 2.0});
      expect(json.containsKey('status'), isFalse);
      expect(json.containsKey('proofs'), isFalse);
    });

    test('toPatchJson converts status to the API enum', () {
      final task = Task(
        title: 'T',
        description: 'D',
        volunteer: 1,
        startAddress: 'A',
        endAddress: 'B',
        startLocation: const LatLng(0, 0),
        endLocation: const LatLng(0, 0),
        status: 'In Verification',
      );
      expect(task.toPatchJson()['status'], 'IN_VERIFICATION');
    });
  });

  group('User', () {
    test('fromJson maps UserResponse (no password/taskIds from server)', () {
      final user = User.fromJson({
        'id': 'u1',
        'name': 'Bharath',
        'email': 'b@x.com',
        'mobile': '9',
        'addressLine': 'a',
        'city': 'c',
        'country': 'in',
        'pincode': 'p',
        'role': 'COORDINATOR',
        'inTask': true,
        'isCoordinator': true,
        'isSubmitted': false,
      });

      expect(user.id, 'u1');
      expect(user.role, 'Coordinator');
      expect(user.inTask, isTrue);
      expect(user.password, isEmpty);
      expect(user.taskIds, isEmpty);
    });
  });

  group('ResourceModel', () {
    test('round-trips create body and parses donorId', () {
      final resource = ResourceModel.fromJson({
        'id': 'r1',
        'resource': 'Rice bags',
        'quantity': 25,
        'address': 'Warehouse',
        'location': {'latitude': 13.0067, 'longitude': 80.2206},
        'donorId': 'u9',
        'donorName': 'Bharath',
        'resourceType': 'FOOD',
      });

      expect(resource.donorId, 'u9');
      expect(resource.resourceType, 'Food');
      expect(resource.toCreateJson()['resourceType'], 'FOOD');
      expect(resource.toCreateJson().containsKey('donorId'), isFalse);
    });
  });

  group('Request', () {
    test('parses quantityPledged and maps status', () {
      final request = Request.fromJson({
        'id': 'q1',
        'resource': 'Blankets',
        'quantity': 100,
        'description': 'camp',
        'address': 'Velachery',
        'location': {'latitude': 12.98, 'longitude': 80.21},
        'status': 'ACCEPTED',
        'quantityPledged': 100,
      });

      expect(request.status, 'Accepted');
      expect(request.quantityPledged, 100);
    });
  });

  group('ResponseModel', () {
    test('parses responderId/address and emits the pledge body', () {
      final response = ResponseModel.fromJson({
        'id': 's1',
        'requestId': 'q1',
        'responderId': 'u9',
        'responderName': 'Bharath',
        'message': '40 blankets',
        'quantityProvided': 40,
        'address': 'North Street',
        'location': {'latitude': 13.04, 'longitude': 80.23},
        'taskAssigned': false,
      });

      expect(response.responderId, 'u9');
      expect(response.address, 'North Street');
      final body = response.toCreateJson();
      expect(body['requestId'], 'q1');
      expect(body.containsKey('responderId'), isFalse);
    });
  });

  group('CoordinatorApplication', () {
    test('maps SCREAMING status to local lowercase + parses userId', () {
      final application = CoordinatorApplication.fromJson({
        'id': 'i1',
        'userId': 'u1',
        'email': 'b@x.com',
        'message': 'experience',
        'status': 'PENDING',
        'submittedAt': '2026-06-06T18:30:00',
      });

      expect(application.status, 'pending');
      expect(application.userId, 'u1');
      expect(application.submittedAt.year, 2026);
      expect(application.toCreateJson(), {'message': 'experience'});
    });
  });
}
