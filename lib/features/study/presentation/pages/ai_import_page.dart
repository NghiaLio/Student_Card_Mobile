import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class AiImportPage extends StatefulWidget {
  const AiImportPage({super.key});

  @override
  State<AiImportPage> createState() => _AiImportPageState();
}

class _AiImportPageState extends State<AiImportPage> {
  late final Set<int> _selectedRows = <int>{
    for (int i = 0; i < StudyAiImportData.rows.length; i++) i,
  };

  void _onChangeFile() {
    // TODO(student-card-team): open file picker for a new schedule image,
    // then call POST /api/schedules/import to get a fresh preview.
  }

  void _onCancel() {
    context.pop();
  }

  void _onConfirm() {
    // TODO(student-card-team): call POST /api/schedules/import/commit with
    // the checked rows, semester HK2 · 2025–2026 and mode "Thay thế cũ".
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(StudyKeys.aiImportScreen),
            title: StudyStrings.aiImportTitle,
            subtitle: StudyStrings.aiImportSubtitle,
            onBack: _onCancel,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _UploadSummaryCard(onChangeFile: _onChangeFile),
                  const SizedBox(height: AppDimensions.spacingXl),
                  _PreviewSection(
                    selectedRows: _selectedRows,
                    onToggle: (index) => setState(() {
                      if (_selectedRows.contains(index)) {
                        _selectedRows.remove(index);
                      } else {
                        _selectedRows.add(index);
                      }
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingMd,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(StudyKeys.aiImportCancelButton),
                  label: StudyStrings.aiImportCancel,
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressed: _onCancel,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>(StudyKeys.aiImportConfirmButton),
                  label: StudyStrings.aiImportConfirm,
                  expanded: true,
                  onPressed: _onConfirm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadSummaryCard extends StatelessWidget {
  const _UploadSummaryCard({required this.onChangeFile});

  final VoidCallback onChangeFile;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.description,
                size: AppDimensions.iconSizeLg,
                color: AppColors.onPrimaryContainer,
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      StudyAiImportData.fileName,
                      style: AppTextStyles.labelLg,
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      StudyAiImportData.quotaNote,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const ValueKey<String>(StudyKeys.aiImportChangeFileButton),
                onPressed: onChangeFile,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onPrimaryContainer,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  StudyStrings.aiImportChangeFile,
                  style: AppTextStyles.labelSm,
                ),
              ),
            ],
          ),
          const Divider(height: AppDimensions.spacingLg * 2),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      StudyAiImportData.semesterLabel,
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    const Text(
                      StudyAiImportData.semesterValue,
                      style: AppTextStyles.labelLg,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      StudyAiImportData.modeLabel,
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    const Text(
                      StudyAiImportData.modeValue,
                      style: AppTextStyles.labelLg,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewSection extends StatelessWidget {
  const _PreviewSection({required this.selectedRows, required this.onToggle});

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
          for (final (int index, AiImportPreviewRecord row) in StudyAiImportData
              .rows
              .indexed) ...<Widget>[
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
