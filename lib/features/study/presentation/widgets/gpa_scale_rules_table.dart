import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/data/study_grading_config_data.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GpaScaleRulesTable extends StatelessWidget {
  const GpaScaleRulesTable({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          Container(
            color: AppColors.surfaceContainer,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingLg,
              vertical: AppDimensions.spacingSm,
            ),
            child: const Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    StudyStrings.gpaConfigColFrom,
                    style: AppTextStyles.labelSm,
                  ),
                ),
                Expanded(
                  child: Text(
                    StudyStrings.gpaConfigColLetter,
                    style: AppTextStyles.labelSm,
                  ),
                ),
                Expanded(
                  child: Text(
                    StudyStrings.gpaConfigColScale4,
                    style: AppTextStyles.labelSm,
                  ),
                ),
                Expanded(
                  child: Text(
                    StudyStrings.gpaConfigColResult,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.labelSm,
                  ),
                ),
              ],
            ),
          ),
          for (final rule in StudyGradingConfigData.scaleRules) ...<Widget>[
            const Divider(height: AppDimensions.outlineWidth),
            _ScaleRuleRow(rule: rule),
          ],
        ],
      ),
    );
  }
}

class _ScaleRuleRow extends StatelessWidget {
  const _ScaleRuleRow({required this.rule});

  final ScaleRuleRecord rule;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              rule.from,
              style: AppTextStyles.monoMd.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(child: Text(rule.letter, style: AppTextStyles.labelLg)),
          Expanded(
            child: Text(
              rule.scale4,
              style: AppTextStyles.monoMd.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            child: Text(
              rule.result,
              textAlign: TextAlign.right,
              style: AppTextStyles.labelSm.copyWith(
                color: rule.pass ? AppColors.success : AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
