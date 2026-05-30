import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Named text styles mapped from the hardcoded `fontSize` values that were
/// previously sprinkled through the UI (10, 14, 16, 18, 19, 24, 28, 30).
///
/// These intentionally use the default font family so migrating an existing
/// `TextStyle(fontSize: 18, ...)` to a named style does not change typography.
/// (The auth feature keeps its local `GoogleFonts.poppins` styling.)
abstract final class AppTextStyles {
  const AppTextStyles._();

  /// Large page / hero heading (was fontSize 28–30).
  static const TextStyle heading = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );

  /// Screen / section title (was fontSize 24).
  static const TextStyle screenTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  /// Card / list-item title (was fontSize 18–19).
  static const TextStyle cardTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  /// Emphasised body text (was fontSize 16).
  static const TextStyle bodyLarge = TextStyle(fontSize: 16);

  /// Default body text (was fontSize 14).
  static const TextStyle body = TextStyle(fontSize: 14);

  /// Small caption / metadata (was fontSize 10).
  static const TextStyle caption = TextStyle(
    fontSize: 10,
    color: AppColors.neutral,
  );
}
