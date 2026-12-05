import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletSummaryCard extends StatelessWidget {
  const WalletSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(
                Icons.credit_card,
                size: AppDimensions.iconSize,
                color: AppColors.onPrimaryContainer,
              ),
              SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Text(
                  DashboardStrings.walletTitle,
                  style: AppTextStyles.labelLg,
                ),
              ),
              AppBadge(label: DashboardStrings.walletBadge),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      DashboardStrings.balanceLabel,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      DashboardStrings.balanceValue,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    DashboardStrings.chipCounterLabel,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const Text(
                    DashboardStrings.chipCounterValue,
                    style: AppTextStyles.monoMd,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(DashboardKeys.tapCardButton),
                  label: DashboardStrings.tapCard,
                  icon: Icons.qr_code_2,
                  compact: true,
                  expanded: true,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(DashboardKeys.payButton),
                  label: DashboardStrings.pay,
                  icon: Icons.payments,
                  compact: true,
                  expanded: true,
                  variant: AppButtonVariant.secondary,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
