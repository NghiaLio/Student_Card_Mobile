import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class AiImportPreviewSection extends StatelessWidget {
  const AiImportPreviewSection({
    required this.selectedRows,
    required this.onToggle,
    super.key,
  });

  final Set<int> selectedRows;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: StudyStrings.aiImportPreviewSemanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  StudyAiImportData.previewTitle,
                  style: AppTextStyles.titleLg,
                ),
              ),
              AppBadge(label: StudyAiImportData.validBadge),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          for (final (int index, AiImportPreviewRecord row)
              in StudyAiImportData.rows.indexed) ...<Widget>[
            _PreviewRowCard(
              rowKey: ValueKey<String>(
                '${StudyKeys.aiImportRowCheckbox}$index',
              ),
              record: row,
              checked: selectedRows.contains(index),
              onToggle: () => onToggle(index),
            ),
            if (index < StudyAiImportData.rows.length - 1)
              const SizedBox(height: AppDimensions.spacingSm),
          ],
        ],
      ),
    );
  }
}

class _PreviewRowCard extends StatelessWidget {
  const _PreviewRowCard({
    required this.rowKey,
    required this.record,
    required this.checked,
    required this.onToggle,
  });

  final Key rowKey;
  final AiImportPreviewRecord record;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onToggle,
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: Row(
        children: <Widget>[
          Checkbox(
            key: rowKey,
            value: checked,
            activeColor: AppColors.primary,
            onChanged: (_) => onToggle(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(record.name, style: AppTextStyles.labelLg),
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Text(
                      StudyAiImportData.newBadge,
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spacingXs),
                Text(
                  record.meta,
                  style: AppTextStyles.monoMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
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
