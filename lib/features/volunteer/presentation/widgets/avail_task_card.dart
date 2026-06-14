import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_bloc.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_event.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.success;

class AvailTaskCard extends StatelessWidget {
  final Task task;
  final User user;
  final VoidCallback? onTaskAccepted;

  const AvailTaskCard({super.key, required this.task, required this.user, this.onTaskAccepted});

  Future<void> _openMap(BuildContext context, LatLng start, LatLng end) async {
    final url = Uri.parse(
      "https://www.google.com/maps/dir/?api=1"
      "&origin=${start.latitude},${start.longitude}"
      "&destination=${end.latitude},${end.longitude}"
      "&travelmode=driving",
    );

    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch $url: $e');
    }
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.0.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) Icon(icon, size: 16.r, color: primaryColor),
          if (icon != null) SizedBox(width: 8.w),
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: primaryColor,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stillNeeded = task.volunteer - task.volunteersAccepted;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withAlpha((0.2 * 255).round()),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      //disabledBackgroundColor: Colors.grey.shade400,
                      foregroundColor: Colors.white,
                      //disabledForegroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                    ),
                    onPressed: user.inTask
                        ? null
                        : (){
                      user.inTask = true;
                       context.read<VolunteerBloc>().add(
                        AcceptTaskEvent(taskId: task.id, userEmail: user.email),
                      );
                      onTaskAccepted?.call();
                    },
                    icon: Icon(Icons.check_circle_outline, size: 20.r),
                    label: const Text(
                      "Accept",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12.r),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 10.0.h),
                    child: Text(
                      task.description,
                      style: const TextStyle(color: primaryColor),
                    ),
                  ),
                  const Divider(color: Colors.grey, height: 10, thickness: 1),
                  SizedBox(height: 12.h),

                  _buildDetailRow(
                    label: "Volunteers Needed",
                    value: task.volunteer.toString(),
                    icon: Icons.group,
                  ),
                  _buildDetailRow(
                    label: "Accepted",
                    value: task.volunteersAccepted.toString(),
                    icon: Icons.done_all,
                  ),
                  _buildDetailRow(
                    label: "Still Needed",
                    value: stillNeeded.toString(),
                    icon: Icons.waving_hand,
                  ),
                  const Divider(color: Colors.grey, height: 10, thickness: 1),

                  SizedBox(height: 12.h),

                  _buildDetailRow(
                    label: "From",
                    value: task.startAddress,
                    icon: Icons.arrow_upward,
                  ),
                  _buildDetailRow(
                    label: "To",
                    value: task.endAddress,
                    icon: Icons.arrow_downward,
                  ),

                  SizedBox(height: 16.h),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          side: const BorderSide(color: Colors.white38),
                        ),
                      ),
                      onPressed: () => _openMap(
                        context,
                        task.startLocation,
                        task.endLocation,
                      ),
                      icon: Icon(
                        Icons.map,
                        size: 20.r,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "View Route",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
