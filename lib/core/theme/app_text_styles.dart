import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Named Poppins text styles mapped from the hardcoded `fontSize` values that
/// were previously sprinkled through the UI (10, 13, 14, 16, 18, 19, 24, 28).
///
/// The whole app standardises on **Poppins** (via `google_fonts`, with runtime
/// fetching disabled in `main.dart` so it resolves offline). [AppTheme.light]
/// wires these into the global `textTheme`, so most widgets pick up Poppins +
/// the type scale automatically without per-widget styling.
///
/// Font sizes are scaled with `flutter_screenutil`'s `.sp` so typography adapts
/// to the device. They are therefore exposed as getters (not `const`).
abstract final class AppTextStyles {
  const AppTextStyles._();

  /// Large page / hero heading (was fontSize 28–30).
  static TextStyle get heading => GoogleFonts.poppins(
        fontSize: 28.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  /// Screen / section title (was fontSize 24).
  static TextStyle get screenTitle => GoogleFonts.poppins(
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  /// Section sub-heading (was fontSize 20, e.g. "Quick Actions").
  static TextStyle get sectionTitle => GoogleFonts.poppins(
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  /// Card / list-item title (was fontSize 18–19).
  static TextStyle get cardTitle => GoogleFonts.poppins(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  /// Emphasised body text (was fontSize 16).
  static TextStyle get bodyLarge => GoogleFonts.poppins(
        fontSize: 16.sp,
        color: AppColors.textPrimary,
      );

  /// Default body text (was fontSize 14).
  static TextStyle get body => GoogleFonts.poppins(
        fontSize: 14.sp,
        color: AppColors.textPrimary,
      );

  /// Button / emphasised label text.
  static TextStyle get label => GoogleFonts.poppins(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
      );

  /// Small caption / metadata (was fontSize 10–13).
  static TextStyle get caption => GoogleFonts.poppins(
        fontSize: 12.sp,
        color: AppColors.textMuted,
      );
}
