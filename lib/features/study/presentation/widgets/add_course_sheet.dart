import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

abstract final class AddCourseSheet {
  static Future<void> show(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final creditsCtrl = TextEditingController(text: '3');
    final scoreCtrl = TextEditingController(text: '8.5');
    final studyCubit = context.read<StudyCubit>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: AppDimensions.pageMargin,
          right: AppDimensions.pageMargin,
          top: AppDimensions.spacingLg,
          bottom:
              MediaQuery.of(sheetContext).viewInsets.bottom +
              AppDimensions.spacingLg,
        ),
        child: SafeArea(
          top: false,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  StudyStrings.addCourseSheetTitle,
                  style: AppTextStyles.titleLg,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                AppTextField(
                  label: StudyStrings.addCourseCodeLabel,
                  controller: codeCtrl,
                  hintText: StudyStrings.addCourseCodeHint,
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? StudyStrings.addCourseCodeError
                      : null,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                AppTextField(
                  label: StudyStrings.addCourseNameLabel,
                  controller: nameCtrl,
                  hintText: StudyStrings.addCourseNameHint,
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? StudyStrings.addCourseNameError
                      : null,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppTextField(
                        label: StudyStrings.addCourseCreditsLabel,
                        controller: creditsCtrl,
                        keyboardType: TextInputType.number,
                        validator: StudyCubit.validateCreditsInput,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Expanded(
                      child: AppTextField(
                        label: StudyStrings.addCourseScoreLabel,
                        controller: scoreCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: StudyCubit.validateScoreInput,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                AppButton(
                  label: StudyStrings.addCourseSubmit,
                  expanded: true,
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final error = studyCubit.addCourseFromInput(
                      code: codeCtrl.text,
                      name: nameCtrl.text,
                      credits: creditsCtrl.text,
                      score10: scoreCtrl.text,
                    );
                    if (error != null) {
                      showAppSnackBar(context, error, isError: true);
                      return;
                    }
                    Navigator.of(sheetContext).pop();
                    showAppSnackBar(
                      context,
                      'Đã thêm môn học & tính lại GPA',
                      isSuccess: true,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
