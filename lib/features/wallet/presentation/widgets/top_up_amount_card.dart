import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_top_up_data.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class TopUpAmountCard extends StatelessWidget {
  const TopUpAmountCard({
    required this.controller,
    required this.errorText,
    required this.selectedPresetIndex,
    required this.onAmountChanged,
    required this.onPresetSelected,
    super.key,
  });

  final TextEditingController controller;
  final String? errorText;
  final int selectedPresetIndex;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<int> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  WalletStrings.topUpAmountTitle,
                  style: AppTextStyles.labelLg,
                ),
              ),
              Text(
                WalletStrings.topUpMinAmount,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          TextField(
            key: const ValueKey<String>(WalletKeys.topUpAmountInput),
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              _VndThousandsFormatter(),
            ],
            onChanged: onAmountChanged,
            style: AppTextStyles.displayLgMobile.copyWith(
              fontFamily: AppFonts.monoFallback,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              errorText: errorText,
              suffixText: WalletStrings.topUpUnit,
              suffixStyle: AppTextStyles.titleLg.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              filled: true,
              fillColor: AppColors.surfaceContainer,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Semantics(
            container: true,
            label: WalletStrings.topUpPresetsSemanticLabel,
            child: Row(
              children: <Widget>[
                for (final (int index, preset)
                    in WalletTopUpData.presets.indexed) ...<Widget>[
                  Expanded(
                    child: _PresetChip(
                      key: ValueKey<String>(
                        '${WalletKeys.topUpPresetButton}${preset.value}',
                      ),
                      label: preset.label,
                      selected: index == selectedPresetIndex,
                      onTap: () => onPresetSelected(index),
                    ),
                  ),
                  if (index < WalletTopUpData.presets.length - 1)
                    const SizedBox(width: AppDimensions.spacingXs),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VndThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.isEmpty) {
      return TextEditingValue.empty;
    }
    final amount = int.tryParse(digits) ?? 0;
    final formatted = AppFormatters.formatVndPlain(amount);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? AppColors.primaryContainer
            : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.outlineVariant,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.spacingSm,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSm.copyWith(
                fontFamily: AppFonts.monoFallback,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                color: selected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
