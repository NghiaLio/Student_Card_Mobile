import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_payload_strip.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardBarcodePanel extends StatelessWidget {
  const CardBarcodePanel({
    required this.studentId,
    required this.ownerLine,
    super.key,
  });

  final String studentId;
  final String ownerLine;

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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: BarcodeWidget(
                    barcode: Barcode.code128(),
                    data: studentId,
                    width: AppDimensions.barcodeWidth,
                    height: AppDimensions.barcodeHeight,
                    drawText: false,
                    color: AppColors.onBackground,
                    backgroundColor: AppColors.surface,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                studentId,
                textAlign: TextAlign.center,
                style: AppTextStyles.monoMd.copyWith(
                  letterSpacing: AppDimensions.trackingWide,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                CardStrings.barcodeHint,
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
          value: ownerLine,
          valueStyle: AppTextStyles.bodySm,
          valueColor: AppColors.onSurface,
          action: CardStrings.barcodePurpose,
        ),
      ],
    );
  }
}
