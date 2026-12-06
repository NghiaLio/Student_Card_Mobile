import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_payload_strip.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardQrPanel extends StatelessWidget {
  const CardQrPanel({
    required this.payload,
    required this.secondsLeft,
    required this.onRefreshTap,
    super.key,
  });

  final String payload;
  final int secondsLeft;
  final VoidCallback onRefreshTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingXl,
          ),
          child: Column(
            children: <Widget>[
              Center(
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.spacingSm),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: QrImageView(
                    data: payload,
                    size: AppDimensions.qrCodeSize,
                    backgroundColor: AppColors.surface,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.onBackground,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.onBackground,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              Text(
                CardStrings.qrHint,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        CardPayloadStrip(
          value: payload,
          valueStyle: AppTextStyles.monoMd,
          action: 'Tự làm mới ${secondsLeft}s',
          onActionTap: onRefreshTap,
        ),
      ],
    );
  }
}
