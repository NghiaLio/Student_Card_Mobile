import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class VietQrManualTransferCard extends StatelessWidget {
  const VietQrManualTransferCard({
    required this.copiedFieldIndex,
    required this.onCopy,
    this.bankName = WalletStrings.vietqrBankValue,
    this.accountNumber = WalletStrings.vietqrAccountValue,
    this.accountHolder = WalletStrings.vietqrHolderValue,
    this.transferContent = WalletStrings.vietqrContentValue,
    super.key,
  });

  final int? copiedFieldIndex;
  final void Function(int fieldIndex, String value) onCopy;
  final String bankName;
  final String accountNumber;
  final String accountHolder;
  final String transferContent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text(
          WalletStrings.vietqrManualTitle,
          style: AppTextStyles.titleLg,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              _InfoRow(
                label: WalletStrings.vietqrBankLabel,
                value: bankName,
              ),
              const Divider(height: AppDimensions.outlineWidth),
              _InfoRow(
                label: WalletStrings.vietqrAccountLabel,
                value: accountNumber,
                mono: true,
                copyAction: _CopyButton(
                  key: const ValueKey<String>(
                    WalletKeys.vietqrCopyAccountButton,
                  ),
                  semanticLabel: WalletStrings.vietqrCopyAccountSemanticLabel,
                  copied: copiedFieldIndex == 0,
                  onTap: () => onCopy(0, accountNumber),
                ),
              ),
              const Divider(height: AppDimensions.outlineWidth),
              _InfoRow(
                label: WalletStrings.vietqrHolderLabel,
                value: accountHolder,
              ),
              const Divider(height: AppDimensions.outlineWidth),
              _InfoRow(
                label: WalletStrings.vietqrContentLabel,
                value: transferContent,
                mono: true,
                valueColor: AppColors.onPrimaryContainer,
                copyAction: _CopyButton(
                  key: const ValueKey<String>(
                    WalletKeys.vietqrCopyContentButton,
                  ),
                  semanticLabel: WalletStrings.vietqrCopyContentSemanticLabel,
                  copied: copiedFieldIndex == 1,
                  onTap: () => onCopy(1, transferContent),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.mono = false,
    this.valueColor,
    this.copyAction,
  });

  final String label;
  final String value;
  final bool mono;
  final Color? valueColor;
  final Widget? copyAction;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                if (mono) ...<Widget>[
                  const SizedBox(height: AppDimensions.spacingXs),
                ],
                Text(
                  value,
                  style: (mono ? AppTextStyles.monoMd : AppTextStyles.labelLg)
                      .copyWith(
                        color: valueColor ?? AppColors.onSurface,
                        fontFeatures: mono
                            ? const <FontFeature>[FontFeature.tabularFigures()]
                            : null,
                      ),
                ),
              ],
            ),
          ),
          ?copyAction,
        ],
      ),
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({
    required this.semanticLabel,
    required this.copied,
    required this.onTap,
    super.key,
  });

  final String semanticLabel;
  final bool copied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingSm,
                vertical: AppDimensions.spacingXs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.content_copy,
                    size: AppDimensions.iconSize,
                    color: AppColors.onSurface,
                  ),
                  const SizedBox(width: AppDimensions.spacingXs),
                  Text(
                    copied
                        ? WalletStrings.vietqrCopied
                        : WalletStrings.vietqrCopy,
                    style: AppTextStyles.labelSm,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
