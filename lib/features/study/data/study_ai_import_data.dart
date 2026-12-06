typedef AiImportPreviewRecord = ({
  String name,
  String meta,
});

abstract final class StudyAiImportData {
  static const String fileName = 'TKB_HK2_2026.png';
  static const String quotaNote = 'Phân tích bằng Gemini AI · Còn 9/10 lượt hôm nay';
  static const String semesterLabel = 'Học kỳ áp dụng';
  static const String semesterValue = 'HK2 · 2025–2026';
  static const String modeLabel = 'Chế độ lưu';
  static const String modeValue = 'Thay thế cũ';
  static const String previewTitle = 'Dữ liệu nhận diện (3)';
  static const String validBadge = 'Hợp lệ';
  static const String newBadge = 'MỚI';

  static const List<AiImportPreviewRecord> rows = <AiImportPreviewRecord>[
    (
      name: 'Phát triển ứng dụng di động',
      meta: 'Thứ 5 · 09:30 – 11:30 · B304',
    ),
    (
      name: 'An toàn và Bảo mật thông tin',
      meta: 'Thứ 5 · 13:30 – 15:30 · C102',
    ),
    (name: 'Cơ sở dữ liệu phân tán', meta: 'Thứ 6 · 07:30 – 09:30 · A201'),
  ];
}
