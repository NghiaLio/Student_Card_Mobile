import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';

class StudentPhysicalCard extends StatelessWidget {
  const StudentPhysicalCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.onBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(color: AppColors.primary),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingLg,
                  vertical: AppDimensions.spacingMd,
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.school,
                      size: AppDimensions.iconSize,
                      color: AppColors.onPrimary,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Expanded(
                      child: Text(
                        CardStrings.cardBrandLabel,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.contactless,
                      size: AppDimensions.iconSize,
                      color: AppColors.onPrimary,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: AppDimensions.cardPhotoWidth,
                        height: AppDimensions.cardPhotoHeight,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMd,
                          ),
                          border: Border.all(
                            color: AppColors.outline.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: AppDimensions.iconSizeLg,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              CardStrings.cardName,
                              style: AppTextStyles.titleLg.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                            Text(
                              CardStrings.cardStudentId,
                              style: AppTextStyles.monoMd.copyWith(
                                color: AppColors.primaryContainer,
                              ),
                            ),
                            Text(
                              CardStrings.cardMajor,
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.surfaceDim,
                              ),
                            ),
                            Text(
                              CardStrings.cardCohort,
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.surfaceDim,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: AppDimensions.iconButtonSize,
                        height: AppDimensions.cardChipHeight,
                        decoration: BoxDecoration(
                          color: AppColors.warningContainer,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusSm,
                          ),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Icon(
                          Icons.memory,
                          size: AppDimensions.iconSize,
                          color: AppColors.onWarningContainer,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppDimensions.spacingSm,
                    ),
                    child: Divider(
                      color: AppColors.surface.withValues(alpha: 0.2),
                      thickness: AppDimensions.outlineWidth,
                    ),
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          CardStrings.cardSerial,
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.surfaceDim,
                          ),
                        ),
                      ),
                      Text(
                        CardStrings.cardChipType,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
