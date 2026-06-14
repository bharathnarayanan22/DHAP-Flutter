import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:latlong2/latlong.dart';

abstract class CoordinatorEvent {}

class CreateTaskEvent1 extends CoordinatorEvent {
  final String title;
  final String description;
  final int volunteer;
  final String startAddress;
  final String endAddress;
  final LatLng startLocation;
  final LatLng endLocation;

  CreateTaskEvent1({
    required this.title,
    required this.description,
    required this.volunteer,
    required this.startAddress,
    required this.endAddress,
    required this.startLocation,
    required this.endLocation,
  });
}

class UpdateTaskEvent extends CoordinatorEvent {
  final Task updatedTask;
  UpdateTaskEvent({required this.updatedTask});
}

class FetchTasksEvent extends CoordinatorEvent {}

class DeleteTaskEvent extends CoordinatorEvent {
  final String taskId;
  DeleteTaskEvent({required this.taskId});
}

class CreateResourceRequestEvent extends CoordinatorEvent {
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

class AddResourceEvent extends CoordinatorEvent {
  final String resource;
  final int quantity;
  final String address;
  final LatLng location;

  AddResourceEvent({
    required this.resource,
    required this.quantity,
    required this.address,
    required this.location,
  });
}

class FetchUsersEvent extends CoordinatorEvent {}

class FetchResourcesEvent extends CoordinatorEvent {}

// Infinite-scroll "load next page" events for the coordinator list screens.
// The matching Fetch*Event resets to page 0.
class LoadMoreTasksEvent extends CoordinatorEvent {}

class LoadMoreResourcesEvent extends CoordinatorEvent {}

class LoadMoreUsersEvent extends CoordinatorEvent {}

// class FetchRequestsEvent extends CoordinatorEvent {}
//
// class FetchResponsesEvent extends CoordinatorEvent {}

class FetchRequestsAndResponsesEvent extends CoordinatorEvent {}

class MarkResponseTaskAssignedEvent extends CoordinatorEvent {
  final String responseId;
  MarkResponseTaskAssignedEvent(this.responseId);
}

class FetchVerificationTasksEvent extends CoordinatorEvent {}

class MarkTaskCompletedEvent extends CoordinatorEvent {
  final String taskId;
  MarkTaskCompletedEvent(this.taskId);
}

class FetchApplicationsWithUsers extends CoordinatorEvent {}

class AcceptApplication extends CoordinatorEvent {
  final String applicationId;
  AcceptApplication(this.applicationId);
}

class RejectApplication extends CoordinatorEvent {
  final String applicationId;
  RejectApplication(this.applicationId);
}