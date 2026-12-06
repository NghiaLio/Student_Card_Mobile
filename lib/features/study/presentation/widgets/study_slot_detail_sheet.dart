import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

abstract final class StudySlotDetailSheet {
  static Future<void> show(BuildContext context, ScheduleItem item) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(item.subjectName, style: AppTextStyles.titleLg),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                '${AppFormatters.formatDateVi(item.date)} · ${item.timeRange}',
                style: AppTextStyles.monoMd.copyWith(
                  color: AppColors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                item.metaLine,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      label: StudyStrings.scheduleSlotDeleteAction,
                      icon: Icons.delete_outline,
                      variant: AppButtonVariant.destructive,
                      expanded: true,
                      onPressed: () async {
                        Navigator.of(sheetContext).pop();
                        final ok = await showAppConfirmDialog(
                          context: context,
                          title: StudyStrings.scheduleSlotDeleteTitle,
                          message: StudyStrings.scheduleSlotDeleteMessage,
                          confirmLabel: StudyStrings.scheduleSlotDeleteAction,
                          destructive: true,
                        );
                        if (ok && context.mounted) {
                          context.read<StudyCubit>().deleteSchedule(item.id);
                          showAppSnackBar(context, 'Đã xóa khỏi lịch');
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: StudyStrings.scheduleSlotEditAction,
                      icon: Icons.edit_outlined,
                      expanded: true,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        context.push(AppRoutes.scheduleForm, extra: item);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
