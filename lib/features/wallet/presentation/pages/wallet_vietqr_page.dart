import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';
import 'package:student_card_mobile/shared/components/qr_placeholder_painter.dart';

class WalletVietQrPage extends StatefulWidget {
  const WalletVietQrPage({super.key});

  @override
  State<WalletVietQrPage> createState() => _WalletVietQrPageState();
}

class _WalletVietQrPageState extends State<WalletVietQrPage> {
  Timer? _copyTimer;
  String? _copiedField;

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  void _onCopy(String field, String value) {
    unawaited(Clipboard.setData(ClipboardData(text: value)));
    setState(() => _copiedField = field);
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copiedField = null);
    });
  }

  void _onCancel() {
    context.pop();
  }

  void _onDone() {
    // TODO(student-card-team): poll GET /api/wallet/top-ups/{txId}/status
    // until the VietQR transfer is confirmed, then credit the wallet.
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(WalletKeys.vietqrScreen),
            title: WalletStrings.vietqrTitle,
            subtitle: WalletStrings.vietqrTxCode,
            onBack: _onCancel,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _VietQrCodeCard(),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _ManualTransferCard(
                    copiedField: _copiedField,
                    onCopy: _onCopy,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingMd,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(WalletKeys.vietqrCancelButton),
                  label: WalletStrings.payCancel,
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressed: _onCancel,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>(WalletKeys.vietqrDoneButton),
                  label: WalletStrings.vietqrDone,
                  icon: Icons.check_circle,
                  expanded: true,
                  onPressed: _onDone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VietQrCodeCard extends StatelessWidget {
  const _VietQrCodeCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      WalletStrings.vietqrAmountLabel,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      WalletStrings.vietqrAmountValue,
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
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingSm,
                    vertical: AppDimensions.spacingXs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.schedule,
                        size: AppDimensions.iconSize,
                        color: AppColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: AppDimensions.spacingXs),
                      Text(
                        WalletStrings.vietqrExpiry,
                        style: AppTextStyles.labelSm.copyWith(
                          fontFamily: AppFonts.monoFallback,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppCard(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            child: Semantics(
              image: true,
              label: WalletStrings.vietqrSemanticLabel,
              child: CustomPaint(
                size: const Size(176, 176),
                painter: QrPlaceholderPainter(WalletStrings.vietqrTxCode),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            WalletStrings.vietqrScanNote,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualTransferCard extends StatelessWidget {
  const _ManualTransferCard({required this.copiedField, required this.onCopy});

  final String? copiedField;
  final void Function(String field, String value) onCopy;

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
              const _InfoRow(
                label: WalletStrings.vietqrBankLabel,
                value: WalletStrings.vietqrBankValue,
              ),
              const Divider(height: AppDimensions.outlineWidth),
              _InfoRow(
                label: WalletStrings.vietqrAccountLabel,
                value: WalletStrings.vietqrAccountValue,
                mono: true,
                copyAction: _CopyButton(
                  key: const ValueKey<String>(
                    WalletKeys.vietqrCopyAccountButton,
                  ),
                  semanticLabel: WalletStrings.vietqrCopyAccountSemanticLabel,
                  copied: copiedField == 'account',
                  onTap: () =>
                      onCopy('account', WalletStrings.vietqrAccountValue),
                ),
              ),
              const Divider(height: AppDimensions.outlineWidth),
              const _InfoRow(
                label: WalletStrings.vietqrHolderLabel,
                value: WalletStrings.vietqrHolderValue,
              ),
              const Divider(height: AppDimensions.outlineWidth),
              _InfoRow(
                label: WalletStrings.vietqrContentLabel,
                value: WalletStrings.vietqrContentValue,
                mono: true,
                valueColor: AppColors.onPrimaryContainer,
                copyAction: _CopyButton(
                  key: const ValueKey<String>(
                    WalletKeys.vietqrCopyContentButton,
                  ),
                  semanticLabel: WalletStrings.vietqrCopyContentSemanticLabel,
                  copied: copiedField == 'content',
                  onTap: () =>
                      onCopy('content', WalletStrings.vietqrContentValue),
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
