import 'package:flutter/material.dart';

/// Smart Student Card v2.0 design tokens — colors.
///
/// Minimalist Utility palette: neutral white/gray base, single warm orange
/// accent ([primary]) and business state colors (success/warning/error).
abstract final class AppColors {
  static const Color primary = Color(0xFFC65300);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFFFF7ED);
  static const Color onPrimaryContainer = Color(0xFF9A3412);

  static const Color secondary = Color(0xFF475569);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFF1F5F9);
  static const Color onSecondaryContainer = Color(0xFF1E293B);

  static const Color background = Color(0xFFF8FAFC);
  static const Color onBackground = Color(0xFF0F172A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color onSurfaceContainer = Color(0xFF334155);
  static const Color surfaceDim = Color(0xFFE2E8F0);
  static const Color onSurfaceVariant = Color(0xFF475569);

  static const Color outline = Color(0xFFCBD5E1);
  static const Color outlineVariant = Color(0xFFE2E8F0);

  static const Color success = Color(0xFF15803D);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF14532D);

  static const Color warning = Color(0xFFB45309);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    tertiary: primary,
    onTertiary: onPrimary,
    tertiaryContainer: primaryContainer,
    onTertiaryContainer: onPrimaryContainer,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: surface,
    onSurface: onSurface,
    surfaceContainerHighest: surfaceContainer,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    outlineVariant: outlineVariant,
    inverseSurface: onBackground,
    onInverseSurface: background,
    inversePrimary: primary,
    shadow: Color(0x140F172A),
    scrim: Color(0x660F172A),
  );
}
