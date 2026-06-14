import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;

class MyTaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback? onSubmitProof;
  final VoidCallback? onViewSubmission;
  final VoidCallback? onUpdateProof;

  const MyTaskCard({
    super.key,
    required this.task,
    this.onSubmitProof,
    this.onViewSubmission,
    this.onUpdateProof,
  });

  @override
  State<MyTaskCard> createState() => _MyTaskCardState();
}


class _MyTaskCardState extends State<MyTaskCard> {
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
      padding: EdgeInsets.symmetric(vertical: 4.0.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) Icon(icon, size: 16.r, color: primaryColor),
          if (icon != null) SizedBox(width: 8.w),
          Expanded(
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
            ),
          ),
        ],
      ),
    );
  }

  Widget statusWithIcon(String currentStatus) {
    IconData icon;

    switch (currentStatus) {
      case "Completed":
        icon = Icons.check_circle;
        break;
      case "In Progress":
        icon = Icons.autorenew;
        break;
      case "In Verification":
        icon = Icons.pending_actions;
        break;
      default:
        icon = Icons.info;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18.r, color: Colors.white),
        SizedBox(width: 6.w),
        Flexible(
          child: Text(
            currentStatus,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    // Read straight off the (possibly recycled) widget every build — caching
    // this in State caused cards to show a stale/neighbouring task's status.
    final status = task.status;
    String buttonLabel() {
      switch (status) {
        case "Completed":
          return "View Proof";
        case "In Progress":
          return "Submit Proof";
        case "In Verification":
          return "View Proof";
        default:
          return "Submit";
      }
    }

    VoidCallback? buttonAction() {
      switch (status) {
        case "Completed":
          return widget.onViewSubmission;
        case "In Progress":
          return () {
            widget.onSubmitProof?.call();
          };
        case "In Verification":
          return widget.onViewSubmission;
        default:
          return null;
      }
    }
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
                      widget.task.title,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 7.h,
                      ),
                    ),
                    onPressed: buttonAction(),
                    icon: Icon(Icons.upload_file, size: 20.r, color: primaryColor),
                    label: Text(
                      buttonLabel(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 10.0.h),
                    child: Text(
                      widget.task.description,
                      style: const TextStyle(color: primaryColor, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const Divider(
                    color: Colors.black12,
                    height: 10,
                    thickness: 2,
                  ),

                  SizedBox(height: 12.h),

                  _buildDetailRow(
                    label: "From",
                    value: widget.task.startAddress,
                    icon: Icons.arrow_upward,
                  ),
                  _buildDetailRow(
                    label: "To",
                    value: widget.task.endAddress,
                    icon: Icons.arrow_downward,
                  ),

                  SizedBox(height: 16.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: status == "Completed"
                                ? Colors.green
                                : status == "In Progress"
                                ? Colors.orange
                                : status == "In Verification"
                                ? Colors.blue
                                : Colors.blueGrey,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: statusWithIcon(status),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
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
                    ],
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
