import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DashboardCard extends StatelessWidget {
  final String imageAsset;
  final String title;
  final String description;
  final IconData? icon;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.description,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSvg = imageAsset.endsWith('.svg');
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha((0.25 * 255).round()),
              blurRadius: 8,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          elevation: 6,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (icon != null)
                          Icon(icon, color: AppColors.primary, size: 28.r),
                        if (icon != null) SizedBox(width: 8.w),

                        Text(
                          title,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: AppColors.primary,
                      size: 18.r,
                    ),
                  ],
                ),
              ),

              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(12.r)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: isSvg
                          ? SvgPicture.asset(
                              imageAsset,
                              width: 200.w,
                              height: 200.h,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              imageAsset,
                              width: 200.w,
                              height: 200.h,
                              fit: BoxFit.cover,
                            ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(
                        description,
                        style: TextStyle(color: Colors.white, fontSize: 14.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
