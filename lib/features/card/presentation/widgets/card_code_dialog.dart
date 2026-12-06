import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/barcode_placeholder_painter.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';
import 'package:student_card_mobile/shared/components/qr_placeholder_painter.dart';

// TODO(student-card-team): replace placeholder painters with a real QR /
// Code128 encoder (e.g. qr_flutter + barcode widget) once the code API is
// wired; current patterns are deterministic mocks for UI layout only.
class CardCodeDialog extends StatefulWidget {
  const CardCodeDialog({super.key});

  @override
  State<CardCodeDialog> createState() => _CardCodeDialogState();
}

class _CardCodeDialogState extends State<CardCodeDialog> {
  static const double _maxDialogWidth = 400;

  int _modeIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageMargin,
        vertical: AppDimensions.spacingXl,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxDialogWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          CardStrings.dialogTitle,
                          style: AppTextStyles.titleLg,
                        ),
                        const SizedBox(height: AppDimensions.spacingXs),
                        Text(
                          CardStrings.dialogSubtitle,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  _DialogCloseButton(
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AppSegmentedTab<int>(
                items: const <AppSegmentedTabItem<int>>[
                  AppSegmentedTabItem<int>(
                    label: CardStrings.tabQr,
                    icon: Icons.qr_code_2,
                  ),
                  AppSegmentedTabItem<int>(
                    label: CardStrings.tabBarcode,
                    icon: Icons.barcode_reader,
                  ),
                ],
                selectedIndex: _modeIndex,
                onChanged: (index) => setState(() => _modeIndex = index),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AnimatedSwitcher(
                duration: AppDimensions.motionStateChange,
                child: _modeIndex == 0
                    ? const _QrPanel(key: ValueKey<int>(0))
                    : const _BarcodePanel(key: ValueKey<int>(1)),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AppButton(
                key: const ValueKey<String>(CardKeys.closeDialogButton),
                label: CardStrings.close,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogCloseButton extends StatelessWidget {
  const _DialogCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: CardStrings.dialogCloseTooltip,
      child: Material(
        color: AppColors.surfaceContainer,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: const SizedBox.square(
            dimension: AppDimensions.closeButtonSize,
            child: Icon(
              Icons.close,
              size: AppDimensions.iconSizeSm,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _QrPanel extends StatelessWidget {
  const _QrPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingXl,
          ),
          child: Column(
            children: <Widget>[
              Center(
                child: CustomPaint(
                  size: const Size.square(AppDimensions.qrCodeSize),
                  painter: QrPlaceholderPainter(CardStrings.qrPayload),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              Text(
                CardStrings.qrHint,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        const _PayloadStrip(
          value: CardStrings.qrPayload,
          valueStyle: AppTextStyles.monoMd,
          action: CardStrings.qrRefresh,
        ),
      ],
    );
  }
}

class _BarcodePanel extends StatelessWidget {
  const _BarcodePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingXl,
          ),
          child: Column(
            children: <Widget>[
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CustomPaint(
                    size: const Size(
                      AppDimensions.barcodeWidth,
                      AppDimensions.barcodeHeight,
                    ),
                    painter: BarcodePlaceholderPainter(
                      CardStrings.cardStudentId,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                CardStrings.cardStudentId,
                textAlign: TextAlign.center,
                style: AppTextStyles.monoMd.copyWith(
                  letterSpacing: AppDimensions.trackingWide,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                CardStrings.barcodeHint,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        const _PayloadStrip(
          value: CardStrings.barcodeOwner,
          valueStyle: AppTextStyles.bodySm,
          valueColor: AppColors.onSurface,
          action: CardStrings.barcodePurpose,
        ),
      ],
    );
  }
}

class _PayloadStrip extends StatelessWidget {
  const _PayloadStrip({
    required this.value,
    required this.valueStyle,
    required this.action,
    this.valueColor,
  });

  final String value;
  final TextStyle valueStyle;
  final Color? valueColor;
  final String action;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingSm,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle.copyWith(color: valueColor),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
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
                child: Text(
                  action,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
