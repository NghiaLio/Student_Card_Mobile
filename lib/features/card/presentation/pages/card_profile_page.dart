import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/domain/card_pin_validator.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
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
  late final TextEditingController _emailController;
  late final TextEditingController _classController;
  late final TextEditingController _majorController;
  final TextEditingController _pinController = TextEditingController();
  String? _pinError;

  @override
  void initState() {
    super.initState();
    final state = context.read<CardCubit>().state;
    _emailController = TextEditingController(text: state.email);
    _classController = TextEditingController(text: state.className);
    _majorController = TextEditingController(text: state.major);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _classController.dispose();
    _majorController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.pop();
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();
    setState(() => _pinError = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final error = await context.read<CardCubit>().updateProfile(
      email: _emailController.text,
      className: _classController.text,
      major: _majorController.text,
      pin: _pinController.text.trim(),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _pinError = error);
      return;
    }
    showAppSnackBar(
      context,
      'Đã ghi thông tin hồ sơ mới lên chip thẻ',
      isSuccess: true,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cardState = context.watch<CardCubit>().state;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: <Widget>[
            AppScreenHeader(
              key: const ValueKey<String>(CardKeys.profileScreen),
              title: CardStrings.editProfileTitle,
              subtitle: CardStrings.profileSubtitle,
              onBack: _onCancel,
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
                      _ProfileFieldsCard(
                        studentName: cardState.studentName,
                        emailController: _emailController,
                        classController: _classController,
                        majorController: _majorController,
                      ),
                      const SizedBox(height: AppDimensions.spacingXl),
                      _PinConfirmCard(
                        pinController: _pinController,
                        errorText: _pinError,
                        onChanged: (_) => setState(() => _pinError = null),
                      ),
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
                onPressed: _onCancel,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(CardKeys.profileSaveButton),
                label: CardStrings.profileSave,
                expanded: true,
                onPressed: _onSave,
              ),
            ),
          ],
        ),
      ),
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
            textInputAction: TextInputAction.next,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Vui lòng nhập chuyên ngành'
                : null,
          ),
        ],
      ),
    );
  }
}

class _PinConfirmCard extends StatefulWidget {
  const _PinConfirmCard({
    required this.pinController,
    required this.errorText,
    required this.onChanged,
  });

  final TextEditingController pinController;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  State<_PinConfirmCard> createState() => _PinConfirmCardState();
}

class _PinConfirmCardState extends State<_PinConfirmCard> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            CardStrings.photoPinTitle,
            style: AppTextStyles.labelLg,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profilePinInput),
            hintText: CardStrings.pinChangeHint,
            semanticLabel: CardStrings.photoPinSemanticLabel,
            controller: widget.pinController,
            keyboardType: TextInputType.number,
            obscureText: _obscure,
            errorText: widget.errorText,
            style: AppTextStyles.monoMd,
            maxLength: CardStrings.pinDigitCount,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: widget.onChanged,
            suffix: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: AppDimensions.iconSize,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          const Text(
            CardStrings.profilePinNote,
            style: AppTextStyles.bodySm,
          ),
        ],
      ),
    );
  }
}
