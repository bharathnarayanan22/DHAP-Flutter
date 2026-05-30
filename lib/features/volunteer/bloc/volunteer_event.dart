abstract class VolunteerEvent {}

class FetchPendingTasksEvent extends VolunteerEvent{}

class FetchMyTasksEvent extends VolunteerEvent{
  final List<String> taskIds;

  FetchMyTasksEvent({required this.taskIds});

}

class SubmitProofEvent extends VolunteerEvent {
  final String taskId;
  final String message;
  final List<String> files;

  SubmitProofEvent({
    required this.taskId,
    required this.message,
    required this.files,
  });
}

class AcceptTaskEvent extends VolunteerEvent {
  final String taskId;
  final String userEmail;

  AcceptTaskEvent({required this.taskId, required this.userEmail});
}


