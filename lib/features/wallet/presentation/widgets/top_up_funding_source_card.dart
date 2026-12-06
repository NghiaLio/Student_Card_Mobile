import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class TopUpFundingSourceCard extends StatelessWidget {
  const TopUpFundingSourceCard({
    required this.selectedMethodIndex,
    required this.onMethodSelected,
    super.key,
  });

  final int selectedMethodIndex;
  final ValueChanged<int> onMethodSelected;

  static const List<({String title, String subtitle, IconData icon})> methods =
      <({String title, String subtitle, IconData icon})>[
        (
          title: WalletStrings.topUpMethodVietqrTitle,
          subtitle: WalletStrings.topUpMethodVietqrSubtitle,
          icon: Icons.qr_code_2,
        ),
        (
          title: WalletStrings.topUpMethodEwalletTitle,
          subtitle: WalletStrings.topUpMethodEwalletSubtitle,
          icon: Icons.account_balance_wallet,
        ),
        (
          title: WalletStrings.topUpMethodCounterTitle,
          subtitle: WalletStrings.topUpMethodCounterSubtitle,
          icon: Icons.storefront,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text(
          WalletStrings.topUpSourceTitle,
          style: AppTextStyles.titleLg,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        AppCard(
          padding: EdgeInsets.zero,
          child: RadioGroup<int>(
            groupValue: selectedMethodIndex,
            onChanged: (value) {
              if (value != null) onMethodSelected(value);
            },
            child: Column(
              children: <Widget>[
                for (final (int index, method) in methods.indexed) ...<Widget>[
                  if (index > 0)
                    const Divider(height: AppDimensions.outlineWidth),
                  _FundingMethodRow(
                    key: ValueKey<String>(
                      '${WalletKeys.topUpMethodRadio}$index',
                    ),
                    method: method,
                    methodIndex: index,
                    selectedMethodIndex: selectedMethodIndex,
                    onTap: () => onMethodSelected(index),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FundingMethodRow extends StatelessWidget {
  const _FundingMethodRow({
    required this.method,
    required this.methodIndex,
    required this.selectedMethodIndex,
    required this.onTap,
    super.key,
  });

  final ({String title, String subtitle, IconData icon}) method;
  final int methodIndex;
  final int selectedMethodIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = methodIndex == selectedMethodIndex;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: AppDimensions.iconButtonSize,
              height: AppDimensions.iconButtonSize,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryContainer
                    : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Icon(
                method.icon,
                size: AppDimensions.iconSizeLg,
                color: selected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(method.title, style: AppTextStyles.labelLg),
                  Text(
                    method.subtitle,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Radio<int>(value: methodIndex),
          ],
        ),
      ),
    );
  }
}
