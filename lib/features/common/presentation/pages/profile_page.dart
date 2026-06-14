import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/core/theme/app_spacing.dart';
import 'package:dhap_flutter_project/core/theme/app_text_styles.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color successColor = AppColors.success;
const Color warningColor = AppColors.warning;

class ProfilePage extends StatelessWidget {
  final User user;

  const ProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final fullAddress =
        '${user.addressLine}, ${user.city}, ${user.pincode}, ${user.country}';

    return Scaffold(
      appBar: AppBar(title: const Text("User Profile")),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 600.w),
          child: ListView(
            children: [
              _header(),
              SizedBox(height: AppSpacing.lg),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            _contactRow(
                                Icons.email, 'Email Address', user.email),
                            SizedBox(height: AppSpacing.lg),
                            _contactRow(
                                Icons.phone, 'Mobile Number', user.mobile),
                            SizedBox(height: AppSpacing.lg),
                            _contactRow(Icons.location_on, 'Address',
                                fullAddress,
                                maxLines: 3),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    _activitySummary(),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40.r,
            backgroundColor: Colors.white,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: TextStyle(
                fontSize: 36.sp,
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: AppTextStyles.screenTitle.copyWith(
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  user.role.toUpperCase(),
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String label, String value,
      {int maxLines = 1}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: accentColor, size: AppSpacing.iconMd),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              SizedBox(height: 2.h),
              Text(
                value,
                style: AppTextStyles.bodyLarge,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _activitySummary() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today,
                    color: primaryColor, size: AppSpacing.iconMd),
                SizedBox(width: AppSpacing.sm),
                Text('Activity Summary', style: AppTextStyles.cardTitle),
              ],
            ),
            const Divider(),
            // Counts come from live data, not the passed-in user: the server
            // links donations by Resource.donorId (no user.resourceIds), and
            // the in-memory user's taskIds can be stale. Falls back to the
            // user's own fields until the first fetch completes.
            BlocBuilder<CommonBloc, CommonState>(
              builder: (context, state) {
                // Counts aren't ready yet — show a spinner instead of stale
                // fallback numbers.
                if (state is CommonInitial || state is CommonLoading) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                var assignedTasks = user.taskIds.length;
                var donatedResources = user.resourceIds.length;
                if (state is FetchDataSuccess) {
                  final ownedTaskIds = <String>{...user.taskIds};
                  for (final u in state.users) {
                    if (u.email == user.email) {
                      ownedTaskIds.addAll(u.taskIds);
                      break;
                    }
                  }
                  assignedTasks = state.tasks
                      .where((t) =>
                          t.assignedUserIds.contains(user.id) ||
                          ownedTaskIds.contains(t.id))
                      .length;
                  donatedResources =
                      state.resources.where((r) => r.donorId == user.id).length;
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _stat(Icons.assignment_ind, successColor,
                        assignedTasks.toString(), 'Assigned Tasks'),
                    _stat(Icons.local_shipping, warningColor,
                        donatedResources.toString(), 'Resources Donated'),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(IconData icon, Color color, String value, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 24.r,
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color, size: AppSpacing.iconLg),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        SizedBox(height: 2.h),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}
