import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;

class RequestCard extends StatelessWidget {
  final Request request;
  final Function(String) onResponseTap;

  /// Number of responses for this request, computed by the parent from the
  /// canonical `response.requestId == request.id` link (the request's own
  /// `responseIds` array is often not populated by the server).
  final int responseCount;

  const RequestCard({
    super.key,
    required this.request,
    required this.onResponseTap,
    this.responseCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    String formatQuantity(int quantity) {
      if (quantity >= 1000) {
        return '${(quantity / 1000).toStringAsFixed(1)}K';
      }
      return quantity.toString();
    }

    String badgeLabel;
    Color badgeColor;
    if (responseCount == 0) {
      badgeLabel = '0';
      badgeColor = Colors.grey;
    } else if (responseCount > 99) {
      badgeLabel = '99+';
      badgeColor = Colors.red;
    } else {
      badgeLabel = '$responseCount';
      badgeColor = Colors.red;
    }

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 16.0.w),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(12.0.r),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.r),
                topRight: Radius.circular(12.r),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    request.resource,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 10.w),
                GestureDetector(
                  onTap: () {
                    onResponseTap(request.id);
                  },
                  child: Badge(
                    isLabelVisible: responseCount > 0,
                    label: Text(
                      badgeLabel,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    alignment: Alignment.topRight,
                    backgroundColor: badgeColor,
                    padding: EdgeInsets.all(5.r),
                    child: Icon(
                      Icons.reply,
                      color: Colors.white,
                      size: 24.r,
                    ),
                  ),
                ),
                SizedBox(width: 10.w,)
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.all(12.0.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.description,
                  style: TextStyle(
                    color: primaryColor.withAlpha((0.8 * 255).round()),
                    fontSize: 14.sp,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Divider(height: 16.h),
                _buildInfoRow(
                  icon: Icons.numbers,
                  label: 'Required',
                  value: formatQuantity(request.quantity),
                  color: Colors.red.shade700,
                ),
                _buildInfoRow(
                  icon: Icons.location_on,
                  label: 'Address',
                  value: request.address,
                  color: primaryColor,
                ),
                // _buildInfoRow(
                //   icon: Icons.info,
                //   label: 'Status',
                //   value: request.status,
                //   color: request.status == 'Pending' ? Colors.orange.shade700 : Colors.green.shade700,
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.0.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.r, color: color),
          SizedBox(width: 8.w),
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: color),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}