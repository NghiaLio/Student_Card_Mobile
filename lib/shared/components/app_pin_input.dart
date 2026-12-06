import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

/// Reusable 6-digit PIN input backed by `pinput`.
class AppPinInput extends StatelessWidget {
  const AppPinInput({
    this.controller,
    this.focusNode,
    this.length = 6,
    this.obscureText = true,
    this.errorText,
    this.semanticLabel,
    this.onChanged,
    this.onCompleted,
    this.textInputAction = TextInputAction.done,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final int length;
  final bool obscureText;
  final String? errorText;
  final String? semanticLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final defaultTheme = PinTheme(
      width: AppDimensions.pinBoxWidth,
      height: AppDimensions.buttonHeight,
      textStyle: AppTextStyles.titleLg.copyWith(
        fontFamily: AppFonts.monoFallback,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.outline),
      ),
    );

    final focusedTheme = defaultTheme.copyDecorationWith(
      border: Border.all(
        color: AppColors.primary,
        width: AppDimensions.focusBorderWidth,
      ),
      color: AppColors.primaryContainer.withValues(alpha: 0.35),
    );

    final submittedTheme = defaultTheme.copyDecorationWith(
      border: Border.all(color: AppColors.onSurfaceVariant),
      color: AppColors.surfaceContainer,
    );

    final errorTheme = defaultTheme.copyDecorationWith(
      border: Border.all(color: AppColors.error),
      color: AppColors.errorContainer.withValues(alpha: 0.35),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: semanticLabel != null,
          label: semanticLabel,
          child: Pinput(
            controller: controller,
            focusNode: focusNode,
            length: length,
            obscureText: obscureText,
            textInputAction: textInputAction,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            defaultPinTheme: defaultTheme,
            focusedPinTheme: focusedTheme,
            submittedPinTheme: submittedTheme,
            errorPinTheme: errorTheme,
            forceErrorState: errorText != null,
            onChanged: onChanged,
            onCompleted: onCompleted,
          ),
        ),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: AppDimensions.spacingXs),
          Text(
            errorText!,
            style: AppTextStyles.labelSm.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
