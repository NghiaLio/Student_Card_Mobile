import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

class QrScanViewfinder extends StatelessWidget {
  const QrScanViewfinder({
    required this.onFlashlight,
    required this.onPickImage,
    this.flashlightOn = false,
    this.flashlightKey,
    this.pickImageKey,
    super.key,
  });

  final VoidCallback onFlashlight;
  final VoidCallback onPickImage;
  final bool flashlightOn;
  final Key? flashlightKey;
  final Key? pickImageKey;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: WalletStrings.scanFrameSemanticLabel,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(
          minHeight: AppDimensions.viewfinderMinHeight,
        ),
        padding: const EdgeInsets.all(AppDimensions.spacingXl),
        decoration: BoxDecoration(
          color: AppColors.onSurface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const _ScanFrame(),
            const SizedBox(height: AppDimensions.spacingLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _ScanControl(
                  key: flashlightKey,
                  icon: flashlightOn
                      ? Icons.flashlight_on
                      : Icons.flashlight_off,
                  label: WalletStrings.scanFlashlight,
                  onPressed: onFlashlight,
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                _ScanControl(
                  key: pickImageKey,
                  icon: Icons.photo_library,
                  label: WalletStrings.scanPickImage,
                  onPressed: onPickImage,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppDimensions.scanFrameSize,
      child: Stack(
        children: <Widget>[
          const _ScanCorner(
            top: 0,
            left: 0,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(AppDimensions.radiusMd),
            ),
          ),
          const _ScanCorner(
            top: 0,
            right: 0,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(AppDimensions.radiusMd),
            ),
          ),
          const _ScanCorner(
            bottom: 0,
            left: 0,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(AppDimensions.radiusMd),
            ),
          ),
          const _ScanCorner(
            bottom: 0,
            right: 0,
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(AppDimensions.radiusMd),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.qr_code_scanner,
                  size: AppDimensions.iconSizeXl,
                  color: AppColors.surface,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  WalletStrings.scanFrameHint,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.surface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanCorner extends StatelessWidget {
  const _ScanCorner({
    required this.borderRadius,
    this.top,
    this.bottom,
    this.left,
    this.right,
  });

  final BorderRadius borderRadius;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: SizedBox.square(
        dimension: AppDimensions.scanCornerRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: top != null
                  ? const BorderSide(
                      color: AppColors.surface,
                      width: AppDimensions.scanCornerBorderWidth,
                    )
                  : BorderSide.none,
              bottom: bottom != null
                  ? const BorderSide(
                      color: AppColors.surface,
                      width: AppDimensions.scanCornerBorderWidth,
                    )
                  : BorderSide.none,
              left: left != null
                  ? const BorderSide(
                      color: AppColors.surface,
                      width: AppDimensions.scanCornerBorderWidth,
                    )
                  : BorderSide.none,
              right: right != null
                  ? const BorderSide(
                      color: AppColors.surface,
                      width: AppDimensions.scanCornerBorderWidth,
                    )
                  : BorderSide.none,
            ),
            borderRadius: borderRadius,
          ),
        ),
      ),
    );
  }
}

class _ScanControl extends StatelessWidget {
  const _ScanControl({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.onSurfaceContainer,
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: AppDimensions.iconSize,
                color: AppColors.surface,
              ),
              const SizedBox(width: AppDimensions.spacingXs),
              Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.surface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
