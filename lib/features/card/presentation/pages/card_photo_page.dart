import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardPhotoPage extends StatefulWidget {
  const CardPhotoPage({super.key});

  @override
  State<CardPhotoPage> createState() => _CardPhotoPageState();
}

class _CardPhotoPageState extends State<CardPhotoPage> {
  final TextEditingController _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(CardKeys.photoScreen),
            title: CardStrings.photoTitle,
            subtitle: CardStrings.photoSubtitle,
            onBack: () => context.pop(),
          ),
          const Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _PhotoPreviewCard(),
                  SizedBox(height: AppDimensions.spacingXl),
                  _PinConfirmCard(),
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
                  key: const ValueKey<String>(CardKeys.photoDeleteButton),
                  label: CardStrings.photoDelete,
                  variant: AppButtonVariant.destructive,
                  expanded: true,
                  onPressed: () {
                    // TODO(student-card-team): call DELETE /api/cards/{cardId}/photo.
                    context.pop();
                  },
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>(CardKeys.photoUpdateButton),
                  label: CardStrings.photoUpdate,
                  expanded: true,
                  onPressed: () {
                    // TODO(student-card-team): call PUT /api/cards/{cardId}/photo
                    // with the compressed JPEG and 6-digit PIN.
                    context.pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoPreviewCard extends StatelessWidget {
  const _PhotoPreviewCard();

  void _onPick() {
    // TODO(student-card-team): open image picker, then compress to
    // 180x240 JPEG <= 15 KB before uploading.
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: CardStrings.photoPreviewSemanticLabel,
      child: AppCard(
        child: Column(
          children: <Widget>[
            Container(
              width: AppDimensions.photoPreviewWidth,
              height: AppDimensions.photoPreviewHeight,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.person,
                    size: AppDimensions.iconSizeXl,
                    color: AppColors.onSurfaceVariant,
                  ),
                  SizedBox(height: AppDimensions.spacingSm),
                  Text(
                    CardStrings.photoCurrentLabel,
                    style: AppTextStyles.labelSm,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const AppBadge(label: CardStrings.photoSizeBadge),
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
              onPressed: _onPick,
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
}

class _PinConfirmCard extends StatelessWidget {
  const _PinConfirmCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(CardStrings.photoPinTitle, style: AppTextStyles.labelLg),
          SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: ValueKey<String>(CardKeys.photoPinInput),
            hintText: CardStrings.pinChangeHint,
            semanticLabel: CardStrings.photoPinSemanticLabel,
            keyboardType: TextInputType.number,
            obscureText: true,
            style: AppTextStyles.monoMd,
            maxLength: CardStrings.pinLength.length,
          ),
          SizedBox(height: AppDimensions.spacingSm),
          Text(CardStrings.photoPinNote, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}
