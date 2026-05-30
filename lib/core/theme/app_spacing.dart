/// Spacing, icon-size and corner-radius tokens.
///
/// Consolidates the many hardcoded paddings, `SizedBox` gaps, `Icon(size:)`
/// values and `BorderRadius.circular(...)` literals scattered across the UI.
abstract final class AppSpacing {
  const AppSpacing._();

  // Spacing scale (logical pixels).
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  // Icon sizes.
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  // Corner radii.
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
}
