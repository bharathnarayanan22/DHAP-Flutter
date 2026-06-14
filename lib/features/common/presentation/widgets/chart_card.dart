import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/core/theme/app_spacing.dart';
import 'package:dhap_flutter_project/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Shared container for dashboard charts: a white rounded card with a primary
/// title strip over a navy chart area. Keeps the pie and bar charts visually
/// consistent.
class ChartCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const ChartCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: AppSpacing.iconLg),
                SizedBox(width: AppSpacing.sm),
                Text(title, style: AppTextStyles.cardTitle),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            color: AppColors.primary,
            child: child,
          ),
        ],
      ),
    );
  }
}
