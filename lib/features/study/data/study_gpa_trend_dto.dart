import 'package:student_card_mobile/features/study/presentation/cubit/semester_gpa_point.dart';

abstract final class SemesterGpaPointDto {
  static SemesterGpaPoint fromJson(Map<String, dynamic> json) {
    return SemesterGpaPoint(
      label: (json['label'] ?? '').toString(),
      gpa: ((json['gpa4'] ?? json['gpa']) as num?)?.toDouble() ?? 0,
    );
  }
}
