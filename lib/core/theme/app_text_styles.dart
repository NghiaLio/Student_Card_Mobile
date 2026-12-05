import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';

/// Smart Student Card v2.0 design tokens — typography.
///
/// Target three-font system:
/// - [AppFonts.display] (Wix Madefor Display) for titles
/// - [AppFonts.body] (Instrument Sans) for content
/// - [AppFonts.mono] (Red Hat Mono) for student IDs, card numbers,
///   transaction codes, GPA and financial figures (tabular-nums).
abstract final class AppFonts {
  static const String display = 'Wix Madefor Display';
  static const String body = 'Instrument Sans';
  static const String mono = 'Red Hat Mono';

  // Cross-platform generic fallback used until [mono] is bundled.
  static const String monoFallback = 'monospace';
}

// TODO(student-card-team): bundle Wix Madefor Display, Instrument Sans and Red Hat Mono under assets/fonts/, declare them in pubspec.yaml flutter fonts section, then pass AppFonts.display/body as fontFamily on the display/body styles and swap AppFonts.monoFallback for AppFonts.mono in monoMd.
abstract final class AppTextStyles {
  static const TextStyle displayLg = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 44 / 36,
    letterSpacing: -0.5,
    color: AppColors.onBackground,
  );

  static const TextStyle displayLgMobile = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.25,
    color: AppColors.onBackground,
  );

  static const TextStyle headlineLg = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 30 / 24,
    letterSpacing: -0.2,
    color: AppColors.onBackground,
  );

  static const TextStyle headlineMd = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 26 / 20,
    color: AppColors.onBackground,
  );

  static const TextStyle titleLg = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 24 / 17,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyMd = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    color: AppColors.onSurface,
  );

  static const TextStyle bodySm = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 19 / 13,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle labelLg = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    color: AppColors.onSurface,
  );

  static const TextStyle labelSm = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle monoMd = TextStyle(
    fontFamily: AppFonts.monoFallback,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    color: AppColors.onSurface,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static const TextStyle monoSm = TextStyle(
    fontFamily: AppFonts.monoFallback,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 19 / 13,
    color: AppColors.onSurface,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
}
