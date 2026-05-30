import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:equatable/equatable.dart';

abstract class VolunteerState extends Equatable {
  const VolunteerState();
  @override
  List<Object?> get props => [];
}

class VolunteerInitial extends VolunteerState {}

class VolunteerLoading extends VolunteerState {}

class VolunteerSuccess extends VolunteerState {
  final String message;
  final List<Task> tasks;
  //final User user;
  const VolunteerSuccess({required this.message, required this.tasks});
}

class VolunteerFailure extends VolunteerState {
  final String error;
  const VolunteerFailure({required this.error});
}

class AcceptSuccess extends VolunteerState {
  final String message;
  final User user;
  const AcceptSuccess({required this.message, required this.user});
}

class SubmissionSuccess extends VolunteerState {
  final String message;
  final List<Task> tasks;
  const SubmissionSuccess({required this.message, required this.tasks});
}