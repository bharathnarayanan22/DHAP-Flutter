import 'package:flutter/material.dart';

/// Centralized color tokens for the DHAP app.
///
/// These replace the navy/blue palette that was previously hardcoded as
/// `Color(0xFF...)` literals (and redefined as local `const Color` fields)
/// across ~40 files.
///
/// Near-duplicate blues (`0xFF4A90E2`, `0xFF1E88E5`, `0xFF0958B1`,
/// `0xFF0072CD`) are collapsed into [accent]; the near-duplicate green
/// `0xFF4CAF50` into [success].
abstract final class AppColors {
  const AppColors._();

  /// Brand navy — app bars, primary buttons, headings.
  static const Color primary = Color(0xFF0A2744);

  /// Darker navy variant.
  static const Color primaryDark = Color(0xFF001F3F);

  /// Accent blue — links, secondary actions, highlights.
  static const Color accent = Color(0xFF42A5F5);

  /// Light blue surface tint (chips, info banners).
  static const Color accentSurface = Color(0xFFE3F2FD);

  /// Success green — completed states, confirmations.
  static const Color success = Color(0xFF66BB6A);

  /// Warning amber — pending / caution states.
  static const Color warning = Color(0xFFFFC107);

  /// Danger red — errors, destructive actions.
  static const Color danger = Color(0xFFE53935);

  /// Neutral grey — disabled, secondary text/icons.
  static const Color neutral = Color(0xFF9E9E9E);

  /// Neutral page background (was `Colors.grey[200]` on most scaffolds).
  static const Color scaffoldBackground = Color(0xFFEEEEEE);
}
