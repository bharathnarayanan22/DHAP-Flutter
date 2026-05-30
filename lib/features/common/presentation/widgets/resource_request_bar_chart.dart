import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color successColor = AppColors.success;
const Color warningColor = AppColors.warning;
const Color infoColor = AppColors.neutral;
const Color secondaryAccentColor = AppColors.accent;

class ResourceRequestBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final String unitLabel;

  const ResourceRequestBarChart({super.key, required this.data, required this.unitLabel});

  double get maxAmount => data.fold(0.0, (max, item) => max > item['value'] ? max : item['value'].toDouble());

  @override
  Widget build(BuildContext context) {
    final chartMaxAmount = maxAmount;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          const BoxShadow(
            color: Colors.grey,
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.bar_chart, color: primaryColor, size: 24),
                SizedBox(width: 8),
                Text(
                  'Resource Request Quantity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: SizedBox(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: data.map((item) {
                  final double barHeightFactor = item['value'] / chartMaxAmount;
                  final barColor = item['color'] as Color;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            item['value'].toString(),
                            style: const TextStyle(fontSize: 12, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Container(
                              alignment: Alignment.bottomCenter,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return Container(
                                    height: constraints.maxHeight * barHeightFactor * 0.9,
                                    decoration: BoxDecoration(
                                      color: barColor,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item['label'] as String,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}