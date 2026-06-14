import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/core/theme/app_spacing.dart';
import 'package:dhap_flutter_project/core/theme/app_text_styles.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/chart_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Donut chart of task status distribution. Data is a list of
/// `{label, value, color}` maps (built by the coordinator dashboard); the
/// signature is unchanged so the call site needs no edits.
class TaskStatusPieChart extends StatefulWidget {
  final List<Map<String, dynamic>> data;

  const TaskStatusPieChart({super.key, required this.data});

  @override
  State<TaskStatusPieChart> createState() => _TaskStatusPieChartState();
}

class _TaskStatusPieChartState extends State<TaskStatusPieChart> {
  int _touchedIndex = -1;

  double get _total =>
      widget.data.fold(0.0, (sum, item) => sum + (item['value'] as num));

  @override
  Widget build(BuildContext context) {
    final total = _total;

    return ChartCard(
      icon: Icons.pie_chart_rounded,
      title: 'Task Distribution',
      child: SizedBox(
        height: 200.h,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 42.r,
                      startDegreeOffset: -90,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                response?.touchedSection == null) {
                              _touchedIndex = -1;
                              return;
                            }
                            _touchedIndex =
                                response!.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),
                      sections: _sections(total),
                    ),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${total.toInt()}',
                        style: AppTextStyles.screenTitle
                            .copyWith(color: Colors.white),
                      ),
                      Text(
                        'Total',
                        style: AppTextStyles.caption
                            .copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(flex: 4, child: _legend(total)),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _sections(double total) {
    return List.generate(widget.data.length, (i) {
      final item = widget.data[i];
      final value = (item['value'] as num).toDouble();
      final color = AppColors
          .chartPalette[i % AppColors.chartPalette.length];
      final isTouched = i == _touchedIndex;
      final pct = total > 0 ? (value / total * 100) : 0.0;

      return PieChartSectionData(
        color: color,
        value: value <= 0 ? 0.0001 : value, // keep a sliver visible at 0
        title: pct >= 8 ? '${pct.toStringAsFixed(0)}%' : '',
        radius: (isTouched ? 30 : 24).r,
        titleStyle: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    });
  }

  Widget _legend(double total) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(widget.data.length, (i) {
        final item = widget.data[i];
        final value = (item['value'] as num);
        final pct =
            total > 0 ? (value / total * 100).toStringAsFixed(0) : '0';
        final color =
            AppColors.chartPalette[i % AppColors.chartPalette.length];
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 3.h),
          child: Row(
            children: [
              Container(
                width: 10.r,
                height: 10.r,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${item['label']}  ($pct%)',
                  style: AppTextStyles.caption.copyWith(color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
