import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/qr_scan_frame.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

class QrScanViewfinder extends StatefulWidget {
  const QrScanViewfinder({
    required this.onFlashlight,
    required this.onPickImage,
    this.controller,
    this.onDetectCode,
    this.flashlightOn = false,
    this.flashlightKey,
    this.pickImageKey,
    super.key,
  });

  final VoidCallback onFlashlight;
  final VoidCallback onPickImage;
  final MobileScannerController? controller;
  final ValueChanged<String>? onDetectCode;
  final bool flashlightOn;
  final Key? flashlightKey;
  final Key? pickImageKey;

  @override
  State<QrScanViewfinder> createState() => _QrScanViewfinderState();
}

class _QrScanViewfinderState extends State<QrScanViewfinder>
    with SingleTickerProviderStateMixin {
  AnimationController? _scanLineController;

  @override
  void initState() {
    super.initState();
    if (!isFlutterTestEnv) {
      _scanLineController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1800),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _scanLineController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useLiveScanner = !isFlutterTestEnv && widget.controller != null;

    return Semantics(
      container: true,
      label: WalletStrings.scanFrameSemanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.viewfinderMinHeight,
          ),
          color: AppColors.onSurface,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              if (useLiveScanner)
                Positioned.fill(
                  child: MobileScanner(
                    controller: widget.controller,
                    onDetect: (capture) {
                      for (final barcode in capture.barcodes) {
                        final raw = barcode.rawValue;
                        if (raw != null && raw.trim().isNotEmpty) {
                          widget.onDetectCode?.call(raw.trim());
                          break;
                        }
                      }
                    },
                    errorBuilder: (context, error) {
                      return Container(
                        color: AppColors.onSurface,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(AppDimensions.spacingLg),
                        child: Text(
                          WalletStrings.scanCameraUnavailable,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.surfaceDim,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              if (useLiveScanner)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.onSurface.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingXl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    QrScanFrame(
                      scanLineController: _scanLineController,
                      showLiveOverlay: useLiveScanner,
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _ScanControl(
                          key: widget.flashlightKey,
                          icon: widget.flashlightOn
                              ? Icons.flashlight_on
                              : Icons.flashlight_off,
                          label: WalletStrings.scanFlashlight,
                          active: widget.flashlightOn,
                          onPressed: widget.onFlashlight,
                        ),
                        const SizedBox(width: AppDimensions.spacingMd),
                        _ScanControl(
                          key: widget.pickImageKey,
                          icon: Icons.photo_library,
                          label: WalletStrings.scanPickImage,
                          onPressed: widget.onPickImage,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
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
    this.active = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.primary : AppColors.onSurfaceContainer,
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
