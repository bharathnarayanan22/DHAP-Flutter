import 'package:dhap_flutter_project/data/model/dashboard_stats.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:equatable/equatable.dart';

abstract class CommonState extends Equatable {
  const CommonState();

  @override
  List<Object?> get props => [];
}

class CommonInitial extends CommonState {}

class CommonLoading extends CommonState {}

class CommonSuccess extends CommonState {
  final String message;
  final List<User> user;
  const CommonSuccess({required this.message, required this.user});
}

class CommonFailure extends CommonState {
  final String error;
  const CommonFailure({required this.error});
}

class LogoutSuccess extends CommonState {
  final String message;
  const LogoutSuccess({required this.message});
}

class SwitchRoleSuccess extends CommonState {
  final String message;
  final String newRole;
  const SwitchRoleSuccess({required this.message, required this.newRole});
}

class FetchDataSuccess extends CommonState {
  final String message;
  final List<User> users;
  final List<Task> tasks;
  final List<ResourceModel> resources;
  final List<Request> requests;
  final List<ResponseModel> responses;

  /// Aggregated counts from `GET /dashboard/stats` (cached offline). Null until
  /// the first stats load — widgets fall back to counting the lists above.
  final DashboardStats? stats;

  const FetchDataSuccess({
    required this.message,
    required this.users,
    required this.tasks,
    required this.resources,
    required this.requests,
    required this.responses,
    this.stats,
  });

  @override
  List<Object?> get props =>
      [message, users, tasks, resources, requests, responses, stats];
}

class BecomeCoSuccess extends CommonState {
  final String message;
  const BecomeCoSuccess({required this.message});
}

class TaskCreationSuccess extends CommonState {
  final String message;

  const TaskCreationSuccess({required this.message});
}

class RequestSuccess extends CommonState {
  final String message;

  const RequestSuccess({required this.message});
}

class FetchNewsLoading extends CommonState {}

class FetchNewsSuccess extends CommonState {
  final List<dynamic> newsList;
  const FetchNewsSuccess(this.newsList);
}


