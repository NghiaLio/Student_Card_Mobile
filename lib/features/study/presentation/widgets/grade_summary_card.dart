import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/data/study_grades_data.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradeSummaryCard extends StatelessWidget {
  const GradeSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: StudyStrings.gpaSemanticTitle,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        StudyGradesData.cumulativeLabel,
                        style: AppTextStyles.bodySm,
                      ),
                      Text(
                        StudyGradesData.cumulativeValue,
                        style: AppTextStyles.displayLgMobile.copyWith(
                          fontFamily: AppFonts.monoFallback,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    const Text(
                      StudyGradesData.creditsLabel,
                      style: AppTextStyles.bodySm,
                    ),
                    Text(
                      StudyGradesData.creditsValue,
                      style: AppTextStyles.monoMd.copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: AppDimensions.spacingMd),
              child: Divider(height: AppDimensions.outlineWidth),
            ),
            const Row(
              children: <Widget>[
                Expanded(
                  child: _SummaryMetric(
                    label: StudyGradesData.scale10Label,
                    value: StudyGradesData.scale10Value,
                  ),
                ),
                SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: _SummaryMetric(
                    label: StudyGradesData.semester2Label,
                    value: StudyGradesData.semester2Value,
                    valueColor: AppColors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.bodySm),
        const SizedBox(height: AppDimensions.spacingXs),
        Text(
          value,
          style: AppTextStyles.monoMd.copyWith(
            color: valueColor,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
