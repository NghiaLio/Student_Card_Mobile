import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class ActiveTopUpBanner extends StatelessWidget {
  const ActiveTopUpBanner({
    required this.order,
    required this.onResume,
    super.key,
  });

  final TopUpOrderEntity order;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: const ValueKey<String>(WalletKeys.topUpActiveBanner),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.pending_actions,
            color: AppColors.primary,
            size: AppDimensions.iconSizeLg,
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  WalletStrings.topUpActivePendingTitle,
                  style: AppTextStyles.labelLg,
                ),
                const SizedBox(height: AppDimensions.spacingXs),
                Text(
                  '${order.txCode} · ${AppFormatters.formatVnd(order.amount)}',
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          AppButton(
            key: const ValueKey<String>(WalletKeys.topUpResumeButton),
            label: WalletStrings.topUpActivePendingAction,
            compact: true,
            onPressed: onResume,
          ),
        ],
      ),
    );
  }
}
