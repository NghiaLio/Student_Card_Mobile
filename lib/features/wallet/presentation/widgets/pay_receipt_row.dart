import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

class PayReceiptRow extends StatelessWidget {
  const PayReceiptRow({
    required this.label,
    required this.value,
    this.valueStyle,
    this.valueColor,
    super.key,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(child: Text(label, style: AppTextStyles.bodySm)),
          const SizedBox(width: AppDimensions.spacingMd),
          Text(
            value,
            style:
                valueStyle ?? AppTextStyles.monoMd.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
