import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grading_config_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/gpa_scale_rules_table.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GpaConfigPage extends StatelessWidget {
  const GpaConfigPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<StudyCubit>(
      child: _GpaConfigView(),
    );
  }
}

class _GpaConfigView extends StatefulWidget {
  const _GpaConfigView();

  @override
  State<_GpaConfigView> createState() => _GpaConfigViewState();
}

class _GpaConfigViewState extends State<_GpaConfigView> {
  Future<void> _onAddLevel() async {
    final formKey = GlobalKey<FormState>();
    final fromCtrl = TextEditingController(text: '7.0');
    final letterCtrl = TextEditingController(text: 'B');
    final scale4Ctrl = TextEditingController(text: '3.0');
    var pass = true;
    final cubit = context.read<StudyCubit>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            StudyStrings.gpaRuleAddTitle,
            style: AppTextStyles.titleLg,
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppTextField(
                  label: StudyStrings.gpaRuleFromLabel,
                  controller: fromCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: StudyCubit.validateGpaScoreInput,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                AppTextField(
                  label: StudyStrings.gpaRuleLetterLabel,
                  controller: letterCtrl,
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? StudyStrings.gpaRuleLetterError
                      : null,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                AppTextField(
                  label: StudyStrings.gpaRuleScale4Label,
                  controller: scale4Ctrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: StudyCubit.validateGpaScaleInput,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: pass,
                  title: const Text(
                    StudyStrings.gpaRulePassLabel,
                    style: AppTextStyles.bodyMd,
                  ),
                  onChanged: (v) => setDialogState(() => pass = v ?? pass),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(StudyStrings.cancelAction),
            ),
            TextButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final error = cubit.addGpaRuleFromInput(
                  minScore: fromCtrl.text,
                  letter: letterCtrl.text,
                  scale4: scale4Ctrl.text,
                  pass: pass,
                );
                if (error != null) {
                  showAppSnackBar(context, error, isError: true);
                  return;
                }
                Navigator.of(dialogContext).pop();
              },
              child: const Text(StudyStrings.gpaRuleAddButton),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyCubit>().state;
    final cubit = context.read<StudyCubit>();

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
                  _buildGeneralSection(state, cubit),
                  const SizedBox(height: AppDimensions.spacingXl),
                  _buildRulesSection(context, state, cubit),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomBar(
        child: AppButton(
          key: const ValueKey<String>(StudyKeys.gpaConfigSaveButton),
          label: StudyStrings.gpaConfigSave,
          expanded: true,
          onPressed: () {
            showAppSnackBar(
              context,
              'Đã lưu công thức & tính lại GPA (${state.formattedGpa4})',
              isSuccess: true,
            );
            context.pop();
          },
        ),
      ),
    );
  }

  Widget _buildGeneralSection(StudyState state, StudyCubit cubit) {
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
                  value: state.scalePreset,
                  items: StudyGradingConfigData.scalePresetOptions,
                  onChanged: (value) => cubit.updateGpaConfig(
                    scalePreset: value,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: AppSelectField(
                  label: StudyStrings.gpaConfigScaleLabel,
                  value: state.scale,
                  items: StudyGradingConfigData.scaleOptions,
                  onChanged: (value) => cubit.updateGpaConfig(scale: value),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppSelectField(
            label: StudyStrings.gpaConfigWeightLabel,
            value: state.weight,
            items: StudyGradingConfigData.weightOptions,
            onChanged: (value) => cubit.updateGpaConfig(weight: value),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              Expanded(
                child: AppSelectField(
                  label: StudyStrings.gpaConfigRetakeLabel,
                  value: state.retake,
                  items: StudyGradingConfigData.retakeOptions,
                  onChanged: (value) => cubit.updateGpaConfig(retake: value),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: AppSelectField(
                  label: StudyStrings.gpaConfigRoundingLabel,
                  value: state.rounding,
                  items: StudyGradingConfigData.roundingOptions,
                  onChanged: (value) => cubit.updateGpaConfig(rounding: value),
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
                  value: state.includeFailed,
                  onChanged: (value) => cubit.updateGpaConfig(
                    includeFailed: value ?? state.includeFailed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesSection(
    BuildContext context,
    StudyState state,
    StudyCubit cubit,
  ) {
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
              onPressed: _onAddLevel,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onPrimaryContainer,
                textStyle: AppTextStyles.labelSm,
              ),
              child: const Text(StudyStrings.gpaConfigAddLevel),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        GpaScaleRulesTable(
          rules: state.gpaRules,
          onRemoveRule: cubit.removeGpaRule,
        ),
      ],
    );
  }
}
