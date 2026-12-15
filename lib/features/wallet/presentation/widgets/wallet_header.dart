import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletHeader extends StatelessWidget {
  const WalletHeader({this.isFrozen = false, super.key});

  final bool isFrozen;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingLg,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      WalletStrings.headerTitle,
                      style: AppTextStyles.headlineMd,
                    ),
                    Text(
                      WalletStrings.headerSubtitle,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AppBadge(
                label: isFrozen
                    ? WalletStrings.frozenBadge
                    : WalletStrings.activeBadge,
                tone: isFrozen ? AppBadgeTone.error : AppBadgeTone.success,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
