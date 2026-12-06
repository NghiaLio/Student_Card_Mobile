import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grading_config_data.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/gpa_scale_rules_table.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GpaConfigPage extends StatefulWidget {
  const GpaConfigPage({super.key});

  @override
  State<GpaConfigPage> createState() => _GpaConfigPageState();
}

class _GpaConfigPageState extends State<GpaConfigPage> {
  String _scalePreset = StudyGradingConfigData.scalePresetOptions.first;
  String _scale = StudyGradingConfigData.scaleOptions.first;
  String _weight = StudyGradingConfigData.weightOptions.first;
  String _retake = StudyGradingConfigData.retakeOptions.first;
  String _rounding = StudyGradingConfigData.roundingOptions.first;
  bool _includeFailed = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(StudyKeys.gpaConfigScreen),
            title: StudyStrings.gpaConfigTitle,
            subtitle: StudyStrings.gpaConfigSubtitle,
            onBack: () => context.pop(),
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
                  _buildGeneralSection(),
                  const SizedBox(height: AppDimensions.spacingXl),
                  _buildRulesSection(context),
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
          child: AppButton(
            key: const ValueKey<String>(StudyKeys.gpaConfigSaveButton),
            label: StudyStrings.gpaConfigSave,
            expanded: true,
            onPressed: () {
              // TODO(student-card-team): call PUT /api/students/{id}/grading-config
              // and refetch GPA when the API client is wired.
              context.pop();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralSection() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            StudyStrings.gpaConfigGeneralTitle,
            style: AppTextStyles.titleLg,
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: <Widget>[
              Expanded(
                child: AppSelectField(
                  label: StudyStrings.gpaConfigScalePresetLabel,
                  value: _scalePreset,
                  items: StudyGradingConfigData.scalePresetOptions,
                  onChanged: (value) =>
                      setState(() => _scalePreset = value ?? _scalePreset),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: AppSelectField(
                  label: StudyStrings.gpaConfigScaleLabel,
                  value: _scale,
                  items: StudyGradingConfigData.scaleOptions,
                  onChanged: (value) =>
                      setState(() => _scale = value ?? _scale),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppSelectField(
            label: StudyStrings.gpaConfigWeightLabel,
            value: _weight,
            items: StudyGradingConfigData.weightOptions,
            onChanged: (value) => setState(() => _weight = value ?? _weight),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              Expanded(
                child: AppSelectField(
                  label: StudyStrings.gpaConfigRetakeLabel,
                  value: _retake,
                  items: StudyGradingConfigData.retakeOptions,
                  onChanged: (value) =>
                      setState(() => _retake = value ?? _retake),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: AppSelectField(
                  label: StudyStrings.gpaConfigRoundingLabel,
                  value: _rounding,
                  items: StudyGradingConfigData.roundingOptions,
                  onChanged: (value) =>
                      setState(() => _rounding = value ?? _rounding),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: AppDimensions.spacingMd),
            child: Divider(height: AppDimensions.outlineWidth),
          ),
          Semantics(
            container: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Flexible(
                  child: Text(
                    StudyStrings.gpaConfigIncludeFailed,
                    style: AppTextStyles.bodyMd,
                  ),
                ),
                Checkbox(
                  key: const ValueKey<String>(
                    '${StudyKeys.gpaConfigScreen}.include_failed',
                  ),
                  value: _includeFailed,
                  onChanged: (value) =>
                      setState(() => _includeFailed = value ?? _includeFailed),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            const Text(
              StudyStrings.gpaConfigRulesTitle,
              style: AppTextStyles.titleLg,
            ),
            TextButton(
              key: const ValueKey<String>(StudyKeys.gpaConfigAddLevelButton),
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onPrimaryContainer,
                textStyle: AppTextStyles.labelSm,
              ),
              child: const Text(StudyStrings.gpaConfigAddLevel),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        const GpaScaleRulesTable(),
      ],
    );
  }
}
