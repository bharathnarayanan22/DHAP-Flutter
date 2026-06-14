import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// An icon + text row used throughout cards (locations, counts, metadata).
/// Replaces the `Row(children: [Icon(...), SizedBox(...), Text(...)])` pattern
/// repeated 30+ times.
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  /// Optional bold leading label rendered before [text] (e.g. "Volunteers: ").
  final String? label;

  /// Foreground color for icon + text (defaults to muted body text). Pass
  /// `Colors.white` on dark/primary headers.
  final Color? color;

  final int maxLines;

  const InfoRow({
    super.key,
    required this.icon,
    required this.text,
    this.label,
    this.color,
    this.maxLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    final fg = color ?? AppColors.textMuted;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: AppSpacing.iconMd),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: RichText(
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: AppTextStyles.body.copyWith(color: fg),
                children: [
                  if (label != null)
                    TextSpan(
                      text: label,
                      style: AppTextStyles.body.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
