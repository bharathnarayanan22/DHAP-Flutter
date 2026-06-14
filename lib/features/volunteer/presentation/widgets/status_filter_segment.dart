import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;

class StatusFilterSegment extends StatefulWidget {
  final ValueChanged<String> onStatusChanged;
  final String selectedStatus;

  const StatusFilterSegment({
    super.key,
    required this.onStatusChanged,
    required this.selectedStatus,
  });

  @override
  State<StatusFilterSegment> createState() => _StatusFilterSegmentState();
}

class _StatusFilterSegmentState extends State<StatusFilterSegment> {
  final List<String> statuses = ["All", "In Progress", "In Verification", "Completed"];

  @override
  Widget build(BuildContext context) {
    // Let each segment size to its label and allow horizontal scrolling so the
    // four labels (incl. "In Verification") never overflow on narrow screens.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<String>(
        showSelectedIcon: false,
        segments: statuses
            .map(
              (status) => ButtonSegment<String>(
            value: status,
            label: Text(
              status,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
            .toList(),
        selected: {widget.selectedStatus},
        onSelectionChanged: (newSelection) {
          widget.onStatusChanged(newSelection.first);
        },
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                (states) {
              if (states.contains(WidgetState.selected)) {
                return primaryColor;
              }
              return Colors.white;
            },
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>(
                (states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return primaryColor;
            },
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
              side: const BorderSide(color: primaryColor, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}