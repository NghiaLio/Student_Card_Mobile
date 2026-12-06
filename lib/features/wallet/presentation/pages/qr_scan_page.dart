import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/qr_scan_viewfinder.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  bool _flashlightOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(WalletKeys.scanScreen),
            title: WalletStrings.scanTitle,
            subtitle: WalletStrings.scanSubtitle,
            onBack: () => context.pop(),
            trailing: Text(
              WalletStrings.scanAmount,
              style: AppTextStyles.monoMd.copyWith(
                color: AppColors.onPrimaryContainer,
              ),
            ),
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
                  QrScanViewfinder(
                    flashlightOn: _flashlightOn,
                    flashlightKey: const ValueKey<String>(
                      WalletKeys.scanFlashlightButton,
                    ),
                    pickImageKey: const ValueKey<String>(
                      WalletKeys.scanPickImageButton,
                    ),
                    onFlashlight: () =>
                        setState(() => _flashlightOn = !_flashlightOn),
                    onPickImage: _onPickImage,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  const _ManualPosSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onPickImage() {
    // TODO(student-card-team): open the image picker for QR upload
    // (mobile_scanner / image_picker) when the scanner SDK is added.
  }
}

class _ManualPosSection extends StatelessWidget {
  const _ManualPosSection();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            WalletStrings.scanManualTitle,
            style: AppTextStyles.labelLg,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              const Expanded(
                child: AppTextField(
                  key: ValueKey<String>(WalletKeys.scanManualInput),
                  hintText: WalletStrings.scanManualHint,
                  semanticLabel: WalletStrings.scanManualSemanticLabel,
                  style: AppTextStyles.monoMd,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              AppButton(
                key: const ValueKey<String>(
                  WalletKeys.scanManualSubmitButton,
                ),
                label: WalletStrings.scanManualSubmit,
                compact: true,
                onPressed: () => context.push(AppRoutes.payConfirm),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          const Text(
            WalletStrings.scanManualNote,
            style: AppTextStyles.bodySm,
          ),
        ],
      ),
    );
  }
}
