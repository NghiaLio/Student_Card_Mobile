typedef GradeCourseRecord = ({
  String name,
  String meta,
  String grade4,
  String letter,
  bool includeInGpa,
  bool successTone,
});

abstract final class StudyGradesData {
  static const String cumulativeLabel = 'GPA tích lũy (Hệ 4.0)';
  static const String cumulativeValue = '3.68';
  static const String creditsLabel = 'Tín chỉ tích lũy';
  static const String creditsValue = '96 / 132';
  static const String scale10Label = 'GPA Hệ 10';
  static const String scale10Value = '8.52 / 10';
  static const String semester2Label = 'GPA Học kỳ 2';
  static const String semester2Value = '3.75 / 4.0';
  static const String listTitle = 'Học kỳ 2 · 2025–2026';
  static const String listCount = '3 môn học';

  static const List<GradeCourseRecord> courses = <GradeCourseRecord>[
    (
      name: 'Phát triển ứng dụng di động',
      meta: '3 tín chỉ · Hệ 10: 9.2',
      grade4: '4.0',
      letter: 'A+',
      includeInGpa: true,
      successTone: true,
    ),
    (
      name: 'Cơ sở dữ liệu phân tán',
      meta: '3 tín chỉ · Hệ 10: 8.6',
      grade4: '3.7',
      letter: 'A',
      includeInGpa: true,
      successTone: true,
    ),
    (
      name: 'Giáo dục thể chất 2',
      meta: '1 tín chỉ · Hệ 10: 7.5',
      grade4: '3.0',
      letter: 'B',
      includeInGpa: false,
      successTone: false,
    ),
  ];
}
