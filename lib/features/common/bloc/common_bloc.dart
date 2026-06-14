import 'dart:async';
import 'dart:convert';

import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/db/sessiondb_helper.dart';
import 'package:dhap_flutter_project/data/remote/auth_api_service.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/data/model/dashboard_stats.dart';
import 'package:dhap_flutter_project/data/repository/application_repository.dart';
import 'package:dhap_flutter_project/data/repository/dashboard_repository.dart';
import 'package:dhap_flutter_project/data/repository/task_repository.dart';
import 'package:dhap_flutter_project/data/repository/user_repository.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repository/request_repository.dart';
import '../../../data/repository/resource_repository.dart';
import '../../../data/repository/response_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:http/http.dart' as http;

final UserRepository _userRepository = UserRepository();
final TaskRepository _taskRepository = TaskRepository();
final ResourceRepository _resourceRepository = ResourceRepository();
final RequestRepository _requestRepository = RequestRepository();
final ResponseRepository _responseRepository = ResponseRepository();
final ApplicationRepository _applicationRepository = ApplicationRepository();
final DashboardRepository _dashboardRepository = DashboardRepository();

class CommonBloc extends Bloc<CommonEvent, CommonState> {
  /// Last-known dashboard counts (from `/dashboard/stats`, cached offline).
  /// Carried into every FetchDataSuccess so the live watch keeps showing them.
  DashboardStats? _stats;

  CommonBloc() : super(CommonInitial()) {
    on<FetchUserData>((event, emit) async {
      emit(CommonLoading());
      try {
        final users = await _userRepository.getAllUsers();
        emit(CommonSuccess(message: "Users fetched successfully", user: users));
      }
      catch (e) {
        emit(CommonFailure(error: e.toString()));
      }

    });

    on<LogoutSubmitted>((event, emit) async {
      emit(CommonLoading());
      // Best-effort server-side logout (stateless backend) — the local
      // session is cleared regardless, even offline.
      await AuthApiService().logout();
      // Wipe the local DB (session + all cached data) so the next account
      // starts clean and never sees the previous user's data.
      await CouchbaseCoreHelper().clearAllData();
      emit(const LogoutSuccess(message: "Logout successful"));
    });

    on<SwitchRoleSubmitted>((event, emit) async {
      emit(CommonLoading());
      try {
        // PATCH /users/{id}/role (online-only), then mirrored locally.
        await _userRepository.updateUserRole(event.email, event.newRole);
        // Keep the persisted active view in sync so the switched role survives
        // a restart (main.dart restores the dashboard from the session role).
        // updateRole touches only the role field, preserving auth tokens.
        await SessionDbHelper().updateRole(event.newRole);
        emit(SwitchRoleSuccess(message: "Switch role successful", newRole: event.newRole));
      } on ApiException catch (e) {
        emit(CommonFailure(error: e.message));
      } catch (e) {
        emit(CommonFailure(error: e.toString()));
      }
    });

    // on<FetchDataEvent>((event, emit) async {
    //   emit(CommonLoading());
    //   try {
    //     final users = await _userRepository.getAllUsers();
    //     final tasks = await _taskRepository.getAllTasks();
    //     final resources = await _resourceRepository.getAllResources();
    //     final requests = await _requestRepository.getAllRequests();
    //     final responses = await _responseRepository.getAllResponses();
    //     debugPrint('Fetching');
    //     debugPrint('task: ${tasks.length}');
    //     emit(FetchDataSuccess(
    //       message: "Data fetched successfully",
    //       users: users,
    //       tasks: tasks,
    //       resources: resources,
    //       requests: requests,
    //       responses: responses,
    //     ));
    //   } catch (e) {
    //     emit(CommonFailure(error: e.toString()));
    //   }
    // });

    on<FetchDataEvent>((event, emit) async {
      emit(CommonLoading());

      try {
        // The dashboard only needs the aggregated counts — fetch those, NOT the
        // full task/resource/user lists (those are loaded lazily, 25 at a time,
        // on their own list pages). Only the current user's OWN tasks are
        // pulled (small) so the volunteer dashboard's "my tasks"/"done" stay
        // accurate; everything else reads from whatever is already cached.
        _stats = await _dashboardRepository.fetchStats();
        final userId = await SessionDbHelper().getUserId();
        if (userId != null && userId.isNotEmpty) {
          await _taskRepository.fetchTasks(volunteerId: userId);
          // Pull the user's own donations so the donor dashboard can count
          // resources by donorId (the server has no user.resourceIds field).
          await _resourceRepository.fetchResources(donorId: userId);
        }

        final users = await _userRepository.getAllUsers();
        final tasks = await _taskRepository.getAllTasks();
        final resources = await _resourceRepository.getAllResources();
        final requests = await _requestRepository.getAllRequests();
        final responses = await _responseRepository.getAllResponses();

        emit(FetchDataSuccess(
          message: "Initial load",
          users: users,
          tasks: tasks,
          resources: resources,
          requests: requests,
          responses: responses,
          stats: _stats,
        ));

        final combinedStream = Rx.combineLatest5<
            List<User>,
            List<Task>,
            List<ResourceModel>,
            List<Request>,
            List<ResponseModel>,
            FetchDataSuccess>(
          _userRepository.watchAllUsers(),
          _taskRepository.watchAllTasks(),
          _resourceRepository.watchAllResources(),
          _requestRepository.watchAllRequests(),
          _responseRepository.watchAllResponses(),
              (users, tasks, resources, requests, responses) {
            return FetchDataSuccess(
              message: "Live update",
              users: users,
              tasks: tasks,
              resources: resources,
              requests: requests,
              responses: responses,
              stats: _stats,
            );
          },
        );
        await emit.forEach<FetchDataSuccess>(
          combinedStream,
          onData: (data) => data,
        );
      } catch (e) {
        emit(CommonFailure(error: e.toString()));
      }
    });

    // On-demand re-pull from the server. Deliberately does NOT emit
    // CommonLoading or start another watch stream — the live watch created by
    // FetchDataEvent already pushes the refreshed rows to the UI once the
    // fetches upsert them into Couchbase.
    on<RefreshDataEvent>((event, emit) async {
      // Same lightweight refresh as the initial load: stats + the current
      // user's own tasks only — not the full lists.
      _stats = await _dashboardRepository.fetchStats();
      final userId = await SessionDbHelper().getUserId();
      if (userId != null && userId.isNotEmpty) {
        await _taskRepository.fetchTasks(volunteerId: userId);
        await _resourceRepository.fetchResources(donorId: userId);
      }

      // Emit a fresh snapshot so the dashboard reflects refreshed stats even if
      // no Couchbase change fired the live watch (e.g. only counts changed).
      emit(FetchDataSuccess(
        message: "Refresh",
        users: await _userRepository.getAllUsers(),
        tasks: await _taskRepository.getAllTasks(),
        resources: await _resourceRepository.getAllResources(),
        requests: await _requestRepository.getAllRequests(),
        responses: await _responseRepository.getAllResponses(),
        stats: _stats,
      ));
    });

    on<BecomeCoSubmitted>((event, emit) async {
      emit(CommonLoading());

      try {
        debugPrint('=> Bloc: email: ${event.email}, message: ${event.message}');
        // Safe write: server when online (409 = already submitted), outbox
        // offline. The server also flips isSubmitted; mirror locally.
        await _applicationRepository.addApplication(event.email, event.message);
        await _userRepository.updateUserSubmissionStatus(event.email, true);

        emit(const BecomeCoSuccess(message: "Application submitted successfully"));
      } on ApiException catch (e) {
        emit(CommonFailure(error: e.message));
      } catch (e, st) {
        debugPrint('Error submitting coordinator application: $e');
        debugPrintStack(stackTrace: st);
        emit(const CommonFailure(error: "Failed to submit application. Please try again."));
      }
    });

    on<CreateTaskEvent>((event, emit) async {
      emit(CommonLoading());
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
          emit(const CommonFailure(error: 'All fields are required'));
          debugPrint('All fields are required');
          return;
        } else {
          await _taskRepository.addTask(task);
          debugPrint('Task created successfully');
          emit(
            const TaskCreationSuccess(
              message: 'Task created successfully',
            ),
          );
        }
      } catch (e) {
        emit(CommonFailure(error: e.toString()));
      }
    });

    on<CreateResourceRequestEvent>((event, emit) async {
      emit(CommonLoading());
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
          emit(const CommonFailure(error: 'All fields are required'));
          return;
        } else {
          await _requestRepository.addRequest(request);
          debugPrint('Request created successfully');
          emit(
            const RequestSuccess(
              message: 'Request created successfully',
            ),
          );
        }
      } on ApiException catch (e) {
        emit(CommonFailure(error: e.message));
      } catch (e) {
        emit(CommonFailure(error: e.toString()));
      }
    });

    // on<FetchNewsEvent>((event, emit) async {
    //   emit(FetchNewsLoading());
    //   try {
    //     final response = await http.get(Uri.parse(
    //         'https://gnews.io/api/v4/top-headlines?lang=en&max=20&apikey=a5c8343f0f1c07f31288edaef39ac5e9'));
    //     if (response.statusCode == 200) {
    //       final data = jsonDecode(response.body);
    //       emit(FetchNewsSuccess(data['articles']));
    //     } else {
    //       emit(CommonFailure(error: 'Failed to fetch news: ${response.statusCode}'));
    //     }
    //   } catch (e) {
    //     emit(CommonFailure(error: 'Error fetching news: $e'));
    //   }
    // });
    //
    Future<List<dynamic>> fetchNewsStream() async {
      final response = await http.get(Uri.parse(
        'https://gnews.io/api/v4/top-headlines?apikey=a5c8343f0f1c07f31288edaef39ac5e9',
      ));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final articles = data['articles'] as List;

        final List<dynamic> partial = [];
        for (var article in articles) {
          partial.add(article);
          await Future.delayed(const Duration(milliseconds: 200));
        }
        return partial;
      } else {
        throw Exception('Failed to fetch news: ${response.statusCode}');
      }
    }

    on<FetchNewsEvent>((event, emit) async {
      emit(FetchNewsLoading());

      try {
        final stream = Stream<List<dynamic>>.fromFuture(fetchNewsStream());

        await emit.forEach<List<dynamic>>(
          stream,
          onData: (articles) => FetchNewsSuccess(articles),
          onError: (e, _) => CommonFailure(error: e.toString()),
        );
      } catch (e) {
        emit(CommonFailure(error: 'Error fetching news: $e'));
      }
    });

    // Stream<List<dynamic>> _fetchNewsStream() async* {
    //   final response = await http.get(Uri.parse(
    //     'https://gnews.io/api/v4/top-headlines?lang=en&max=20&apikey=a5c8343f0f1c07f31288edaef39ac5e9',
    //   ));
    //
    //   if (response.statusCode == 200) {
    //     final data = jsonDecode(response.body);
    //     final articles = data['articles'] as List;
    //
    //     final List<dynamic> partial = [];
    //     for (var article in articles) {
    //       partial.add(article);
    //       await Future.delayed(const Duration(milliseconds: 200));
    //       yield List<dynamic>.from(partial);
    //     }
    //   } else {
    //     throw Exception('Failed to fetch news: ${response.statusCode}');
    //   }
    // }
    //
    // on<FetchNewsEvent>((event, emit) async {
    //   emit(FetchNewsLoading());
    //   try {
    //     await for (final articles in _fetchNewsStream()) {
    //       emit(FetchNewsSuccess(articles));
    //     }
    //   } catch (e) {
    //     emit(CommonFailure(error: 'Error fetching news: $e'));
    //   }
    // });




  }


}