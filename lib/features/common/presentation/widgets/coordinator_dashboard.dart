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
    const padding = 16.0;
    const spacing = 16.0;
    const minCardWidth = 150.0;
    final availableWidth = screenWidth - 2 * padding;

    final cardsPerRow = (availableWidth / (minCardWidth + spacing)).floor().clamp(1, 4);
    final cardWidth = (availableWidth - (spacing * (cardsPerRow - 1))) / cardsPerRow;

    return BlocBuilder<CommonBloc, CommonState>(
      builder: (context, state) {
        final dashboardBloc = context.read<CommonBloc>();
        if (state is CommonLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is FetchDataSuccess) {
          final totalTasks = state.tasks.length;
          final completedTasks = state.tasks.where((t) => t.status == 'Completed').length;
          final inProgressTasks = state.tasks.where((t) => t.status == 'In Progress').length;
          final pendingTasks = state.tasks.where((t) => t.status == 'Pending').length;
          final unverifiedTasks = state.tasks.where((t) => t.status == 'In Verification').length;
          final activeVolunteers = state.users.where((u) => u.inTask).length;
          final pendingRequests = state.requests.where((r) => r.status == 'Pending').length;

          final foodItems = state.resources.where((r) => r.resourceType == 'Food').length;
          final waterItems = state.resources.where((r) => r.resourceType == 'Water').length;
          final medicalItems = state.resources.where((r) => r.resourceType == 'Medicine').length;
          final shelterItems = state.resources.where((r) => r.resourceType == 'Shelter').length;

          final taskStatusData = [
            {'label': 'Completed', 'value': completedTasks.toDouble(), 'color': successColor},
            {'label': 'In Progress', 'value': inProgressTasks.toDouble(), 'color': accentColor},
            {'label': 'In Verification.', 'value': unverifiedTasks.toDouble(), 'color': warningColor},
            {'label': 'Pending', 'value': pendingTasks.toDouble(), 'color': infoColor},
          ];

          final resourceRequestData = [
            {'label': 'Food', 'value': foodItems.toDouble(), 'color': warningColor},
            {'label': 'Water', 'value': waterItems.toDouble(), 'color': accentColor},
            {'label': 'Medicine', 'value': medicalItems.toDouble(), 'color': secondaryAccentColor},
            {'label': 'Shelter Kits', 'value': shelterItems.toDouble(), 'color': successColor},
          ];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.waving_hand, color: primaryColor, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Welcome, ${userDetails.name}!',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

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

                const SizedBox(height: 30),

                const Divider(color: Colors.grey),

                const SizedBox(height: 15),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.dashboard, color: primaryColor, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Operational Overview',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                TaskStatusPieChart(data: taskStatusData),

                const SizedBox(height: 16),

                ResourceRequestBarChart(data: resourceRequestData, unitLabel: 'Units Requested'),

                const SizedBox(height: 30),

                const Divider(color: Colors.grey),

                const SizedBox(height: 15),

                const Row(
                  children: [
                    Icon(Icons.flash_on, color: primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'Quick Actions',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                DashboardCard(
                  icon: Icons.add_task,
                  title: 'Create Tasks',
                  imageAsset: 'images/c1.svg',
                  description: 'Create and assign new tasks for volunteers to work on.',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: context.read<CommonBloc>(),
                          child: const CreateTasksPage(),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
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
                      dashboardBloc.add(FetchDataEvent());
                    }
                  },
                ),
                const SizedBox(height: 12),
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

                  },
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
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
                const SizedBox(height: 16),
              ],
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
