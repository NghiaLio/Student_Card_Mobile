import 'dart:async';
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
import 'package:student_card_mobile/features/card/domain/card_pin_validator.dart';
import 'package:student_card_mobile/features/card/domain/prepared_card_photo.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_photo_preview_card.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_verify_dialog.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardProfilePage extends StatelessWidget {
  const CardProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<CardCubit>(
      child: _CardProfileView(),
    );
  }
}

class _CardProfileView extends StatefulWidget {
  const _CardProfileView();

  @override
  State<_CardProfileView> createState() => _CardProfileViewState();
}

class _CardProfileViewState extends State<_CardProfileView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _emailController;
  late final TextEditingController _classController;
  late final TextEditingController _majorController;

  String? _draftPhotoPath;
  String? _draftPhotoBase64;
  Uint8List? _draftPhotoBytes;
  double? _draftSizeKb;
  bool _saving = false;
  String? _savingLabel;
  Timer? _sessionTicker;

  @override
  void initState() {
    super.initState();
    final state = context.read<CardCubit>().state;
    _emailController = TextEditingController(text: state.email);
    _classController = TextEditingController(text: state.className);
    _majorController = TextEditingController(text: state.major);
    _sessionTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (context.read<CardCubit>().cardPinSessionRemaining != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _sessionTicker?.cancel();
    _emailController.dispose();
    _classController.dispose();
    _majorController.dispose();
    super.dispose();
  }

  void _onCancel() {
    if (context.canPop()) {
      context.pop();
    }
  }

  Future<String?> _ensureVerifiedPin(String summary) async {
    final cardCubit = context.read<CardCubit>();
    final sessionPin = cardCubit.activeCardPinSession;
    if (sessionPin != null) {
      return sessionPin;
    }
    return showPinVerifyDialog(context, summary: summary);
  }

  Future<void> _onPickPhoto() async {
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

  Future<void> _onDeletePhoto() async {
    FocusScope.of(context).unfocus();
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: CardStrings.photoDeleteTitle,
      message: CardStrings.photoDeleteConfirmMessage,
      confirmLabel: CardStrings.photoDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final pin = await _ensureVerifiedPin('Xác nhận xóa ảnh khỏi chip thẻ');
    if (pin == null || !mounted) return;

    final error = await context.read<CardCubit>().deletePhoto(pin: pin);
    if (!mounted) return;
    if (error != null) {
      showAppSnackBar(context, error, isError: true);
      return;
    }
    setState(() {
      _draftPhotoPath = null;
      _draftPhotoBase64 = null;
      _draftPhotoBytes = null;
      _draftSizeKb = null;
    });
    showAppSnackBar(context, 'Đã xóa ảnh khỏi chip thẻ', isSuccess: true);
  }

  Future<void> _onSave() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final pin = await _ensureVerifiedPin(
      'Xác nhận cập nhật hồ sơ & ảnh lên chip thẻ',
    );
    if (pin == null || !mounted) return;

    setState(() {
      _saving = true;
      _savingLabel = _draftPhotoBase64 != null
          ? 'Đang lưu ảnh lên chip thẻ...'
          : 'Đang cập nhật hồ sơ lên chip thẻ...';
    });
    try {
      final cardCubit = context.read<CardCubit>();
      var photoSaved = false;
      if (_draftPhotoBase64 != null) {
        final photoError = await cardCubit.updatePhoto(
          pin: pin,
          photoBase64: _draftPhotoBase64,
          photoPath: _draftPhotoPath,
          sizeKb: _draftSizeKb,
        );
        if (!mounted) return;
        if (photoError != null) {
          showAppSnackBar(context, photoError, isError: true);
          return;
        }
        photoSaved = true;
        setState(() => _savingLabel = 'Đang cập nhật hồ sơ lên chip thẻ...');
      }

      final profileError = await cardCubit.updateProfile(
        email: _emailController.text,
        className: _classController.text,
        major: _majorController.text,
        pin: pin,
      );
      if (!mounted) return;
      if (profileError != null) {
        if (photoSaved) {
          setState(() {
            _draftPhotoPath = null;
            _draftPhotoBase64 = null;
            _draftPhotoBytes = null;
            _draftSizeKb = null;
          });
          showAppSnackBar(
            context,
            'Đã lưu ảnh thẻ, nhưng cập nhật hồ sơ thất bại: $profileError',
            isError: true,
          );
          return;
        }
        showAppSnackBar(context, profileError, isError: true);
        return;
      }

      showAppSnackBar(
        context,
        photoSaved
            ? 'Đã cập nhật hồ sơ và ảnh lên chip thẻ'
            : 'Đã ghi thông tin hồ sơ mới lên chip thẻ',
        isSuccess: true,
      );
      if (context.canPop()) {
        context.pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _savingLabel = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardCubit = context.watch<CardCubit>();
    final cardState = cardCubit.state;
    final remaining = cardCubit.cardPinSessionRemaining;
    final effectivePath = _draftPhotoPath ?? cardState.photoPath;
    final effectiveBytes = _draftPhotoBytes ?? cardState.photoBytes;
    final effectiveHasPhoto =
        cardState.hasPhoto ||
        _draftPhotoPath != null ||
        _draftPhotoBase64 != null;
    final effectiveSizeLabel = _draftSizeKb != null
        ? '${_draftSizeKb!.toStringAsFixed(1)} KB / 15 KB'
        : cardState.photoSizeLabel;

    return Stack(
      children: <Widget>[
        Scaffold(
          backgroundColor: AppColors.background,
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Column(
              children: <Widget>[
                AppScreenHeader(
                  key: const ValueKey<String>(CardKeys.profileScreen),
                  title: CardStrings.editProfileTitle,
                  subtitle: CardStrings.profileSubtitle,
                  onBack: _saving ? null : _onCancel,
                ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.spacingLg,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _CardPinSessionBanner(remaining: remaining),
                      const SizedBox(height: AppDimensions.spacingLg),
                      _ProfileFieldsCard(
                        studentName: cardState.studentName,
                        emailController: _emailController,
                        classController: _classController,
                        majorController: _majorController,
                      ),
                      const SizedBox(height: AppDimensions.spacingXl),
                      CardPhotoPreviewCard(
                        photoPath: effectivePath,
                        photoBytes: effectiveBytes,
                        hasPhoto: effectiveHasPhoto,
                        sizeLabel: effectiveSizeLabel,
                        onPick: _onPickPhoto,
                      ),
                      if (effectiveHasPhoto) ...<Widget>[
                        const SizedBox(height: AppDimensions.spacingMd),
                        AppButton(
                          key: const ValueKey<String>(CardKeys.photoDeleteButton),
                          label: CardStrings.photoDelete,
                          variant: AppButtonVariant.destructive,
                          expanded: true,
                          onPressedAsync: _onDeletePhoto,
                        ),
                      ],
                    ],
                  ),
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
                key: const ValueKey<String>(CardKeys.profileCancelButton),
                label: CardStrings.profileCancel,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: _saving ? null : _onCancel,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(CardKeys.profileSaveButton),
                label: CardStrings.profileSave,
                expanded: true,
                isLoading: _saving,
                onPressed: _saving ? null : () => unawaited(_onSave()),
              ),
            ),
          ],
        ),
      ),
    ),
        if (_saving)
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.onBackground.withValues(alpha: 0.35),
              child: Center(
                child: Material(
                  color: Colors.transparent,
                  child: AppCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const SizedBox.square(
                          dimension: AppDimensions.iconSizeLg,
                          child: CircularProgressIndicator(
                            strokeWidth: AppDimensions.loaderStrokeWidth,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        Text(
                          _savingLabel ?? 'Đang lưu thay đổi...',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelLg,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CardPinSessionBanner extends StatelessWidget {
  const _CardPinSessionBanner({required this.remaining});

  final Duration? remaining;

  @override
  Widget build(BuildContext context) {
    final active = remaining != null && remaining! > Duration.zero;
    final minutes = remaining?.inMinutes ?? 0;
    final seconds = (remaining?.inSeconds ?? 0) % 60;
    final message = active
        ? 'Phiên thẻ đã xác thực · còn ${minutes}p ${seconds.toString().padLeft(2, '0')}s (không cần nhập lại PIN)'
        : CardStrings.profileSessionHint;

    return AppNoticeBanner(
      icon: active ? Icons.verified_user_outlined : Icons.pin_outlined,
      title: active ? 'Phiên thẻ đang hoạt động' : 'Xác thực PIN qua hộp thoại',
      message: message,
    );
  }
}

class _ProfileFieldsCard extends StatelessWidget {
  const _ProfileFieldsCard({
    required this.studentName,
    required this.emailController,
    required this.classController,
    required this.majorController,
  });

  final String studentName;
  final TextEditingController emailController;
  final TextEditingController classController;
  final TextEditingController majorController;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(studentName, style: AppTextStyles.labelLg),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      CardStrings.profileFixedMeta,
                      style: AppTextStyles.monoMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                CardStrings.profileFixedLabel,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const Divider(height: AppDimensions.spacingLg * 2),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profileEmailInput),
            label: CardStrings.profileEmailLabel,
            controller: emailController,
            hintText: CardStrings.profileEmailHint,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (value) {
              final text = value?.trim() ?? '';
              if (!CardPinValidator.isValidEmail(text)) {
                return 'Email sinh viên không hợp lệ';
              }
              return null;
            },
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profileClassInput),
            label: CardStrings.profileClassLabel,
            controller: classController,
            hintText: CardStrings.profileClassHint,
            textInputAction: TextInputAction.next,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Vui lòng nhập lớp sinh hoạt'
                : null,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profileMajorInput),
            label: CardStrings.profileMajorLabel,
            controller: majorController,
            textInputAction: TextInputAction.done,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Vui lòng nhập chuyên ngành'
                : null,
          ),
        ],
      ),
    );
  }
}
