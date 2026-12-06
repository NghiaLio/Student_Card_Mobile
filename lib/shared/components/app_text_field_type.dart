import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Input presets supported by `AppTextField`.
enum AppTextFieldType {
  /// Standard text input.
  text,

  /// Password input with built-in obscure toggle and password autofill.
  password,

  /// 6-digit numeric PIN input with monospace typography and eye toggle.
  pin,

  /// Integer-only numeric input.
  number,

  /// Decimal numeric input (supports `.` and `,`).
  decimal;

  bool get isSecret =>
      this == AppTextFieldType.password || this == AppTextFieldType.pin;

  TextInputType? get keyboardType => switch (this) {
    AppTextFieldType.password => TextInputType.visiblePassword,
    AppTextFieldType.pin || AppTextFieldType.number => TextInputType.number,
    AppTextFieldType.decimal => const TextInputType.numberWithOptions(
      decimal: true,
    ),
    AppTextFieldType.text => null,
  };

  List<TextInputFormatter>? get inputFormatters => switch (this) {
    AppTextFieldType.pin || AppTextFieldType.number => <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ],
    AppTextFieldType.decimal => <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
    ],
    AppTextFieldType.text || AppTextFieldType.password => null,
  };

  IconData? get defaultIcon => switch (this) {
    AppTextFieldType.password => Icons.lock_outline,
    AppTextFieldType.pin => Icons.pin_outlined,
    _ => null,
  };

  int? get defaultMaxLength => this == AppTextFieldType.pin ? 6 : null;

  Iterable<String>? get defaultAutofillHints =>
      this == AppTextFieldType.password
          ? const <String>[AutofillHints.password]
          : null;
}
