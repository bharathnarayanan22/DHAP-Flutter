import 'package:dhap_flutter_project/data/db/sessiondb_helper.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/repository/task_repository.dart';
import 'package:dhap_flutter_project/data/repository/user_repository.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_event.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final TaskRepository _taskRepository = TaskRepository();
final UserRepository _userRepository = UserRepository();


class VolunteerBloc extends Bloc<VolunteerEvent, VolunteerState> {
  VolunteerBloc() : super(VolunteerInitial()) {
    on<FetchPendingTasksEvent>((event, emit) async {
      emit(VolunteerLoading());
      try {
        // Refresh from the server (best-effort), then read the local cache.
        await _taskRepository.fetchTasks(status: 'Pending');
        await _taskRepository.fetchTasks(status: 'In Progress');
        final tasks = await _taskRepository.getAllTasks();
        final pendingTasks = tasks
            .where(
              (task) =>
                  (task.status == 'Pending' || task.status == 'In Progress') && task.volunteer > task.volunteersAccepted,
            )
            .toList();
        emit(
          VolunteerSuccess(
            message: 'Tasks fetched successfully',
            tasks: pendingTasks,
          ),
        );
      } catch (e) {
        emit(VolunteerFailure(error: e.toString()));
      }
    });

    on<FetchMyTasksEvent>((event, emit) async {
      emit(VolunteerLoading());
      try {
        // "My tasks" come from the server (task.assignedUserIds contains my
        // server user id); event.taskIds remains as an offline fallback for
        // tasks accepted before the API integration.
        final session = SessionDbHelper();
        final userId = await session.getUserId();
        if (userId != null && userId.isNotEmpty) {
          await _taskRepository.fetchTasks(volunteerId: userId);
        }

        // Match owned tasks by id from BOTH the passed-in list and the freshly
        // cached user doc. On completion the server clears the volunteer's
        // assignment (so assignedUserIds no longer contains them) and the
        // passed-in event.taskIds can be stale — without the cached user's
        // retained taskIds, the just-completed task drops out of the list.
        final email = await session.getUserEmail();
        final cachedUser =
            email.isNotEmpty ? await _userRepository.getUserByEmail(email) : null;
        final ownedTaskIds = <String>{
          ...event.taskIds,
          if (cachedUser != null) ...cachedUser.taskIds,
        };

        final tasks = await _taskRepository.getAllTasks();
        final myTasks = tasks
            .where(
              (task) =>
                  (userId != null && task.assignedUserIds.contains(userId)) ||
                  ownedTaskIds.contains(task.id),
            )
            .toList();
        debugPrint(
            "My tasks: ${myTasks.map((t) => '${t.id}:${t.status}').toList()}");
        emit(
          VolunteerSuccess(
            message: 'Tasks fetched successfully',
            tasks: myTasks,
          ),
        );
      } catch (e) {
        emit(VolunteerFailure(error: e.toString()));
      }
    });

    on<SubmitProofEvent>((event, emit) async {
      try {
        await _taskRepository.submitProof(
          event.taskId,
          event.message,
          event.files,
        );

        emit(SubmissionSuccess(
          message: "Proof submitted successfully",
          tasks: await _taskRepository.getAllTasks(),
        ));
      } on ApiException catch (e) {
        emit(VolunteerFailure(error: e.message));
      } catch (e) {
        emit(VolunteerFailure(error: e.toString()));
      }
    });

    on<AcceptTaskEvent>((event, emit) async {
      try {
        emit(VolunteerLoading());
        // Server-side accept (identity from JWT); 409 = full/already accepted.
        final acceptedTask = await _taskRepository.acceptTask(event.taskId);

        // Mirror the assignment onto the cached local user so existing UI
        // (taskIds / inTask) keeps working.
        var updatedUser = await _userRepository.getUserByEmail(event.userEmail);
        if (updatedUser != null) {
          updatedUser = updatedUser.copyWith(
            taskIds: {...updatedUser.taskIds, acceptedTask.id}.toList(),
            inTask: true,
          );
          await _userRepository.addUser(updatedUser);
        }
        debugPrint('=> UpdatedUser: ${updatedUser?.taskIds ?? 'null'} ');

        final allTasks = await _taskRepository.getAllTasks();
        final myUpdatedTasks = allTasks
            .where(
              (task) => (task.status == 'Pending' || task.status == 'In Progress') && task.volunteer > task.volunteersAccepted,
        )
            .toList();

        emit(
            AcceptSuccess(
              message: "Task accepted successfully and tasks updated",
              user: updatedUser!,
            )
        );
        emit(
            VolunteerSuccess(
              message: "Task accepted successfully",
              tasks: myUpdatedTasks,
            )
        );
      } on ApiException catch (e) {
        emit(VolunteerFailure(error: e.message));
      } catch (e) {
        emit(VolunteerFailure(error: e.toString()));
      }

    });
  }

}
