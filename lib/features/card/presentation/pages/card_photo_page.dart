import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/domain/prepared_card_photo.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_photo_pin_card.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_photo_preview_card.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardPhotoPage extends StatelessWidget {
  const CardPhotoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<CardCubit>(
      child: _CardPhotoView(),
    );
  }
}

class _CardPhotoView extends StatefulWidget {
  const _CardPhotoView();

  @override
  State<_CardPhotoView> createState() => _CardPhotoViewState();
}

class _CardPhotoViewState extends State<_CardPhotoView> {
  final TextEditingController _pinController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _draftPhotoPath;
  String? _draftPhotoBase64;
  Uint8List? _draftPhotoBytes;
  double? _draftSizeKb;
  String? _pinError;
  bool _obscurePin = true;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _onPick() async {
    if (isFlutterTestEnv) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                CardStrings.photoSourceTitle,
                style: AppTextStyles.titleLg,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              AppButton(
                label: CardStrings.photoSourceGallery,
                icon: Icons.photo_library_outlined,
                expanded: true,
                onPressed: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              AppButton(
                label: CardStrings.photoSourceCamera,
                icon: Icons.camera_alt_outlined,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () =>
                    Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: AppDimensions.photoMaxUploadWidth,
        maxHeight: AppDimensions.photoMaxUploadHeight,
        imageQuality: 75,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      final prepared = PreparedCardPhoto.fromBytes(
        path: picked.path,
        bytes: bytes,
      );
      setState(() {
        _draftPhotoPath = prepared.path;
        _draftPhotoBase64 = prepared.base64;
        _draftPhotoBytes = prepared.bytes;
        _draftSizeKb = prepared.sizeKb;
      });
    } on Object {
      if (mounted) {
        showAppSnackBar(
          context,
          'Không thể mở trình chọn ảnh trên thiết bị này.',
          isError: true,
        );
      }
    }
  }

  Future<void> _onDelete() async {
    FocusScope.of(context).unfocus();
    final pin = _pinController.text.trim();
    if (pin.length != CardStrings.pinDigitCount) {
      setState(() => _pinError = 'Vui lòng nhập mã PIN 6 số để xóa ảnh.');
      return;
    }
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: CardStrings.photoDeleteTitle,
      message: CardStrings.photoDeleteConfirmMessage,
      confirmLabel: CardStrings.photoDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final error = await context.read<CardCubit>().deletePhoto(pin: pin);
    if (!mounted) return;
    if (error != null) {
      setState(() => _pinError = error);
      return;
    }
    showAppSnackBar(context, 'Đã xóa ảnh khỏi chip thẻ', isSuccess: true);
    context.pop();
  }

  Future<void> _onUpdate() async {
    FocusScope.of(context).unfocus();
    final pin = _pinController.text.trim();
    if (pin.length != CardStrings.pinDigitCount) {
      setState(() => _pinError = 'Vui lòng nhập đầy đủ 6 chữ số PIN.');
      return;
    }
    final error = await context.read<CardCubit>().updatePhoto(
      pin: pin,
      photoBase64: _draftPhotoBase64,
      photoPath: _draftPhotoPath,
      sizeKb: _draftSizeKb,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _pinError = error);
      return;
    }
    showAppSnackBar(
      context,
      'Đã nén JPEG và cập nhật ảnh thẻ lên chip',
      isSuccess: true,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cardState = context.watch<CardCubit>().state;
    final effectivePath = _draftPhotoPath ?? cardState.photoPath;
    final effectiveBytes = _draftPhotoBytes ?? cardState.photoBytes;
    final effectiveSizeLabel = _draftSizeKb != null
        ? '${_draftSizeKb!.toStringAsFixed(1)} KB / 15 KB'
        : cardState.photoSizeLabel;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: <Widget>[
            AppScreenHeader(
              key: const ValueKey<String>(CardKeys.photoScreen),
              title: CardStrings.photoTitle,
              subtitle: CardStrings.photoSubtitle,
              onBack: () => context.pop(),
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
                    CardPhotoPreviewCard(
                      photoPath: effectivePath,
                      photoBytes: effectiveBytes,
                      hasPhoto:
                          cardState.hasPhoto ||
                          _draftPhotoPath != null ||
                          _draftPhotoBase64 != null,
                      sizeLabel: effectiveSizeLabel,
                      onPick: _onPick,
                    ),
                    const SizedBox(height: AppDimensions.spacingXl),
                    CardPhotoPinCard(
                      controller: _pinController,
                      obscure: _obscurePin,
                      errorText: _pinError,
                      onToggleObscure: () =>
                          setState(() => _obscurePin = !_obscurePin),
                      onChanged: (_) => setState(() => _pinError = null),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                key: const ValueKey<String>(CardKeys.photoDeleteButton),
                label: CardStrings.photoDelete,
                variant: AppButtonVariant.destructive,
                expanded: true,
                onPressed: _onDelete,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(CardKeys.photoUpdateButton),
                label: CardStrings.photoUpdate,
                expanded: true,
                onPressed: _onUpdate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
