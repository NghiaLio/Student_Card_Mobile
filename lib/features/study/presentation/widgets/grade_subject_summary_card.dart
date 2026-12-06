import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/data/study_grade_detail_data.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradeSubjectSummaryCard extends StatelessWidget {
  const GradeSubjectSummaryCard({
    this.codeLine = StudyGradeDetailData.codeLine,
    this.courseName = StudyGradeDetailData.courseName,
    this.badgeLabel = StudyGradeDetailData.badgeLabel,
    this.pass = true,
    this.finalScore = StudyGradeDetailData.finalScore,
    this.gpaScore = StudyGradeDetailData.gpaScore,
    super.key,
  });

  final String codeLine;
  final String courseName;
  final String badgeLabel;
  final bool pass;
  final String finalScore;
  final String gpaScore;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      codeLine,
                      style: AppTextStyles.monoMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    Text(
                      courseName,
                      style: AppTextStyles.headlineMd,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              AppBadge(
                label: badgeLabel,
                tone: pass ? AppBadgeTone.success : AppBadgeTone.error,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: AppDimensions.spacingLg),
            child: Divider(height: AppDimensions.outlineWidth),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.spacingMd),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _ScoreMetric(
                    label: StudyGradeDetailData.finalLabel,
                    value: finalScore,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: _ScoreMetric(
                    label: StudyGradeDetailData.gpaLabel,
                    value: gpaScore,
                    valueColor: AppColors.onPrimaryContainer,
                    alignEnd: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreMetric extends StatelessWidget {
  const _ScoreMetric({
    required this.label,
    required this.value,
    this.valueColor,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.bodySm),
        const SizedBox(height: AppDimensions.spacingXs),
        Text(
          value,
          style: AppTextStyles.displayLgMobile.copyWith(
            color: valueColor,
            fontFamily: AppFonts.monoFallback,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
