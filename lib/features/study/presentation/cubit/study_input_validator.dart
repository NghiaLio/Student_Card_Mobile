import 'package:student_card_mobile/features/study/strings/study_strings.dart';

/// Pure input validators and parsers for study forms.
abstract final class StudyInputValidator {
  static double? parseDecimal(String? raw) {
    final normalized = raw?.trim().replaceAll(',', '.');
    if (normalized == null || normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  static String? validateScoreInput(String? value) {
    final parsed = parseDecimal(value);
    if (parsed == null || parsed < 0 || parsed > 10) {
      return StudyStrings.addCourseScoreError;
    }
    return null;
  }

  static String? validateCreditsInput(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 1 || parsed > 10) {
      return StudyStrings.addCourseCreditsError;
    }
    return null;
  }

  static String? validateGpaScoreInput(String? value) {
    final parsed = parseDecimal(value);
    if (parsed == null || parsed < 0 || parsed > 10) {
      return StudyStrings.gpaRuleScoreError;
    }
    return null;
  }

  static String? validateGpaScaleInput(String? value) {
    final parsed = parseDecimal(value);
    if (parsed == null || parsed < 0 || parsed > 4) {
      return StudyStrings.gpaRuleScaleError;
    }
    return null;
  }

  static int? parseMinutes(String hhmm) {
    final parts = hhmm.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }
}
