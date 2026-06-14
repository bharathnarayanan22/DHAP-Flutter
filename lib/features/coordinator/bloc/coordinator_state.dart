import 'package:dhap_flutter_project/data/model/application_model.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:equatable/equatable.dart';

abstract class CoordinatorState extends Equatable {
  const CoordinatorState();

  @override
  List<Object?> get props => [];
}

class CoordinatorInitial extends CoordinatorState {}

class CoordinatorLoading extends CoordinatorState {}

class CoordinatorSuccess extends CoordinatorState {
  final String message;
  final List<Task> tasks;
  final bool hasMore;
  final bool isLoadingMore;
  const CoordinatorSuccess({
    required this.message,
    required this.tasks,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [message, tasks, hasMore, isLoadingMore];
}

class CoordinatorFailure extends CoordinatorState {
  final String error;

  const CoordinatorFailure({required this.error});

  @override
  List<Object?> get props => [error];
}

class UserSuccess extends CoordinatorState {
  final String message;
  final List<User> users;
  final bool hasMore;
  final bool isLoadingMore;
  const UserSuccess({
    required this.message,
    required this.users,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [message, users, hasMore, isLoadingMore];
}

class UserFailure extends CoordinatorState {
  final String error;
  const UserFailure({required this.error});
}

class RequestSuccess extends CoordinatorState {
  final String message;
  const RequestSuccess({required this.message});
}

class RequestFailure extends CoordinatorState {
  final String error;
  const RequestFailure({required this.error});
}

class ResourceSuccess extends CoordinatorState {
  final String message;
  final List<ResourceModel> resources;
  final bool hasMore;
  final bool isLoadingMore;
  const ResourceSuccess({
    required this.message,
    required this.resources,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [message, resources, hasMore, isLoadingMore];
}

class ResourceFailure extends CoordinatorState {
  final String error;
  const ResourceFailure({required this.error});
}

class FetchRequestSuccess extends CoordinatorState {
  final String msg;
  final List<Request> requests;
  const FetchRequestSuccess({required this.msg, required this.requests});
}

class FetchRequestFailure extends CoordinatorState {
  final String error;
  const FetchRequestFailure({required this.error});
}

class FetchResponseSuccess extends CoordinatorState {
  final String msg;
  final List<ResponseModel> responses;
  const FetchResponseSuccess({required this.msg, required this.responses});
}

class FetchRequestResponseSuccess extends CoordinatorState {
  final String message;
  final List<Request> requests;
  final List<ResponseModel> responses;
  const FetchRequestResponseSuccess({required this.message, required this.requests, required this.responses});
}

class FetchApplicationWithUserSuccess extends CoordinatorState {
  final List<CoordinatorApplication> applications;
  final List<User> users;
  final String message;

  const FetchApplicationWithUserSuccess({
    required this.applications,
    required this.users,
    required this.message,
  });
}
