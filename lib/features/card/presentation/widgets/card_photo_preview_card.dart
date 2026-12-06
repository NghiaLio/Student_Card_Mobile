import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardPhotoPreviewCard extends StatelessWidget {
  const CardPhotoPreviewCard({
    required this.photoPath,
    required this.hasPhoto,
    required this.sizeLabel,
    required this.onPick,
    this.photoBytes,
    super.key,
  });

  final String? photoPath;
  final Uint8List? photoBytes;
  final bool hasPhoto;
  final String sizeLabel;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final memoryBytes = hasPhoto ? photoBytes : null;
    final file = photoPath != null ? File(photoPath!) : null;

    return Semantics(
      container: true,
      label: CardStrings.photoPreviewSemanticLabel,
      child: AppCard(
        child: Column(
          children: <Widget>[
            Container(
              width: AppDimensions.photoPreviewWidth,
              height: AppDimensions.photoPreviewHeight,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: memoryBytes != null
                  ? Image.memory(memoryBytes, fit: BoxFit.cover)
                  : (hasPhoto && file != null
                        ? Image.file(
                            file,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _photoPlaceholder(),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(
                                hasPhoto ? Icons.person : Icons.no_photography,
                                size: AppDimensions.iconSizeXl,
                                color: AppColors.onSurfaceVariant,
                              ),
                              const SizedBox(height: AppDimensions.spacingSm),
                              Text(
                                hasPhoto
                                    ? CardStrings.photoCurrentLabel
                                    : CardStrings.photoEmptyLabel,
                                style: AppTextStyles.labelSm,
                              ),
                            ],
                          )),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppBadge(label: sizeLabel),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  CardStrings.photoDimensions,
                  style: AppTextStyles.monoMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            AppButton(
              key: const ValueKey<String>(CardKeys.photoPickButton),
              label: CardStrings.photoPickAction,
              icon: Icons.photo_camera,
              variant: AppButtonVariant.secondary,
              expanded: true,
              onPressed: onPick,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            const Text(
              CardStrings.photoNote,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm,
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoPlaceholder() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      Icon(
        hasPhoto ? Icons.person : Icons.no_photography,
        size: AppDimensions.iconSizeXl,
        color: AppColors.onSurfaceVariant,
      ),
      const SizedBox(height: AppDimensions.spacingSm),
      Text(
        hasPhoto ? CardStrings.photoCurrentLabel : CardStrings.photoEmptyLabel,
        style: AppTextStyles.labelSm,
      ),
    ],
  );
}
