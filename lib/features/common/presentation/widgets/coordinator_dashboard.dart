import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/resource_request_bar_chart.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/task_status_pie_chart.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/built_metric_card.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/dashboard_cards.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_bloc.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/pages/create_task_page.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/pages/request_response_page.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/pages/resource_request_page.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/pages/verify_tasks_page.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/pages/view_helpers_page.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/pages/view_resources_page.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/pages/view_tasks_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../bloc/common_event.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color successColor = AppColors.success;
const Color warningColor = AppColors.warning;
const Color infoColor = AppColors.neutral;
const Color secondaryAccentColor = AppColors.accent;

class CoordinatorDashboard extends StatelessWidget {
  final User userDetails;
  const CoordinatorDashboard({super.key, required this.userDetails});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Must match the SingleChildScrollView padding below (EdgeInsets.all(16.r)).
    // Using a raw 16 here while the real padding is ScreenUtil-scaled made two
    // computed-width cards overflow on >375dp devices and wrap to one per row.
    final padding = 16.0.r;
    const spacing = 16.0;
    const minCardWidth = 140.0;
    final availableWidth = screenWidth - 2 * padding;

    // Allow only 1, 2 or 4 cards per row (never 3): wide tablets get 4, phones
    // get 2, and very narrow screens fall back to 1.
    final fit = (availableWidth / (minCardWidth + spacing)).floor();
    final cardsPerRow = fit >= 4
        ? 4
        : fit >= 2
            ? 2
            : 1;
    // floorToDouble avoids sub-pixel overflow that would bump a card to the
    // next row.
    final cardWidth =
        ((availableWidth - (spacing * (cardsPerRow - 1))) / cardsPerRow)
            .floorToDouble();

    return BlocBuilder<CommonBloc, CommonState>(
      // The shared CommonBloc also emits transient states (RequestSuccess,
      // TaskCreationSuccess, …) from the create flows. Only rebuild for the
      // states this dashboard actually renders, otherwise returning from those
      // flows would drop us to the blank `SizedBox` fallback.
      buildWhen: (previous, current) =>
          current is CommonLoading ||
          current is FetchDataSuccess ||
          current is CommonFailure,
      builder: (context, state) {
        final dashboardBloc = context.read<CommonBloc>();
        if (state is CommonLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is FetchDataSuccess) {
          // Prefer the server's aggregated counts (GET /dashboard/stats, cached
          // offline). Fall back to counting the locally-synced lists only until
          // the first stats load completes.
          final stats = state.stats;
          final totalTasks = stats?.tasks.total ??
              state.tasks.length;
          final completedTasks = stats?.tasks.completed ??
              state.tasks.where((t) => t.status == 'Completed').length;
          final inProgressTasks = stats?.tasks.inProgress ??
              state.tasks.where((t) => t.status == 'In Progress').length;
          final pendingTasks = stats?.tasks.pending ??
              state.tasks.where((t) => t.status == 'Pending').length;
          final unverifiedTasks = stats?.tasks.inVerification ??
              state.tasks.where((t) => t.status == 'In Verification').length;
          final activeVolunteers = stats?.volunteers.active ??
              state.users.where((u) => u.inTask).length;
          final pendingRequests = stats?.requests.pending ??
              state.requests.where((r) => r.status == 'Pending').length;

          final foodItems = stats?.resources.food ??
              state.resources.where((r) => r.resourceType == 'Food').length;
          final waterItems = stats?.resources.water ??
              state.resources.where((r) => r.resourceType == 'Water').length;
          final medicalItems = stats?.resources.medicine ??
              state.resources.where((r) => r.resourceType == 'Medicine').length;
          final shelterItems = stats?.resources.shelter ??
              state.resources.where((r) => r.resourceType == 'Shelter').length;

          final taskStatusData = [
            {'label': 'Completed', 'value': completedTasks.toDouble(), 'color': successColor},
            {'label': 'In Progress', 'value': inProgressTasks.toDouble(), 'color': accentColor},
            {'label': 'In Verification', 'value': unverifiedTasks.toDouble(), 'color': warningColor},
            {'label': 'Pending', 'value': pendingTasks.toDouble(), 'color': primaryColor},
          ];

          final resourceRequestData = [
            {'label': 'Food', 'value': foodItems.toDouble(), 'color': warningColor},
            {'label': 'Water', 'value': waterItems.toDouble(), 'color': accentColor},
            {'label': 'Medicine', 'value': medicalItems.toDouble(), 'color': secondaryAccentColor},
            {'label': 'Shelter Kits', 'value': shelterItems.toDouble(), 'color': successColor},
          ];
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
                      style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                Wrap(
                  spacing: spacing,
                  runSpacing: 16.0,
                  alignment: WrapAlignment.start,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: MetricCard(
                        title: 'Total Tasks',
                        value: totalTasks,
                        icon: Icons.list_alt,
                        color: accentColor,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: MetricCard(
                        title: 'Unverified Tasks',
                        value: unverifiedTasks,
                        icon: Icons.search,
                        color: accentColor,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: MetricCard(
                        title: 'Active Volunteers',
                        value: activeVolunteers,
                        icon: Icons.people,
                        color: successColor,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: MetricCard(
                        title: 'Pending Requests',
                        value: pendingRequests,
                        icon: Icons.inventory_2_outlined,
                        color: successColor,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 30.h),

                const Divider(color: Colors.grey),

                SizedBox(height: 15.h),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.0.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.dashboard, color: primaryColor, size: 24.r),
                      SizedBox(width: 8.w),
                      Text(
                        'Operational Overview',
                        style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 15.h),

                TaskStatusPieChart(data: taskStatusData),

                SizedBox(height: 16.h),

                ResourceRequestBarChart(data: resourceRequestData, unitLabel: 'Units Requested'),

                SizedBox(height: 30.h),

                const Divider(color: Colors.grey),

                SizedBox(height: 15.h),

                Row(
                  children: [
                    const Icon(Icons.flash_on, color: primaryColor),
                    SizedBox(width: 8.w),
                    Text(
                      'Quick Actions',
                      style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                DashboardCard(
                  icon: Icons.add_task,
                  title: 'Create Tasks',
                  imageAsset: 'images/c1.svg',
                  description: 'Create and assign new tasks for volunteers to work on.',
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: context.read<CommonBloc>(),
                          child: const CreateTasksPage(),
                        ),
                      ),
                    );
                    // Create-task flow leaves the shared bloc on
                    // TaskCreationSuccess; re-fetch to refresh the dashboard.
                    dashboardBloc.add(RefreshDataEvent());
                  },
                ),
                SizedBox(height: 12.h),
                DashboardCard(
                  icon: Icons.task,
                  title: 'View Tasks',
                  imageAsset: 'images/c8.svg',
                  description: 'See all active and completed tasks in your coordination list.',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider(create: (context) => CoordinatorBloc(),
                          child: const ViewTasksPage(),
                        ),
                      ),
                    );

                  },
                ),
                SizedBox(height: 12.h),
                DashboardCard(
                  icon: Icons.people,
                  title: 'View Helpers',
                  imageAsset: 'images/c4.svg',
                  description: 'Check the list of volunteers available to assist with tasks.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BlocProvider(create: (context) => CoordinatorBloc(), child: const ViewHelpersPage()),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                DashboardCard(
                  icon: Icons.verified,
                  title: 'Verify Tasks',
                  imageAsset: 'images/c3.svg',
                  description: 'Review and approve tasks once they are completed by volunteers.',
                  onTap: () async {
                    final bool res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            BlocProvider(create: (context) => CoordinatorBloc(), child: const VerifyTasksPage()),
                      ),
                    );
                    if (res == true) {
                      dashboardBloc.add(RefreshDataEvent());
                    }
                  },
                ),
                SizedBox(height: 12.h),
                DashboardCard(
                  icon: Icons.request_page,
                  title: 'Resource Request',
                  imageAsset: 'images/c5.svg',
                  description: 'Submit or manage requests for essential relief resources.',
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            BlocProvider.value(
                                value: context.read<CommonBloc>(), child: const ResourceRequestPage()),
                      ),
                    );
                    // The request flow left the shared bloc on RequestSuccess;
                    // re-fetch so the dashboard re-renders with the new request.
                    dashboardBloc.add(RefreshDataEvent());
                  },
                ),
                SizedBox(height: 12.h),
                DashboardCard(
                  icon: Icons.food_bank_rounded,
                  title: 'View Resources',
                  imageAsset: 'images/c6.svg',
                  description: 'Browse available resources and track their distribution.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BlocProvider(create: (context) => CoordinatorBloc(), child: const ViewResourcesPage()),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                DashboardCard(
                  icon: Icons.question_answer_rounded,
                  title: 'Resource Responses',
                  imageAsset: 'images/c7.svg',
                  description: 'Monitor and manage responses from donors and volunteers to resource requests.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BlocProvider(create: (context) => CoordinatorBloc(), child: const ResourceResponsesPage()),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
          );
        } else if (state is CommonFailure) {
          return Center(child: Text("Error: ${state.error}"));
        }
        return const SizedBox();
      },
    );
  }
}
