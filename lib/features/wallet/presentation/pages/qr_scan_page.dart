import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/qr_scan_viewfinder.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class QrScanPage extends StatelessWidget {
  const QrScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<WalletCubit>(
      child: _QrScanView(),
    );
  }
}

class _QrScanView extends StatefulWidget {
  const _QrScanView();

  @override
  State<_QrScanView> createState() => _QrScanViewState();
}

class _QrScanViewState extends State<_QrScanView> {
  final TextEditingController _manualController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  MobileScannerController? _scannerController;
  bool _flashlightOn = false;
  bool _handledScan = false;
  bool _submittingManual = false;
  String? _manualError;

  @override
  void initState() {
    super.initState();
    if (!isFlutterTestEnv) {
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _manualController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _onToggleFlashlight() async {
    setState(() => _flashlightOn = !_flashlightOn);
    if (isFlutterTestEnv || _scannerController == null) return;
    try {
      await _scannerController!.toggleTorch();
    } on Object {
      if (mounted) {
        showAppSnackBar(
          context,
          'Thiết bị không hỗ trợ bật đèn pin khi quét.',
          isError: true,
        );
      }
    }
  }

  Future<void> _onPickImage() async {
    if (isFlutterTestEnv) return;
    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null || !mounted || _scannerController == null) return;
      final capture = await _scannerController!.analyzeImage(picked.path);
      if (!mounted) return;
      final raw = capture?.barcodes.firstOrNull?.rawValue;
      if (raw == null || raw.trim().isEmpty) {
        showAppSnackBar(
          context,
          'Không tìm thấy mã QR hợp lệ trong ảnh đã chọn.',
          isError: true,
        );
        return;
      }
      await _onCodeDetected(raw);
    } on Object {
      if (mounted) {
        showAppSnackBar(
          context,
          'Không thể đọc mã QR từ ảnh thư viện.',
          isError: true,
        );
      }
    }
  }

  Future<void> _onCodeDetected(String code) async {
    if (_handledScan) return;
    _handledScan = true;
    unawaited(HapticFeedback.mediumImpact());
    final walletCubit = context.read<WalletCubit>();
    final ok = await walletCubit.preparePaymentFromCode(code);
    if (!mounted) return;
    if (!ok) {
      showAppSnackBar(
        context,
        walletCubit.state.errorMessage ?? 'Không thể tra cứu mã thanh toán.',
        isError: true,
      );
      _handledScan = false;
      return;
    }
    await context.push(AppRoutes.payConfirm);
    if (mounted) _handledScan = false;
  }

  Future<void> _onManualSubmit() async {
    if (_submittingManual) return;
    FocusScope.of(context).unfocus();
    final code = _manualController.text.trim();
    if (code.isEmpty) {
      setState(() => _manualError = 'Vui lòng nhập mã quầy POS');
      return;
    }
    setState(() {
      _manualError = null;
      _submittingManual = true;
    });
    final walletCubit = context.read<WalletCubit>();
    final ok = await walletCubit.preparePaymentFromCode(code);
    if (!mounted) return;
    setState(() => _submittingManual = false);
    if (!ok) {
      setState(
        () => _manualError =
            walletCubit.state.errorMessage ?? 'Không thể tra cứu mã thanh toán.',
      );
      return;
    }
    await context.push(AppRoutes.payConfirm);
  }

  @override
  Widget build(BuildContext context) {
    final balance = context.watch<WalletCubit>().state.balance;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: <Widget>[
            AppScreenHeader(
              key: const ValueKey<String>(WalletKeys.scanScreen),
              title: WalletStrings.scanTitle,
              subtitle: WalletStrings.scanSubtitle,
              onBack: () => context.pop(),
              trailing: Text(
                AppFormatters.formatVnd(balance),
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
                      controller: _scannerController,
                      flashlightOn: _flashlightOn,
                      flashlightKey: const ValueKey<String>(
                        WalletKeys.scanFlashlightButton,
                      ),
                      pickImageKey: const ValueKey<String>(
                        WalletKeys.scanPickImageButton,
                      ),
                      onFlashlight: _onToggleFlashlight,
                      onPickImage: _onPickImage,
                      onDetectCode: _onCodeDetected,
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    _ManualPosSection(
                      controller: _manualController,
                      errorText: _manualError,
                      onChanged: (_) {
                        if (_manualError != null) {
                          setState(() => _manualError = null);
                        }
                      },
                      onSubmit: _onManualSubmit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualPosSection extends StatelessWidget {
  const _ManualPosSection({
    required this.controller,
    required this.errorText,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(WalletKeys.scanManualInput),
                  controller: controller,
                  hintText: WalletStrings.scanManualHint,
                  semanticLabel: WalletStrings.scanManualSemanticLabel,
                  errorText: errorText,
                  textInputAction: TextInputAction.done,
                  style: AppTextStyles.monoMd,
                  onChanged: onChanged,
                  onSubmitted: (_) => onSubmit(),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              AppButton(
                key: const ValueKey<String>(
                  WalletKeys.scanManualSubmitButton,
                ),
                label: WalletStrings.scanManualSubmit,
                compact: true,
                onPressed: onSubmit,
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
