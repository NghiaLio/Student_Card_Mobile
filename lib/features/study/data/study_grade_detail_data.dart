typedef ComponentScoreRecord = ({
  String name,
  String weight,
  String score,
});

abstract final class StudyGradeDetailData {
  static const String codeLine = 'IT4420 · 3 tín chỉ';
  static const String courseName = 'Phát triển ứng dụng di động';
  static const String badgeLabel = 'A+ · Đạt';
  static const String finalLabel = 'Điểm tổng kết (Hệ 10)';
  static const String finalScore = '9.2';
  static const String gpaLabel = 'Quy đổi GPA (Hệ 4)';
  static const String gpaScore = '4.0';
  static const String breakdownTitle = 'Điểm thành phần';
  static const String settingsTitle = 'Thiết lập tính GPA';
  static const String includeLabel = 'Tính vào GPA tích lũy';
  static const String includeHint =
      'Tắt nếu môn học không tính điểm trung bình';
  static const String sourceLabel = 'Nguồn dữ liệu';
  static const String sourceValue = 'Nhập từ bảng điểm PDF (AI)';

  static const List<ComponentScoreRecord> components = <ComponentScoreRecord>[
    (
      name: 'Chuyên cần & Bài tập',
      weight: 'Trọng số: 10%',
      score: '10.0',
    ),
    (
      name: 'Giữa kỳ & Thực hành',
      weight: 'Trọng số: 30%',
      score: '9.0',
    ),
    (name: 'Thi cuối kỳ', weight: 'Trọng số: 60%', score: '9.2'),
  ];
}
