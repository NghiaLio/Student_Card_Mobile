import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    this.label,
    this.controller,
    this.hintText,
    this.icon,
    this.suffix,
    this.keyboardType,
    this.obscureText = false,
    this.style,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.maxLength,
    this.maxLines = 1,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
    this.autofillHints,
    this.focusNode,
    this.onTap,
    this.onSubmitted,
    this.onChanged,
    this.semanticLabel,
    super.key,
  });

  final String? label;
  final TextEditingController? controller;
  final String? hintText;
  final IconData? icon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextStyle? style;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final int? maxLength;
  final int maxLines;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(label!, style: AppTextStyles.labelLg),
          const SizedBox(height: AppDimensions.spacingXs),
        ],
        Semantics(
          container: semanticLabel != null,
          label: semanticLabel,
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            obscureText: obscureText,
            enabled: enabled,
            readOnly: readOnly,
            maxLength: maxLength,
            maxLines: maxLines,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            validator: validator,
            autofillHints: autofillHints,
            onTap: onTap,
            onFieldSubmitted: onSubmitted,
            onChanged: onChanged,
            style: style ?? AppTextStyles.bodyMd,
            decoration: InputDecoration(
              hintText: hintText,
              errorText: errorText,
              counterText: '',
              prefixIcon: icon == null
                  ? null
                  : Icon(
                      icon,
                      size: AppDimensions.iconSize,
                      color: AppColors.onSurfaceVariant,
                    ),
              suffixIcon: suffix,
            ),
          ),
        ),
      ],
    );
  }
}
