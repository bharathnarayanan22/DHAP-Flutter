import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color dangerColor = AppColors.danger;
const Color successColor = AppColors.success;
const Color warningColor = AppColors.warning;
const Color lightAccent = AppColors.accentSurface;

class Location {
  final double latitude;
  final double longitude;

  Location(this.latitude, this.longitude);
}


class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
  });

  Color getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return successColor;
      case 'In Progress':
        return Colors.orangeAccent;
      case 'Pending':
        return warningColor;
      case 'In Verification':
        return accentColor;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final volunteersNeeded = task.volunteer;
    final volunteersAccepted = task.volunteersAccepted;
    final isFullyStaffed = volunteersAccepted >= volunteersNeeded;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.r),
                  topRight: Radius.circular(16.r),
                ),
                border: Border.all(color: Colors.grey.shade300)
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Chip(
                      label: Text(
                        task.status.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10.sp,
                        ),
                      ),
                      backgroundColor: getStatusColor(task.status),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        side: BorderSide.none,
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                Row(
                  children: [
                    Icon(Icons.people_alt, color: Colors.white, size: 20.r),
                    SizedBox(width: 8.w),
                    const Text(
                      'Volunteers: ',
                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                    Text(
                      '$volunteersAccepted / $volunteersNeeded',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isFullyStaffed ? successColor : dangerColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.pin_drop, color: Colors.white, size: 20.r),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        //'Start Location: Lat ${task.startLocation.latitude.toStringAsFixed(3)}, Lng ${task.startLocation.longitude.toStringAsFixed(3)}',
                        'Start Location: ${task.startAddress} ',
                        style: TextStyle(color: Colors.white, fontSize: 13.sp),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.delivery_dining, color: Colors.white, size: 20.r),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'End Location: ${task.endAddress}',
                        style: TextStyle(color: Colors.white, fontSize: 13.sp),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Description:',
                  style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 14.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black87),
                ),

                Divider(height: 30.h, color: Colors.black12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: onEdit,
                      icon: Icon(Icons.edit, size: 18.r),
                      label: const Text('Edit'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.deepOrangeAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        elevation: 0,
                      ),
                    ),
                    SizedBox(width: 12.w),

                    ElevatedButton.icon(
                      onPressed: onDelete,
                      icon: Icon(Icons.delete_forever, size: 18.r),
                      label: const Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: dangerColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                        elevation: 4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
