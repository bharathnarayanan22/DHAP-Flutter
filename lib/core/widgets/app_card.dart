import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The app's canonical two-section card: a colored (primary by default) header
/// over a white body, both rounded to the same radius. Replaces the
/// hand-rolled `Card`/`Container(BoxDecoration…)` header+body pattern repeated
/// across `dashboard_cards.dart`, `task_card.dart`, `resource_card.dart`,
/// `my_task_card.dart`, `avail_task_card.dart`, `requests_card.dart`, etc.
///
/// Picks up elevation, shadow, radius and clipping from the global `cardTheme`.
class AppCard extends StatelessWidget {
  /// Header content, laid out on [headerColor]. Text/icons should be white.
  final Widget header;

  /// Body content, laid out on white.
  final Widget body;

  final Color headerColor;
  final EdgeInsetsGeometry headerPadding;
  final EdgeInsetsGeometry bodyPadding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.header,
    required this.body,
    this.headerColor = AppColors.primary,
    EdgeInsetsGeometry? headerPadding,
    EdgeInsetsGeometry? bodyPadding,
    this.margin,
    this.onTap,
  })  : headerPadding = headerPadding ?? const _DefaultPad(),
        bodyPadding = bodyPadding ?? const _DefaultPad();

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: headerColor,
          padding: headerPadding is _DefaultPad
              ? EdgeInsets.all(AppSpacing.lg)
              : headerPadding,
          child: header,
        ),
        Padding(
          padding: bodyPadding is _DefaultPad
              ? EdgeInsets.all(AppSpacing.lg)
              : bodyPadding,
          child: body,
        ),
      ],
    );

    return Card(
      margin: margin,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, child: content),
    );
  }
}

/// Sentinel so callers can omit padding and get the [AppSpacing]-scaled default
/// (which can't be a `const` value because screenutil scales at runtime).
class _DefaultPad extends EdgeInsets {
  const _DefaultPad() : super.fromLTRB(0, 0, 0, 0);
}
