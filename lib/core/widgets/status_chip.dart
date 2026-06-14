import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Canonical mapping from a task/request status string to its brand color.
///
/// Matches the chart palette so a status reads the same in a chip, a card and
/// the dashboard charts. Replaces the per-widget `getStatusColor` functions
/// (e.g. in `task_card.dart`, `my_task_card.dart`, `request_card.dart`).
Color statusColor(String status) {
  switch (status) {
    case 'Completed':
    case 'Approved':
    case 'Fulfilled':
      return AppColors.success;
    case 'In Progress':
      return AppColors.accent;
    case 'In Verification':
      return AppColors.warning;
    case 'Pending':
      return AppColors.info;
    case 'Rejected':
    case 'Cancelled':
      return AppColors.danger;
    default:
      return AppColors.neutral;
  }
}

/// A small, filled status pill — uppercase label on its [statusColor].
class StatusChip extends StatelessWidget {
  final String status;

  /// When false the chip uses a tinted background with colored text instead of
  /// a solid fill (better on light surfaces).
  final bool solid;

  const StatusChip({super.key, required this.status, this.solid = true});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: solid ? Colors.white : color,
          fontWeight: FontWeight.w700,
          fontSize: 10.sp,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
