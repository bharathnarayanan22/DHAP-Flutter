// import 'package:dhap_flutter_project/features/common/presentation/widgets/built_metric_card.dart';
// import 'package:dhap_flutter_project/features/common/presentation/widgets/dashboard_cards.dart';
// import 'package:dhap_flutter_project/features/volunteer/presentation/pages/my_tasks_page.dart';
// import 'package:dhap_flutter_project/features/volunteer/presentation/pages/tasks_page.dart';
// import 'package:flutter/material.dart';
//
// const Color primaryColor = AppColors.primary;
// const Color accentColor = AppColors.accent;
// const Color successColor = AppColors.success;
//
// class VolunteerDashboard extends StatelessWidget {
//   final Map<String, dynamic> userDetails;
//
//   const VolunteerDashboard({super.key, required this.userDetails});
//
//   @override
//   Widget build(BuildContext context) {
//     int availableTasks = userDetails['availableTasks'] ?? 10;
//     int tasksDone = userDetails['tasksDone'] ?? 3;
//     String status = userDetails['status'] ?? 'Available';
//
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.waving_hand, color: primaryColor, size: 24),
//               const SizedBox(width: 8),
//               Text(
//                 'Welcome,',
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   color: primaryColor,
//                 ),
//               ),
//               SizedBox(width: 8),
//               Text(
//                 '${userDetails['name'] ?? 'Volunteer'}!',
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   color: primaryColor,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               MetricCard(
//                 title: 'Available Tasks',
//                 value: availableTasks,
//                 icon: Icons.list_alt,
//                 color: accentColor,
//               ),
//               MetricCard(
//                 title: 'Tasks Completed',
//                 value: tasksDone,
//                 icon: Icons.check_circle_outline,
//                 color: successColor,
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 20),
//
//           Divider(color: Colors.grey),
//
//           const SizedBox(height: 15),
//
//           Row(
//             children: [
//               Icon(Icons.flash_on),
//               Text(
//                 'Quick Actions',
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: primaryColor,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//
//           DashboardCard(
//             icon: Icons.search,
//             title: 'Available Tasks',
//             imageAsset: 'images/accept_tasks.svg',
//             description:
//                 'Browse and accept tasks that are open for you to work on.',
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => TasksPage()),
//               );
//             },
//           ),
//           const SizedBox(height: 12),
//           DashboardCard(
//             icon: Icons.assignment_turned_in,
//             title: 'My Tasks',
//             imageAsset: 'images/Task.png',
//             description:
//                 'View the tasks you are currently assigned to and track progress.',
//             onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MyTasksPage())),
//           ),
//           const SizedBox(height: 12),
//           // DashboardCard(
//           //   //icon: Icons.swap_horiz,
//           //   title: 'Switch Role',
//           //   description: 'Switch to Donor or Coordinator roles if you have access.',
//           //   //cardColor: primaryColor.withOpacity(0.7),
//           // ),
//         ],
//       ),
//     );
//   }
// }

import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/built_metric_card.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/dashboard_cards.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_bloc.dart';
import 'package:dhap_flutter_project/features/volunteer/presentation/pages/my_tasks_page.dart';
import 'package:dhap_flutter_project/features/volunteer/presentation/pages/tasks_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color successColor = AppColors.success;

class VolunteerDashboard extends StatelessWidget {
  final User userDetails;

  const VolunteerDashboard({super.key, required this.userDetails});


  @override
  Widget build(BuildContext context) {

    return BlocProvider(
      create: (context) => CommonBloc()..add(FetchDataEvent()),
      child: BlocBuilder<CommonBloc, CommonState>(
        builder: (context, state) {
          final CommonBloc dashboardBloc = context.read<CommonBloc>();
          if (state is CommonLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is FetchDataSuccess) {
            // Global "available to accept" count comes from the dashboard stats
            // (no full task list is downloaded here anymore). Fall back to the
            // locally-cached tasks only until the first stats load.
            final stats = state.stats;
            final availableTasks = stats != null
                ? stats.tasks.pending + stats.tasks.inProgress
                : state.tasks
                    .where(
                      (task) =>
                          task.status == 'Pending' ||
                          task.status == 'In Progress' &&
                              task.volunteer > task.volunteersAccepted,
                    )
                    .length;
            // The volunteer's own tasks are pulled scoped (?volunteerId=) by
            // FetchDataEvent, so this filter works without loading every task.
            // userDetails.taskIds is the in-memory copy and can be stale (e.g.
            // after a task is completed), so also fold in the freshly-loaded
            // user doc from state.users — otherwise a just-completed task never
            // counts toward "Tasks Done".
            final ownedTaskIds = <String>{...userDetails.taskIds};
            var myUserId = userDetails.id;
            for (final u in state.users) {
              if (u.email == userDetails.email) {
                ownedTaskIds.addAll(u.taskIds);
                myUserId = u.id;
                break;
              }
            }
            // Match owned tasks the same way My Tasks does: by server-side
            // assignment (kept on completion) OR by the user's taskIds. The
            // local user doc's taskIds can lag behind (it didn't include the
            // completed task), so assignedUserIds is the reliable signal.
            final userTasks = state.tasks
                .where((task) =>
                    task.assignedUserIds.contains(myUserId) ||
                    ownedTaskIds.contains(task.id))
                .toList();

            final completedTasks = userTasks
                .where((task) => task.status == 'Completed')
                .toList();
            final tasksDone = completedTasks.length;

            return RefreshIndicator(
              onRefresh: () async {
                dashboardBloc.add(RefreshDataEvent());
                await dashboardBloc.stream
                    .firstWhere((s) => s is FetchDataSuccess || s is CommonFailure)
                    .timeout(const Duration(seconds: 5), onTimeout: () => state);
              },
              child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16.0.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.waving_hand, color: primaryColor, size: 24.r),
                      SizedBox(width: 8.w),
                      Text(
                        'Welcome, ${userDetails.name}!',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: MetricCard(
                          title: 'Available Tasks',
                          value: availableTasks,
                          icon: Icons.list_alt,
                          color: accentColor,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: MetricCard(
                          title: 'Tasks Completed',
                          value: tasksDone,
                          icon: Icons.check_circle_outline,
                          color: successColor,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  const Divider(color: Colors.grey),

                  SizedBox(height: 15.h),

                  Row(
                    children: [
                      const Icon(Icons.flash_on, color: primaryColor),
                      SizedBox(width: 8.w),
                      Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  DashboardCard(
                    icon: Icons.search,
                    title: 'Available Tasks',
                    imageAsset: 'images/c2.svg',
                    description:
                        'Browse and accept tasks that are open for you to work on.',
                    onTap: () async {
                      final res = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider(
                            create: (context) => VolunteerBloc(),
                            child: TasksPage(user: userDetails),
                          ),
                        ),
                      );
                      debugPrint('=> res: $res');
                      if (res != null && res is User) {
                        userDetails.taskIds.clear();
                        userDetails.taskIds.addAll(res.taskIds);
                        debugPrint('=> user tasks: ${userDetails.taskIds.length}');
                        dashboardBloc.add(RefreshDataEvent());
                      }
                    },
                  ),
                  SizedBox(height: 12.h),
                  DashboardCard(
                    icon: Icons.assignment_turned_in,
                    title: 'My Tasks',
                    imageAsset: 'images/Task.png',
                    description:
                        'View the tasks you are currently assigned to and track progress.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider(
                          create: (context) => VolunteerBloc(),
                          child: MyTasksPage(userDetails: userDetails),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                ],
              ),
            ),
            );
          } else if (state is CommonFailure) {
            return Center(child: Text("Error: ${state.error}"));
          }
          return const SizedBox();
        },
      ),
    );
  }
}
