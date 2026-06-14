import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/core/theme/app_spacing.dart';
import 'package:dhap_flutter_project/core/theme/app_text_styles.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/chart_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bar chart of resource request quantities. Data is a list of
/// `{label, value, color}` maps (built by the coordinator dashboard); the
/// signature is unchanged so the call site needs no edits.
class ResourceRequestBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final String unitLabel;

  const ResourceRequestBarChart({
    super.key,
    required this.data,
    required this.unitLabel,
  });

  double get _maxAmount => data.fold(
        0.0,
        (max, item) =>
            max > (item['value'] as num) ? max : (item['value'] as num).toDouble(),
      );

  @override
  Widget build(BuildContext context) {
    final maxAmount = _maxAmount;
    // Headroom above the tallest bar so value labels/tooltips have room.
    final maxY = maxAmount <= 0 ? 1.0 : maxAmount * 1.25;

    return ChartCard(
      icon: Icons.bar_chart_rounded,
      title: 'Resource Request Quantity',
      child: SizedBox(
        height: 200.h,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            alignment: BarChartAlignment.spaceAround,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => Colors.white,
                getTooltipItem: (group, _, rod, __) {
                  final label = data[group.x]['label'] as String;
                  return BarTooltipItem(
                    '$label\n',
                    AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors
                          .chartPalette[group.x % AppColors.chartPalette.length],
                    ),
                    children: [
                      TextSpan(
                        text: '${rod.toY.toInt()} $unitLabel',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 34.h,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= data.length) return const SizedBox();
                    return Padding(
                      padding: EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        data[i]['label'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxY / 4,
              getDrawingHorizontalLine: (_) => FlLine(
                color: Colors.white.withValues(alpha: 0.12),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(data.length, (i) {
              final value = (data[i]['value'] as num).toDouble();
              final color =
                  AppColors.chartPalette[i % AppColors.chartPalette.length];
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: value,
                    width: 18.w,
                    color: color,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(6.r),
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ],
              );
            }),
          ),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }
}
