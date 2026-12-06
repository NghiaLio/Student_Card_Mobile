import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_text_field_type.dart';

export 'package:student_card_mobile/shared/components/app_text_field_type.dart';

/// Base text input component for Smart Student Card.
///
/// Provides label, required marker, helper text, focus-aware icon/label
/// tinting, built-in password/PIN visibility toggle, clear button, tap-outside
/// unfocus, and [AppTextFieldType] presets.
class AppTextField extends StatefulWidget {
  const AppTextField({
    this.type = AppTextFieldType.text,
    this.label,
    this.helperText,
    this.isRequired = false,
    this.controller,
    this.hintText,
    this.icon,
    this.suffix,
    this.keyboardType,
    this.obscureText,
    this.enableObscureToggle,
    this.obscureToggleKey,
    this.obscureToggleTooltip,
    this.showClearButton = false,
    this.showCounter = false,
    this.style,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.maxLength,
    this.maxLines = 1,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
    this.autovalidateMode,
    this.autofillHints,
    this.focusNode,
    this.unfocusOnTapOutside = true,
    this.onTap,
    this.onSubmitted,
    this.onChanged,
    this.semanticLabel,
    super.key,
  });

  final AppTextFieldType type;
  final String? label;
  final String? helperText;
  final bool isRequired;
  final TextEditingController? controller;
  final String? hintText;
  final IconData? icon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final bool? obscureText;
  final bool? enableObscureToggle;
  final Key? obscureToggleKey;
  final String? obscureToggleTooltip;
  final bool showClearButton;
  final bool showCounter;
  final TextStyle? style;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final int? maxLength;
  final int maxLines;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final bool unfocusOnTapOutside;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final String? semanticLabel;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _internalFocusNode;
  bool _isFocused = false;
  late bool _isObscured;
  bool _hasText = false;

  bool get _useInternalToggle =>
      widget.enableObscureToggle ??
      (widget.type.isSecret &&
          widget.obscureText == null &&
          widget.suffix == null);

  bool get _effectiveObscure => _useInternalToggle
      ? _isObscured
      : (widget.obscureText ?? widget.type.isSecret);

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText ?? widget.type.isSecret;
    _hasText = widget.controller?.text.isNotEmpty ?? false;
    _focusNode.addListener(_onFocusChange);
    widget.controller?.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      _internalFocusNode?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
      _isFocused = _focusNode.hasFocus;
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onTextChange);
      widget.controller?.addListener(_onTextChange);
      _hasText = widget.controller?.text.isNotEmpty ?? false;
    }
    if (!_useInternalToggle && oldWidget.obscureText != widget.obscureText) {
      _isObscured = widget.obscureText ?? widget.type.isSecret;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _internalFocusNode?.dispose();
    widget.controller?.removeListener(_onTextChange);
    super.dispose();
  }

  void _onFocusChange() {
    final next = _focusNode.hasFocus;
    if (next != _isFocused) setState(() => _isFocused = next);
  }

  void _onTextChange() {
    final next = widget.controller?.text.isNotEmpty ?? false;
    if (next != _hasText) setState(() => _hasText = next);
  }

  Color _accentColor() {
    if (!widget.enabled) return AppColors.onSurfaceVariant;
    if (widget.errorText != null) return AppColors.error;
    return _isFocused ? AppColors.primary : AppColors.onSurfaceVariant;
  }

  Widget? _buildSuffixIcon() {
    if (widget.suffix != null) return widget.suffix;
    if (_useInternalToggle) {
      return IconButton(
        key: widget.obscureToggleKey,
        tooltip: widget.obscureToggleTooltip,
        onPressed: widget.enabled
            ? () => setState(() => _isObscured = !_isObscured)
            : null,
        icon: Icon(
          _isObscured
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          size: AppDimensions.iconSizeCompact,
          color: _accentColor(),
        ),
      );
    }
    if (widget.showClearButton &&
        widget.controller != null &&
        _hasText &&
        widget.enabled &&
        !widget.readOnly) {
      return IconButton(
        onPressed: () {
          widget.controller?.clear();
          widget.onChanged?.call('');
        },
        icon: const Icon(
          Icons.close_rounded,
          size: AppDimensions.iconSizeCompact,
          color: AppColors.onSurfaceVariant,
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();
    final prefixIcon = widget.icon ?? widget.type.defaultIcon;
    final effectiveStyle =
        widget.style ??
        (widget.type == AppTextFieldType.pin
            ? AppTextStyles.monoMd
            : AppTextStyles.bodyMd);
    final labelColor = widget.errorText != null
        ? AppColors.error
        : (_isFocused ? AppColors.primary : AppColors.onSurface);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          Row(
            children: <Widget>[
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  style: AppTextStyles.labelLg.copyWith(color: labelColor),
                  child: Text(widget.label!),
                ),
              ),
              if (widget.isRequired)
                Text(
                  ' *',
                  style: AppTextStyles.labelLg.copyWith(color: AppColors.error),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXs),
        ],
        Semantics(
          container: widget.semanticLabel != null,
          label: widget.semanticLabel,
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType ?? widget.type.keyboardType,
            obscureText: _effectiveObscure,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            maxLength: widget.maxLength ?? widget.type.defaultMaxLength,
            maxLines: widget.maxLines,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            inputFormatters:
                widget.inputFormatters ?? widget.type.inputFormatters,
            validator: widget.validator,
            autovalidateMode: widget.autovalidateMode,
            autofillHints:
                widget.autofillHints ?? widget.type.defaultAutofillHints,
            onTap: widget.onTap,
            onTapOutside: widget.unfocusOnTapOutside
                ? (_) => FocusManager.instance.primaryFocus?.unfocus()
                : null,
            onFieldSubmitted: widget.onSubmitted,
            onChanged: widget.onChanged,
            style: effectiveStyle.copyWith(
              color: widget.enabled
                  ? AppColors.onSurface
                  : AppColors.onSurfaceVariant,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: AppTextStyles.bodySm.copyWith(
                fontFamily: AppTextStyles.bodyMd.fontFamily,
                letterSpacing: 0,
                color: AppColors.onSurfaceVariant,
              ),
              helperText: widget.helperText,
              helperStyle: AppTextStyles.bodySm,
              errorText: widget.errorText,
              counterText: widget.showCounter ? null : '',
              filled: true,
              fillColor: widget.enabled
                  ? AppColors.surface
                  : AppColors.surfaceContainer,
              prefixIcon: prefixIcon == null
                  ? null
                  : Icon(
                      prefixIcon,
                      size: AppDimensions.iconSizeCompact,
                      color: accent,
                    ),
              suffixIcon: _buildSuffixIcon(),
            ),
          ),
        ),
      ],
    );
  }
}
