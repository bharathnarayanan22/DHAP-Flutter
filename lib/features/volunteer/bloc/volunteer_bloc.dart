import 'package:dhap_flutter_project/data/model/task_model.dart';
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
        final tasks = await _taskRepository.getAllTasks();
        final pendingTasks = tasks
            .where(
              (task) =>
                  task.status == 'Pending' || task.status == 'In Progress' && task.volunteer > task.volunteersAccepted,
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
        final tasks = await _taskRepository.getAllTasks();
        debugPrint("All tasks: $tasks");
        debugPrint("Task ID: ${event.taskIds}");
        final myTasks = tasks
            .where(
              (task) => event.taskIds.contains(task.id),
            )
            .toList();
        debugPrint("My tasks: $myTasks");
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
        final tasks = await _taskRepository.getAllTasks();

        debugPrint("Files: ${event.files}");

        final taskIndex = tasks.indexWhere((t) => t.id == event.taskId);
        if (taskIndex == -1) throw Exception("Task not found");

        final task = tasks[taskIndex];

        final newProof = Proof(
          message: event.message,
          mediaPaths: event.files,
        );

        task.proofs = [...task.proofs, newProof];

        task.status = "In Verification";

        await _taskRepository.updateTask(task);

        debugPrint("task: ${newProof.mediaPaths}");

        emit(SubmissionSuccess(
          message: "Proof submitted successfully",
          tasks: tasks,
        ));
      } catch (e) {
        emit(VolunteerFailure(error: e.toString()));
      }
    });

    on<AcceptTaskEvent>((event, emit) async {
      try {
        emit(VolunteerLoading());
        await _userRepository.acceptTask(event.taskId, event.userEmail);
        final updatedUser = await _userRepository.getUserByEmail(event.userEmail);
        debugPrint('=> UpdatedUser: ${updatedUser?.taskIds ?? 'null'} ');

        final allTasks = await _taskRepository.getAllTasks();
        final myUpdatedTasks = allTasks
            .where(
              (task) => task.status == 'Pending' || task.status == 'In Progress' && task.volunteer > task.volunteersAccepted,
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
      } catch (e) {
        emit(VolunteerFailure(error: e.toString()));
      }

    });
  }

}
