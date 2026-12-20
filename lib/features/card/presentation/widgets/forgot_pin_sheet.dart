import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/error/user_error_mapper.dart';
import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/shared/components/components.dart';

Future<void> showForgotPinSheet(
  BuildContext context, {
  String initialIdentifier = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _ForgotPinSheetContent(
      initialIdentifier: initialIdentifier,
      parentContext: context,
    ),
  );
}

class _ForgotPinSheetContent extends StatefulWidget {
  const _ForgotPinSheetContent({
    required this.initialIdentifier,
    required this.parentContext,
  });

  final String initialIdentifier;
  final BuildContext parentContext;

  @override
  State<_ForgotPinSheetContent> createState() => _ForgotPinSheetContentState();
}

class _ForgotPinSheetContentState extends State<_ForgotPinSheetContent> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _identifierCtrl = TextEditingController(
    text: widget.initialIdentifier.trim(),
  );
  final TextEditingController _reasonCtrl = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorText = null);

    setupServiceLocator();
    final client = sl<ApiClient>();
    final endpoints = sl<ApiEndpoints>();
    try {
      final data = await client.postMap(
        endpoints.cardForgotPin,
        data: <String, dynamic>{
          'identifier': _identifierCtrl.text.trim(),
          'reason': _reasonCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      final msg = data['message']?.toString() ??
          'Đã gửi yêu cầu cấp lại mã PIN cho Admin.';
      Navigator.of(context).pop();
      if (widget.parentContext.mounted) {
        showAppSnackBar(widget.parentContext, msg, isSuccess: true);
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _errorText = formatUserError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppDimensions.pageMargin,
        right: AppDimensions.pageMargin,
        top: AppDimensions.spacingLg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppDimensions.spacingLg,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text('Yêu cầu cấp lại mã PIN', style: AppTextStyles.titleLg),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                'Yêu cầu sẽ được gửi tới Admin phê duyệt. Mã PIN tạm có thời hạn sẽ được gửi về email đã đăng ký.',
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              AppTextField(
                label: 'Mã sinh viên hoặc Email',
                controller: _identifierCtrl,
                hintText: 'SV20260001 hoặc a@school.edu.vn',
                validator: (v) => (v?.trim().isEmpty ?? true)
                    ? 'Vui lòng nhập mã sinh viên hoặc email'
                    : null,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              AppTextField(
                label: 'Lý do (tùy chọn)',
                controller: _reasonCtrl,
                hintText: 'Quên mã PIN thẻ sinh viên',
              ),
              if (_errorText != null) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  _errorText!,
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppDimensions.spacingLg),
              AppButton(
                label: 'Gửi yêu cầu cho Admin',
                expanded: true,
                onPressedAsync: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
