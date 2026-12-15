import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class VietQrCodeCard extends StatelessWidget {
  const VietQrCodeCard({
    required this.amountText,
    required this.countdownText,
    required this.isExpired,
    required this.qrPayload,
    required this.onRegenerate,
    super.key,
  });

  final String amountText;
  final String countdownText;
  final bool isExpired;
  final String qrPayload;
  final Future<void> Function() onRegenerate;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      WalletStrings.vietqrAmountLabel,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      amountText,
                      style: AppTextStyles.displayLgMobile.copyWith(
                        fontFamily: AppFonts.monoFallback,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isExpired
                      ? AppColors.errorContainer
                      : AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingSm,
                    vertical: AppDimensions.spacingXs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.schedule,
                        size: AppDimensions.iconSize,
                        color: isExpired
                            ? AppColors.onErrorContainer
                            : AppColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: AppDimensions.spacingXs),
                      Text(
                        isExpired ? WalletStrings.vietqrExpired : countdownText,
                        style: AppTextStyles.labelSm.copyWith(
                          fontFamily: AppFonts.monoFallback,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                          color: isExpired
                              ? AppColors.onErrorContainer
                              : AppColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppCard(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            child: Semantics(
              image: true,
              label: WalletStrings.vietqrSemanticLabel,
              child: isExpired
                  ? SizedBox.square(
                      dimension: AppDimensions.vietqrSize,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(
                            Icons.qr_code_2,
                            size: AppDimensions.iconSizeXl,
                            color: AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppDimensions.spacingSm),
                          AppButton(
                            label: WalletStrings.vietqrRegenerate,
                            compact: true,
                            onPressedAsync: onRegenerate,
                          ),
                        ],
                      ),
                    )
                  : QrImageView(
                      data: qrPayload,
                      size: AppDimensions.vietqrSize,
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
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            WalletStrings.vietqrScanNote,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
