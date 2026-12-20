import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';

class StudentPhysicalCard extends StatelessWidget {
  const StudentPhysicalCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocScope<CardCubit>(
      child: BlocBuilder<CardCubit, CardState>(
        builder: (context, state) {
          final cardLabel = state.studentId.isNotEmpty
              ? 'Thẻ sinh viên ${state.studentName}, mã ${state.studentId}'
              : 'Thẻ sinh viên';
          return Semantics(
            container: true,
            label: cardLabel,
            child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary,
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
                            _CardPhotoBox(
                              hasPhoto: state.hasPhoto,
                              photoPath: state.photoPath,
                              photoBytes: state.photoBytes,
                            ),
                            const SizedBox(width: AppDimensions.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    state.studentName,
                                    style: AppTextStyles.titleLg.copyWith(
                                      color: AppColors.surface,
                                    ),
                                  ),
                                  Text(
                                    state.studentId,
                                    style: AppTextStyles.monoMd.copyWith(
                                      color: AppColors.primaryContainer,
                                    ),
                                  ),
                                  Text(
                                    state.cardMajorLine,
                                    style: AppTextStyles.bodySm.copyWith(
                                      color: AppColors.surfaceDim,
                                    ),
                                  ),
                                  Text(
                                    state.cohort,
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
                                  color: AppColors.warning.withValues(
                                    alpha: 0.4,
                                  ),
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
                                state.serial,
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
            ),
          );
        },
      ),
    );
  }
}

class _CardPhotoBox extends StatelessWidget {
  const _CardPhotoBox({
    required this.hasPhoto,
    required this.photoPath,
    required this.photoBytes,
  });

  final bool hasPhoto;
  final String? photoPath;
  final Uint8List? photoBytes;

  Widget _photoPlaceholder() => Icon(
    hasPhoto ? Icons.person : Icons.no_photography_outlined,
    size: AppDimensions.iconSizeLg,
    color: AppColors.onSurfaceVariant,
  );

  @override
  Widget build(BuildContext context) {
    final memoryBytes = hasPhoto ? photoBytes : null;
    final file = photoPath != null ? File(photoPath!) : null;

    return Container(
      width: AppDimensions.cardPhotoWidth,
      height: AppDimensions.cardPhotoHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: AppColors.outline.withValues(alpha: 0.4),
        ),
      ),
      child: memoryBytes != null
          ? Image.memory(memoryBytes, fit: BoxFit.cover)
          : (hasPhoto && file != null
                ? Image.file(
                    file,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _photoPlaceholder(),
                  )
                : Icon(
                    hasPhoto ? Icons.person : Icons.no_photography_outlined,
                    size: AppDimensions.iconSizeLg,
                    color: AppColors.onSurfaceVariant,
                  )),
    );
  }
}
