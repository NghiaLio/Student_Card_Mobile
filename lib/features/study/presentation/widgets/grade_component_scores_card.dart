import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/data/study_grade_detail_data.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradeComponentScoresCard extends StatelessWidget {
  const GradeComponentScoresCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (
            var index = 0;
            index < StudyGradeDetailData.components.length;
            index++
          ) ...<Widget>[
            if (index > 0) const Divider(height: AppDimensions.outlineWidth),
            _ComponentScoreRow(
              record: StudyGradeDetailData.components[index],
            ),
          ],
        ],
      ),
    );
  }
}

class _ComponentScoreRow extends StatelessWidget {
  const _ComponentScoreRow({required this.record});

  final ComponentScoreRecord record;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(record.name, style: AppTextStyles.labelLg),
                Text(
                  record.weight,
                  style: AppTextStyles.bodySm.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Text(
            record.score,
            style: AppTextStyles.monoMd.copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
