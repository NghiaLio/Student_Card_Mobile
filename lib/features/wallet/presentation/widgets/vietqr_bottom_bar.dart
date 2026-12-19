import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class VietQrBottomBar extends StatelessWidget {
  const VietQrBottomBar({
    required this.isLiveOrder,
    required this.canCheck,
    required this.onCancel,
    required this.onDone,
    super.key,
  });

  final bool isLiveOrder;
  final bool canCheck;
  final VoidCallback onCancel;
  final Future<void> Function() onDone;

  @override
  Widget build(BuildContext context) {
    return AppBottomBar(
      child: Row(
        children: <Widget>[
          Expanded(
            child: AppButton(
              key: const ValueKey<String>(WalletKeys.vietqrCancelButton),
              label: WalletStrings.payCancel,
              variant: AppButtonVariant.secondary,
              expanded: true,
              onPressed: onCancel,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            flex: 2,
            child: AppButton(
              key: const ValueKey<String>(WalletKeys.vietqrDoneButton),
              label: isLiveOrder
                  ? WalletStrings.vietqrCheckStatus
                  : WalletStrings.vietqrDone,
              icon: isLiveOrder ? Icons.refresh : Icons.check_circle,
              expanded: true,
              onPressedAsync: canCheck ? onDone : null,
            ),
          ),
        ],
      ),
    );
  }
}
