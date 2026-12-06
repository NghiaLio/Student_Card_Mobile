import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GpaTrendChartCard extends StatelessWidget {
  const GpaTrendChartCard({required this.points, super.key});

  final List<SemesterGpaPoint> points;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  StudyStrings.gpaTrendTitle,
                  style: AppTextStyles.labelLg,
                ),
              ),
              Text(
                StudyStrings.gpaTrendUnit,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          if (points.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.spacingLg,
              ),
              child: Text(
                StudyStrings.gpaTrendEmpty,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            )
          else
            SizedBox(
              height: AppDimensions.chartHeight,
            child: LineChart(
              LineChartData(
                minY: 2.5,
                maxY: 4,
                gridData: FlGridData(
                  horizontalInterval: 0.5,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: AppColors.outlineVariant,
                    strokeWidth: AppDimensions.outlineWidth,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: AppDimensions.closeButtonSize,
                      interval: 0.5,
                      getTitlesWidget: (value, _) => Text(
                        value.toStringAsFixed(1),
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(
                            top: AppDimensions.chartAxisPadding,
                          ),
                          child: Text(
                            points[idx].label,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: AppDimensions.calendarMarkerOffset,
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                    spots: <FlSpot>[
                      for (final (int i, point) in points.indexed)
                        FlSpot(i.toDouble(), point.gpa),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
