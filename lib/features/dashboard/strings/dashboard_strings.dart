import 'package:student_card_mobile/shared/strings/app_strings.dart';

abstract final class DashboardStrings {
  static const String headerName = 'Nguyễn Văn An';
  static const String headerStudentId = 'SV20260001 · KTPM2026';
  static const String quickQrTooltip = 'Mở mã QR thẻ nhanh';

  static const String walletTitle = 'Thẻ & Ví sinh viên';
  static const String walletBadge = 'ACTIVE';
  static const String balanceLabel = 'Số dư khả dụng';
  static const String balanceValue = '475.000 đ';
  static const String chipCounterLabel = 'Bộ đếm chip';
  static const String chipCounterValue = 'TX #5';
  static const String tapCard = 'Quẹt thẻ';
  static const String pay = 'Thanh toán';

  static const String studyTitle = 'Học tập hôm nay';
  static const String viewAll = 'Xem tất cả';
  static const String gpaLabel = 'GPA tích lũy (Hệ 4.0)';
  static const String gpaValue = '3.68';
  static const String creditsValue = '· 96 / 132 tín chỉ';

  static const String nextClassEyebrow = 'TIẾT HỌC TIẾP THEO';
  static const String nextClassTime = '09:30 – 11:30';
  static const String nextClassTitle = 'Phát triển ứng dụng di động';
  static const String nextClassTodayPrefix = 'Hôm nay · ';
  static const String nextClassMeta =
      'Hôm nay · Phòng B304 · Giảng viên Trần Minh';
  static const String profileCardAction = 'Hồ sơ thẻ sinh viên';
  static const String logoutAction = 'Đăng xuất';
  static const String logoutConfirmTitle = 'Đăng xuất tài khoản?';
  static const String logoutConfirmMessage =
      'Bạn có chắc muốn đăng xuất khỏi ứng dụng Smart Student Card?';
  static const String hiddenBalanceMask = '•••.••• đ';

  static const String nextExamEyebrow = 'LỊCH THI GẦN NHẤT';
  static const String nextExamTime = '12/12 · 07:30';
  static const String nextExamTitle = 'Cơ sở dữ liệu phân tán';
  static const String nextExamMeta =
      'Phòng A201 · Hình thức: Trắc nghiệm & Tự luận';

  static const String campusTitle = 'Cổng thông tin';
  static const String campusAcademicTitle = 'Cổng đào tạo';
  static const String campusAcademicSubtitle = 'Đăng ký học phần & thông báo';
  static const String campusLibraryTitle = 'Thư viện số';
  static const String campusLibrarySubtitle =
      'Tra cứu giáo trình & phòng tự học';
  static const String campusScholarshipTitle = 'Học bổng & CTSV';
  static const String campusScholarshipSubtitle =
      'Hồ sơ học bổng & mở khóa thẻ';

  static const String navHome = AppStrings.navHome;
  static const String navCard = AppStrings.navCard;
  static const String navStudy = AppStrings.navStudy;
  static const String navWallet = AppStrings.navWallet;
}
