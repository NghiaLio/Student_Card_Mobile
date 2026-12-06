import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:screen_brightness/screen_brightness.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_barcode_panel.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_qr_panel.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardCodeDialog extends StatelessWidget {
  const CardCodeDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<CardCubit>(
      child: _CardCodeDialogBody(),
    );
  }
}

class _CardCodeDialogBody extends StatefulWidget {
  const _CardCodeDialogBody();

  @override
  State<_CardCodeDialogBody> createState() => _CardCodeDialogBodyState();
}

class _CardCodeDialogBodyState extends State<_CardCodeDialogBody> {
  static const int _initialSeconds = 58;
  static const int _refreshIntervalSeconds = 60;

  int _modeIndex = 0;
  int _secondsLeft = _initialSeconds;
  int _tokenVersion = 1;
  String? _serverQrPayload;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _boostBrightness();
    unawaited(_fetchQrFromServer());
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        unawaited(_fetchQrFromServer());
      }
      setState(() {
        if (_secondsLeft <= 1) {
          _secondsLeft = _refreshIntervalSeconds;
          _tokenVersion += 1;
        } else {
          _secondsLeft -= 1;
        }
      });
    });
  }

  Future<void> _fetchQrFromServer() async {
    final res = await context.read<CardCubit>().fetchPaymentQr();
    if (!mounted || res == null) return;
    final payload = res['qr_payload']?.toString();
    final ttl = (res['ttl_seconds'] as num?)?.toInt();
    if (payload != null && payload.isNotEmpty) {
      setState(() {
        _serverQrPayload = payload;
        if (ttl != null && ttl > 0) {
          _secondsLeft = ttl;
        }
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _restoreBrightness();
    super.dispose();
  }

  Future<void> _boostBrightness() async {
    if (isFlutterTestEnv) return;
    try {
      await ScreenBrightness.instance.setApplicationScreenBrightness(0.95);
    } on Object {
      // Ignore on unsupported desktop/test platforms.
    }
  }

  Future<void> _restoreBrightness() async {
    if (isFlutterTestEnv) return;
    try {
      await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } on Object {
      // Ignore on unsupported desktop/test platforms.
    }
  }

  void _manualRefresh() {
    HapticFeedback.selectionClick();
    unawaited(_fetchQrFromServer());
    setState(() {
      _secondsLeft = _refreshIntervalSeconds;
      _tokenVersion += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cardState = context.watch<CardCubit>().state;
    final qrPayload =
        _serverQrPayload ??
        (_tokenVersion == 1
            ? CardStrings.qrPayload
            : 'PAY-${cardState.studentId}-T$_tokenVersion');

    return Dialog(
      key: const ValueKey<String>(CardKeys.codeDialog),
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
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.codeDialogMaxWidth,
        ),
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
                    key: ValueKey<String>(CardKeys.codeTabQr),
                    label: CardStrings.tabQr,
                    icon: Icons.qr_code_2,
                  ),
                  AppSegmentedTabItem<int>(
                    key: ValueKey<String>(CardKeys.codeTabBarcode),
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
                    ? CardQrPanel(
                        key: const ValueKey<int>(0),
                        payload: qrPayload,
                        secondsLeft: _secondsLeft,
                        onRefreshTap: _manualRefresh,
                      )
                    : CardBarcodePanel(
                        key: const ValueKey<int>(1),
                        studentId: cardState.studentId,
                        ownerLine:
                            '${cardState.studentName} · ${cardState.className}',
                      ),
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
