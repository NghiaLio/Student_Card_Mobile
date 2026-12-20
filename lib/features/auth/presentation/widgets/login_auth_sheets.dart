import 'dart:async';

import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/error/user_error_mapper.dart';
import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/forgot_pin_sheet.dart';
import 'package:student_card_mobile/shared/components/components.dart';

abstract final class LoginAuthSheets {
  static Future<void> showForgotPassword(
    BuildContext context, {
    required String initialEmail,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _ForgotPasswordOtpSheet(
        initialIdentifier: initialEmail.trim(),
        parentContext: context,
      ),
    );
  }

  static Future<void> showForgotPin(
    BuildContext context, {
    required String initialIdentifier,
  }) => showForgotPinSheet(
    context,
    initialIdentifier: initialIdentifier.trim(),
  );
}

class _ForgotPasswordOtpSheet extends StatefulWidget {
  const _ForgotPasswordOtpSheet({
    required this.initialIdentifier,
    required this.parentContext,
  });

  final String initialIdentifier;
  final BuildContext parentContext;

  @override
  State<_ForgotPasswordOtpSheet> createState() =>
      _ForgotPasswordOtpSheetState();
}

class _ForgotPasswordOtpSheetState extends State<_ForgotPasswordOtpSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _identifierCtrl = TextEditingController(
    text: widget.initialIdentifier,
  );
  final TextEditingController _otpCtrl = TextEditingController();
  final TextEditingController _newPasswordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();

  int _step = 0; // 0: identifier, 1: otp, 2: new password
  String? _maskedEmail;
  String? _resetToken;
  String? _errorText;
  Timer? _resendTimer;
  int _resendSeconds = 0;

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _identifierCtrl.dispose();
    _otpCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (_step == 0 && !(_formKey.currentState?.validate() ?? false)) return;
    if (_step == 1 && _resendSeconds > 0) return;
    setState(() => _errorText = null);

    setupServiceLocator();
    final client = sl<ApiClient>();
    final endpoints = sl<ApiEndpoints>();
    try {
      final data = await client.postMap(
        endpoints.forgotPassword,
        data: <String, dynamic>{'identifier': _identifierCtrl.text.trim()},
      );
      if (!mounted) return;
      setState(() {
        _maskedEmail = data['masked_email']?.toString();
        _step = 1;
      });
      _startResendCooldown();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _errorText = formatUserError(e));
    }
  }

  Future<void> _verifyOtp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorText = null);

    setupServiceLocator();
    final client = sl<ApiClient>();
    final endpoints = sl<ApiEndpoints>();
    try {
      final data = await client.postMap(
        endpoints.verifyResetOtp,
        data: <String, dynamic>{
          'identifier': _identifierCtrl.text.trim(),
          'otp': _otpCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      setState(() {
        _resetToken = data['reset_token']?.toString();
        _step = 2;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _errorText = formatUserError(e));
    }
  }

  Future<void> _resetPassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorText = null);

    setupServiceLocator();
    final client = sl<ApiClient>();
    final endpoints = sl<ApiEndpoints>();
    try {
      await client.postMap(
        endpoints.resetPassword,
        data: <String, dynamic>{
          'reset_token': _resetToken ?? '',
          'new_password': _newPasswordCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      if (widget.parentContext.mounted) {
        showAppSnackBar(
          widget.parentContext,
          'Đổi mật khẩu thành công. Vui lòng đăng nhập lại.',
          isSuccess: true,
        );
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _errorText = formatUserError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_step) {
      0 => AppStrings.loginForgotTitle,
      1 => 'Xác thực mã OTP',
      _ => 'Đặt mật khẩu mới',
    };
    final subtitle = switch (_step) {
      0 => 'Nhập mã sinh viên hoặc email để nhận mã OTP 6 số.',
      1 => 'Đã gửi mã OTP tới ${_maskedEmail ?? "email của bạn"}.',
      _ => 'Nhập mật khẩu mới (tối thiểu 6 ký tự).',
    };

    return Padding(
      padding: EdgeInsets.only(
        left: AppDimensions.pageMargin,
        right: AppDimensions.pageMargin,
        top: AppDimensions.spacingLg,
        bottom:
            MediaQuery.of(context).viewInsets.bottom + AppDimensions.spacingLg,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (_step > 0)
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Quay lại bước trước',
                      onPressed: () {
                        setState(() {
                          _errorText = null;
                          _step -= 1;
                        });
                      },
                    ),
                  Expanded(child: Text(title, style: AppTextStyles.titleLg)),
                  AppBadge(
                    label: 'Bước ${_step + 1}/3',
                    tone: AppBadgeTone.primary,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                subtitle,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              if (_step == 0)
                AppTextField(
                  label: 'Mã sinh viên hoặc Email',
                  controller: _identifierCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? AppStrings.loginForgotMissingEmail
                      : null,
                ),
              if (_step == 1)
                AppTextField(
                  label: 'Mã OTP (6 số)',
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  validator: (v) => RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '')
                      ? null
                      : 'Vui lòng nhập đủ 6 chữ số OTP',
                ),
              if (_step == 2) ...<Widget>[
                AppTextField(
                  label: 'Mật khẩu mới',
                  controller: _newPasswordCtrl,
                  type: AppTextFieldType.password,
                  validator: (v) => (v?.trim().length ?? 0) < 6
                      ? 'Mật khẩu tối thiểu 6 ký tự'
                      : null,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                AppTextField(
                  label: 'Xác nhận mật khẩu mới',
                  controller: _confirmPasswordCtrl,
                  type: AppTextFieldType.password,
                  validator: (v) => v?.trim() != _newPasswordCtrl.text.trim()
                      ? 'Mật khẩu xác nhận không khớp'
                      : null,
                ),
              ],
              if (_errorText != null) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  _errorText!,
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppDimensions.spacingLg),
              if (_step == 0)
                AppButton(
                  label: 'Gửi mã OTP',
                  expanded: true,
                  onPressedAsync: _sendOtp,
                ),
              if (_step == 1) ...<Widget>[
                AppButton(
                  label: 'Xác nhận OTP',
                  expanded: true,
                  onPressedAsync: _verifyOtp,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                AppButton(
                  label: _resendSeconds > 0
                      ? 'Gửi lại mã OTP (${_resendSeconds}s)'
                      : 'Gửi lại mã OTP',
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressedAsync: _resendSeconds > 0 ? null : _sendOtp,
                ),
              ],
              if (_step == 2)
                AppButton(
                  label: 'Lưu mật khẩu mới',
                  expanded: true,
                  onPressedAsync: _resetPassword,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
