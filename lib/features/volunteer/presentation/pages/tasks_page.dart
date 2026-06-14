import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_bloc.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_event.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_state.dart';
import 'package:dhap_flutter_project/features/volunteer/presentation/widgets/avail_task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;

class TasksPage extends StatefulWidget {
  final User user;

  const TasksPage({super.key, required this.user});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  bool _taskAccepted = false;

  late User currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = widget.user;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VolunteerBloc>().add(FetchPendingTasksEvent());
    });
  }

  
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        debugPrint('Back button pressed: $_taskAccepted');
        Navigator.of(context).pop(currentUser);
      },
      child: Scaffold(
        backgroundColor: Colors.grey[200],
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.task_alt, color: Colors.white, size: 24.r),
              SizedBox(width: 8.w),
              const Text("Available Tasks", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              debugPrint('Back button pressed: $_taskAccepted');
              Navigator.of(context).pop(currentUser);
            },
          ),
        ),
        body: BlocListener<VolunteerBloc, VolunteerState>(
          listener: (context, state) {
            if (state is AcceptSuccess) {
              setState(() {
                currentUser = state.user;
              });
              context.read<VolunteerBloc>().add(FetchPendingTasksEvent());
            }
          },
          child: BlocBuilder<VolunteerBloc, VolunteerState>(
            builder: (context, state) {
              if (state is VolunteerLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is VolunteerSuccess) {
                final tasks = state.tasks;
                if (tasks.isEmpty) {
                  return const Center(child: Text("No tasks available"));
                }
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 1000.w),
                    child: Center(
                      child: ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return AvailTaskCard(
                            task: task,
                            user: widget.user,
                            onTaskAccepted: () {
                              debugPrint("Task accepted");
                              setState(() {
                                _taskAccepted = true;
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ),
                );
              } else {
                return const Center(child: Text("Something went wrong"));
              }
            },
          ),
        ),
      ),
    );
  }
}
