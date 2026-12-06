import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

class QrScanFrame extends StatelessWidget {
  const QrScanFrame({
    required this.scanLineController,
    required this.showLiveOverlay,
    super.key,
  });

  final AnimationController? scanLineController;
  final bool showLiveOverlay;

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
          if (scanLineController != null)
            AnimatedBuilder(
              animation: scanLineController!,
              builder: (context, _) {
                final topOffset =
                    AppDimensions.spacingMd +
                    (AppDimensions.scanFrameSize - AppDimensions.spacingXl) *
                        scanLineController!.value;
                return Positioned(
                  top: topOffset,
                  left: AppDimensions.spacingMd,
                  right: AppDimensions.spacingMd,
                  child: Container(
                    height: AppDimensions.scanCornerBorderWidth,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.outlineWidth,
                      ),
                    ),
                  ),
                );
              },
            ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (!showLiveOverlay) ...<Widget>[
                  const Icon(
                    Icons.qr_code_scanner,
                    size: AppDimensions.iconSizeXl,
                    color: AppColors.surface,
                  ),
                  const SizedBox(height: AppDimensions.spacingSm),
                ],
                Text(
                  WalletStrings.scanFrameHint,
                  textAlign: TextAlign.center,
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
