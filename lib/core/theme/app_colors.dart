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

  /// Informational grey-blue — neutral status (e.g. "Pending" in charts).
  static const Color info = Color(0xFF607D8B);

  /// Neutral page background (was `Colors.grey[200]` on most scaffolds).
  static const Color scaffoldBackground = Color(0xFFEEEEEE);

  // --- Neutral surface/text tokens (replace scattered `Colors.grey[100/300/600]`) ---

  /// Muted surface fill — input backgrounds, subtle panels (was grey[100]).
  static const Color surfaceMuted = Color(0xFFF5F5F5);

  /// Hairline borders / dividers (was grey[300] / black12).
  static const Color borderGrey = Color(0xFFE0E0E0);

  /// Muted body text / hints (was grey[600] / black54).
  static const Color textMuted = Color(0xFF6B7280);

  /// Primary text on light surfaces (was black87).
  static const Color textPrimary = Color(0xFF1A1A2E);

  /// Ordered series palette for charts. Tuned to read clearly on the navy
  /// (`primary`) chart background — bright, lightly-saturated hues that contrast
  /// with the dark backdrop (so no navy/dark colors that would blend in).
  static const List<Color> chartPalette = [
    Color(0xFF4FC3F7), // sky blue
    Color(0xFF4DB6AC), // teal
    Color(0xFFFFCA28), // amber
    Color(0xFFFF8A65), // coral
    Color(0xFFBA68C8), // lavender
    Color(0xFF81C784), // light green
  ];
}
