import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class ChipStatusCard extends StatelessWidget {
  const ChipStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _ChipStatusRow(
            label: CardStrings.pinAttemptsLabel,
            value: CardStrings.pinAttemptsValue,
          ),
          Divider(height: AppDimensions.outlineWidth),
          _ChipStatusRow(
            label: CardStrings.txCounterLabel,
            value: CardStrings.txCounterValue,
          ),
          Divider(height: AppDimensions.outlineWidth),
          _ChipStatusRow(
            label: CardStrings.ecdsaKeyLabel,
            value: CardStrings.ecdsaKeyValue,
            valueColor: AppColors.success,
            valueStyle: AppTextStyles.labelSm,
          ),
        ],
      ),
    );
  }
}

class _ChipStatusRow extends StatelessWidget {
  const _ChipStatusRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueStyle,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: (valueStyle ?? AppTextStyles.monoMd).copyWith(
              color: valueColor ?? AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
