import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/repository/application_repository.dart';
import 'package:dhap_flutter_project/data/repository/response_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repository/task_repository.dart';
import '../../../data/repository/user_repository.dart';
import '../../../data/repository/resource_repository.dart';
import '../../../data/repository/request_repository.dart';
import '../../../data/model/task_model.dart';

import '../../../data/model/resource_model.dart';
import '../../../data/model/user_model.dart';
import 'coordinator_event.dart';
import 'coordinator_state.dart';

const int _pageSize = 25;

final TaskRepository _taskRepository = TaskRepository();
final UserRepository _userRepository = UserRepository();
final RequestRepository _requestRepository = RequestRepository();
final ResourceRepository _resourceRepository = ResourceRepository();
final ResponseRepository _responseRepository = ResponseRepository();
final ApplicationRepository _applicationRepository = ApplicationRepository();

class CoordinatorBloc extends Bloc<CoordinatorEvent, CoordinatorState> {
  // Infinite-scroll pagination state for the three list screens.
  final List<Task> _tasks = [];
  int _taskPage = 0;
  bool _taskHasMore = true;
  bool _taskLoading = false;

  final List<ResourceModel> _resources = [];
  int _resourcePage = 0;
  bool _resourceHasMore = true;
  bool _resourceLoading = false;

  final List<User> _users = [];
  int _userPage = 0;
  bool _userHasMore = true;
  bool _userLoading = false;

  CoordinatorBloc() : super(CoordinatorInitial()) {
    on<CreateTaskEvent1>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        final task = Task(
          title: event.title,
          description: event.description,
          volunteer: event.volunteer,
          startAddress: event.startAddress,
          endAddress: event.endAddress,
          startLocation: event.startLocation,
          endLocation: event.endLocation,
        );

        debugPrint('${task.title}, ${task.description}, ${task.volunteer}, ${task.startAddress}, ${task.endAddress}, ${task.startLocation}, ${task.endLocation}');

        if (task.title.isEmpty ||
            task.description.isEmpty ||
            task.volunteer == 0 ||
            task.startAddress.isEmpty ||
            task.endAddress.isEmpty) {
          emit(const CoordinatorFailure(error: 'All fields are required'));
          debugPrint('All fields are required');
          return;
        } else {
          await _taskRepository.addTask(task);
          debugPrint('Task created successfully');
          emit(
            CoordinatorSuccess(
              message: 'Task created successfully',
              tasks: await _taskRepository.getAllTasks(),
            ),
          );
        }
      } on ApiException catch (e) {
        emit(CoordinatorFailure(error: e.message));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    // on<FetchTasksEvent>((event, emit) async {
    //   emit(CoordinatorLoading());
    //   try {
    //     final tasks = await _taskRepository.getAllTasks();
    //     debugPrint("Fetched tasks: $tasks");
    //     emit(
    //       CoordinatorSuccess(
    //         message: 'Tasks fetched successfully',
    //         tasks: tasks,
    //       ),
    //     );
    //   } catch (e) {
    //     emit(CoordinatorFailure(error: e.toString()));
    //   }
    // });

    // Loads the first page (resets pagination). Infinite scroll then appends
    // via LoadMoreTasksEvent. (Replaces the old watch-all-tasks stream, which
    // is incompatible with paging — the list refreshes on re-entry / refresh.)
    on<FetchTasksEvent>((event, emit) async {
      emit(CoordinatorLoading());
      _tasks.clear();
      _taskPage = 0;
      _taskHasMore = true;
      try {
        final result = await _taskRepository.fetchTasksPage(
            page: 0, size: _pageSize);
        _tasks.addAll(result.content);
        _taskHasMore = !result.isLast;
        emit(CoordinatorSuccess(
          message: 'Tasks loaded',
          tasks: List.of(_tasks),
          hasMore: _taskHasMore,
        ));
      } on OfflineException {
        // Offline: serve whatever is cached locally; no further paging.
        _tasks.addAll(await _taskRepository.getAllTasks());
        _taskHasMore = false;
        emit(CoordinatorSuccess(
          message: 'Showing cached tasks',
          tasks: List.of(_tasks),
          hasMore: false,
        ));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<LoadMoreTasksEvent>((event, emit) async {
      if (_taskLoading || !_taskHasMore) return;
      _taskLoading = true;
      emit(CoordinatorSuccess(
          message: 'Loading more',
          tasks: List.of(_tasks),
          hasMore: _taskHasMore,
          isLoadingMore: true));
      try {
        final result = await _taskRepository.fetchTasksPage(
            page: _taskPage + 1, size: _pageSize);
        _taskPage += 1;
        _tasks.addAll(result.content);
        _taskHasMore = !result.isLast;
      } on OfflineException {
        _taskHasMore = false;
      } catch (_) {
        // Keep what we have; stop the spinner. A later scroll can retry.
      } finally {
        _taskLoading = false;
      }
      emit(CoordinatorSuccess(
          message: 'Tasks page ${_taskPage + 1}',
          tasks: List.of(_tasks),
          hasMore: _taskHasMore,
          isLoadingMore: false));
    });


    on<DeleteTaskEvent>((event, emit) async {
      try {
        await _taskRepository.deleteTask(event.taskId);
        // Drop it from the paginated list so the view stays consistent with
        // the load-more state (no full-list reload that would desync paging).
        _tasks.removeWhere((t) => t.id == event.taskId);
        emit(CoordinatorSuccess(
          message: 'Task deleted successfully',
          tasks: List.of(_tasks),
          hasMore: _taskHasMore,
        ));
      } on ApiException catch (e) {
        emit(CoordinatorFailure(error: e.message));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<UpdateTaskEvent>((event, emit) async {
      try {
        await _taskRepository.updateTask(event.updatedTask);
        // Replace in place within the paginated list.
        final i = _tasks.indexWhere((t) => t.id == event.updatedTask.id);
        if (i >= 0) {
          _tasks[i] = event.updatedTask;
        }
        emit(CoordinatorSuccess(
          message: 'Task updated Successfully',
          tasks: List.of(_tasks),
          hasMore: _taskHasMore,
        ));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<FetchUsersEvent>((event, emit) async {
      emit(CoordinatorLoading());
      _users.clear();
      _userPage = 0;
      _userHasMore = true;
      try {
        final result = await _userRepository.fetchUsersPage(
            page: 0, size: _pageSize);
        _users.addAll(result.content);
        _userHasMore = !result.isLast;
        emit(UserSuccess(
          message: 'Users fetched successfully',
          users: List.of(_users),
          hasMore: _userHasMore,
        ));
      } on OfflineException {
        _users.addAll(await _userRepository.getAllUsers());
        _userHasMore = false;
        emit(UserSuccess(
          message: 'Showing cached users',
          users: List.of(_users),
          hasMore: false,
        ));
      } catch (e) {
        emit(UserFailure(error: e.toString()));
      }
    });

    on<LoadMoreUsersEvent>((event, emit) async {
      if (_userLoading || !_userHasMore) return;
      _userLoading = true;
      emit(UserSuccess(
          message: 'Loading more',
          users: List.of(_users),
          hasMore: _userHasMore,
          isLoadingMore: true));
      try {
        final result = await _userRepository.fetchUsersPage(
            page: _userPage + 1, size: _pageSize);
        _userPage += 1;
        _users.addAll(result.content);
        _userHasMore = !result.isLast;
      } on OfflineException {
        _userHasMore = false;
      } catch (_) {
        // Keep current list; stop spinner.
      } finally {
        _userLoading = false;
      }
      emit(UserSuccess(
          message: 'Users page ${_userPage + 1}',
          users: List.of(_users),
          hasMore: _userHasMore,
          isLoadingMore: false));
    });

    on<CreateResourceRequestEvent>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        final request = Request(
          resource: event.resource,
          quantity: event.quantity,
          description: event.description,
          address: event.address,
          location: event.location,
        );
        if (request.resource.isEmpty ||
            request.quantity == 0 ||
            request.description.isEmpty ||
            request.address.isEmpty ) {
          emit(const CoordinatorFailure(error: 'All fields are required'));
          return;
        } else {
          // Safe write: server when online, outbox offline.
          await _requestRepository.addRequest(request);
          debugPrint('Request created successfully');
          emit(
            const RequestSuccess(
              message: 'Request created successfully',
            ),
          );
        }
      } on ApiException catch (e) {
        emit(CoordinatorFailure(error: e.message));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<FetchResourcesEvent>((event, emit) async {
      emit(CoordinatorLoading());
      _resources.clear();
      _resourcePage = 0;
      _resourceHasMore = true;
      try {
        final result = await _resourceRepository.fetchResourcesPage(
            page: 0, size: _pageSize);
        _resources.addAll(result.content);
        _resourceHasMore = !result.isLast;
        emit(ResourceSuccess(
          message: 'Resources fetched successfully',
          resources: List.of(_resources),
          hasMore: _resourceHasMore,
        ));
      } on OfflineException {
        _resources.addAll(await _resourceRepository.getAllResources());
        _resourceHasMore = false;
        emit(ResourceSuccess(
          message: 'Showing cached resources',
          resources: List.of(_resources),
          hasMore: false,
        ));
      } catch (e) {
        emit(ResourceFailure(error: e.toString()));
      }
    });

    on<LoadMoreResourcesEvent>((event, emit) async {
      if (_resourceLoading || !_resourceHasMore) return;
      _resourceLoading = true;
      emit(ResourceSuccess(
          message: 'Loading more',
          resources: List.of(_resources),
          hasMore: _resourceHasMore,
          isLoadingMore: true));
      try {
        final result = await _resourceRepository.fetchResourcesPage(
            page: _resourcePage + 1, size: _pageSize);
        _resourcePage += 1;
        _resources.addAll(result.content);
        _resourceHasMore = !result.isLast;
      } on OfflineException {
        _resourceHasMore = false;
      } catch (_) {
        // Keep current list; stop spinner.
      } finally {
        _resourceLoading = false;
      }
      emit(ResourceSuccess(
          message: 'Resources page ${_resourcePage + 1}',
          resources: List.of(_resources),
          hasMore: _resourceHasMore,
          isLoadingMore: false));
    });

    on<AddResourceEvent>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        final resource = ResourceModel(
          resource: event.resource,
          quantity: event.quantity,
          address: event.address,
          location: event.location,
          donorName: 'Tester',
          resourceType: 'Test',
        );
        if (resource.resource.isEmpty ||
            resource.quantity == 0 ||
            resource.address.isEmpty) {
          emit(const CoordinatorFailure(error: 'All fields are required'));
          return;
        } else {
          await _resourceRepository.addResource(resource);
          emit(
            ResourceSuccess(
              message: 'Resource created successfully',
              resources: await _resourceRepository.getAllResources(),
            ),
          );
        }
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<FetchRequestsAndResponsesEvent>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        await _requestRepository.fetchRequests();
        await _responseRepository.fetchResponses();
        final allRequests = await _requestRepository.getAllRequests();
        final allResponses = await _responseRepository.getAllResponses();
        debugPrint('Responses: $allResponses');


        // if (allRequests.isEmpty) {
        //   emit(const FetchRequestFailure(error: "No Requests found"));
        // } else {
          emit(
            FetchRequestResponseSuccess(
              message: "Fetched requests and responses successfully",
              requests: allRequests,
              responses: allResponses
            ),
          );
       // }
      } catch (e) {
        emit(FetchRequestFailure(error: e.toString()));
      }
    });

    on<MarkResponseTaskAssignedEvent>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        // Contention-sensitive → online-only PATCH.
        await _responseRepository.assignTaskFromResponse(event.responseId);
        final allRequests = await _requestRepository.getAllRequests();
        final allResponses = await _responseRepository.getAllResponses();
        emit(
          FetchRequestResponseSuccess(
              message: "Fetched requests and responses successfully",
              requests: allRequests,
              responses: allResponses
          ),
        );
      } on ApiException catch (e) {
        emit(CoordinatorFailure(error: e.message));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<FetchVerificationTasksEvent>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        await _taskRepository.fetchTasks(status: 'In Verification');
        final tasks = await _taskRepository.getAllTasks();
        final verifiedTasks = tasks
            .where(
              (task) => task.status == 'In Verification',
        )
            .toList();
        emit(
          CoordinatorSuccess(
            message: 'Tasks fetched successfully',
            tasks: verifiedTasks,
          ),
        );
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });


    on<MarkTaskCompletedEvent>((event, emit) async {
      try {
        // Server approves completion and clears inTask for assigned
        // volunteers; contention-sensitive → online-only.
        await _taskRepository.completeTask(event.taskId);

        final tasks = await _taskRepository.getAllTasks();
        final updatedVerificationTasks =
        tasks.where((task) => task.status == 'In Verification').toList();

        emit(CoordinatorSuccess(
          message: 'Task marked as completed successfully',
          tasks: updatedVerificationTasks,
        ));
      } on ApiException catch (e) {
        emit(CoordinatorFailure(error: e.message));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<FetchApplicationsWithUsers>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        await _applicationRepository.fetchApplications();
        await _userRepository.fetchUsers();
        final applications = await _applicationRepository.getAllApplications();
        final users = await _userRepository.getAllUsers();

        emit(
          FetchApplicationWithUserSuccess(
            message: "Applications and users fetched successfully",
            applications: applications,
            users: users,
          ),
        );
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<AcceptApplication>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        // Contention-sensitive → online-only PATCH; server promotes the
        // applicant to COORDINATOR.
        await _applicationRepository.acceptApplication(event.applicationId);
        await _userRepository.fetchUsers();
        final applications = await _applicationRepository.getAllApplications();
        final users = await _userRepository.getAllUsers();
        emit(
          FetchApplicationWithUserSuccess(
            message: "Application accepted successfully",
            applications: applications,
            users: users,
          ),
        );
      } on ApiException catch (e) {
        emit(CoordinatorFailure(error: e.message));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

    on<RejectApplication>((event, emit) async {
      emit(CoordinatorLoading());
      try {
        // Contention-sensitive → online-only PATCH; the applicant's
        // isSubmitted resets server-side so they can re-apply.
        await _applicationRepository.rejectApplication(event.applicationId);
        final applications = await _applicationRepository.getAllApplications();
        final users = await _userRepository.getAllUsers();
        emit(
          FetchApplicationWithUserSuccess(
            message: "Application rejected successfully",
            applications: applications,
            users: users,
          ),
        );
      } on ApiException catch (e) {
        emit(CoordinatorFailure(error: e.message));
      } catch (e) {
        emit(CoordinatorFailure(error: e.toString()));
      }
    });

  }
}
