import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Spacing, icon-size and corner-radius tokens.
///
/// Consolidates the many hardcoded paddings, `SizedBox` gaps, `Icon(size:)`
/// values and `BorderRadius.circular(...)` literals scattered across the UI.
///
/// Values are scaled with `flutter_screenutil`'s `.r` (min-ratio) so spacing,
/// icons and radii shrink/grow proportionally with the device. They are
/// therefore exposed as getters (not `const`).
abstract final class AppSpacing {
  const AppSpacing._();

  // Spacing scale (logical pixels at the 375x812 design baseline).
  static double get xs => 4.r;
  static double get sm => 8.r;
  static double get md => 12.r;
  static double get lg => 16.r;
  static double get xl => 24.r;
  static double get xxl => 32.r;

  // Icon sizes.
  static double get iconSm => 16.r;
  static double get iconMd => 20.r;
  static double get iconLg => 24.r;

  // Corner radii.
  static double get radiusSm => 8.r;
  static double get radiusMd => 12.r;
  static double get radiusLg => 16.r;
}
