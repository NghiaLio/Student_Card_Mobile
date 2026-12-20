import 'package:student_card_mobile/shared/strings/app_strings.dart';

abstract final class CardStrings {
  static const String headerTitle = 'Thẻ sinh viên';
  static const String headerSubtitle = 'Đọc nhanh không cần PIN · ECDSA P-256';
  static const String activeBadge = 'ACTIVE';

  static const String cardBrandLabel = 'THẺ SINH VIÊN THÔNG MINH';
  static const String cardName = 'Nguyễn Văn An';
  static const String cardStudentId = 'SV20260001';
  static const String cardMajor = 'CNTT · KTPM2026';
  static const String cardCohort = 'Khóa 2026–2030';
  static const String cardSerial = 'SN 261205-7CCF6E';
  static const String cardChipType = 'JAVA CARD · ECDSA';

  static const String tapQrNfc = 'Quẹt QR / NFC';
  static const String showCode = 'Mã QR / Barcode';

  static const String chipStatusTitle = 'Trạng thái trên chip';
  static const String pinAttemptsLabel = 'Lần thử PIN còn lại';
  static const String pinAttemptsValue = '9 / 9 (3 đợt)';
  static const String txCounterLabel = 'Bộ đếm giao dịch';
  static const String txCounterValue = 'TX #5';
  static const String ecdsaKeyLabel = 'Khóa mật mã ECDSA';
  static const String ecdsaKeyValue = 'Đã khởi tạo';

  static const String manageTitle = 'Quản lý thẻ (Yêu cầu PIN)';
  static const String changePinTitle = 'Đổi mã PIN 6 số';
  static const String changePinSubtitle = 'Không trùng PIN cũ hoặc PIN yếu';
  static const String editProfileTitle = 'Cập nhật hồ sơ & ảnh thẻ';
  static const String editProfileSubtitle =
      'Email, lớp, chuyên ngành & ảnh trên chip';
  static const String editPhotoTitle = 'Ảnh thẻ sinh viên';
  static const String editPhotoSubtitle = 'Tự động nén JPEG ≤ 15 KB';

  static const String dialogTitle = 'Mã quét thẻ sinh viên';
  static const String dialogSubtitle =
      'Cho máy POS hoặc đầu đọc quét trực tiếp';
  static const String dialogCloseTooltip = 'Đóng hộp thoại';
  static const String tabQr = 'QR Thanh toán';
  static const String tabBarcode = 'Barcode Thẻ';
  static const String qrHint =
      'Đưa mã QR cho máy POS hoặc thu ngân quét để thanh toán';
  static const String qrPayload = 'PAY-SV20260001';
  static const String qrRefresh = 'Tự làm mới 58s';
  static const String barcodeOwner = 'Nguyễn Văn An · KTPM2026';
  static const String barcodeHint =
      'Quét tại cổng thư viện, phòng thi hoặc điểm danh check-in / check-out';
  static const String barcodePurpose = 'Check-in / Ra vào';
  static const String close = 'Đóng';

  static const String pinVerifyTitle = 'Xác thực mã PIN';
  static const String pinVerifySubtitle =
      'Chính sách 6 số · Không lưu trên thiết bị';
  static const String pinCancelEntry = 'Hủy nhập PIN';
  static const String pinVerifyHeadline = 'Nhập mã PIN 6 chữ số';
  static const String pinVerifyTransaction =
      'Xác nhận giao dịch 25.000 đ tại CANTEEN-01';
  static const String pinKeypadSemanticLabel = 'Bàn phím số';
  static const String pinDotsSemanticLabel =
      'Đã nhập {filled} trên {total} chữ số';
  static const String pinBackspace = 'Xóa một số';
  static const String pinDigits = '1234567890';
  static const int pinDigitCount = 6;
  static const String pinDemoHint = 'PIN demo: 246810';
  static const String pinDemoPrefix = 'PIN hiện tại (demo): ';
  static const String pinShowTooltip = 'Hiện mã PIN';
  static const String pinHideTooltip = 'Ẩn mã PIN';
  static const String pinClearTooltip = 'Xóa toàn bộ';
  static const String pinSecureKeyboardLabel = 'Bàn phím bảo mật PIN';
  static const String pinHideKeyboardTooltip = 'Ẩn bàn phím';
  static const String pinTapDotsToType = 'Chạm vào ô PIN để mở bàn phím';
  static const String pinForgotAction = 'Quên mã PIN? Gửi yêu cầu cấp lại';
  static const String pinErrorTitle = 'Mã PIN không đúng, còn 8 lần thử';
  static const String pinErrorBody =
      'Sai 3 lần (đợt 1) tạm khóa 5 phút; sai tiếp 3 lần (đợt 2, còn 3 lần thử) tạm khóa 15 phút; sai 9 lần thẻ sẽ khóa cứng.';
  static const String pinMustChange9A0DTitle =
      'Bắt buộc đổi mã PIN mặc định (9A0D)';
  static const String pinMustChange9A0DBody =
      'Thẻ đang sử dụng mã PIN mặc định lần đầu. Vui lòng đổi mã PIN 6 số trước khi xác thực hoặc thanh toán.';
  static const String pinGoChangeAction = 'Đổi PIN ngay';

  static const String pinChangeTitle = 'Đổi mã PIN';
  static const String pinChangeSubtitle = 'Bắt buộc đổi PIN mặc định lần đầu';
  static const String pinChangeNotice =
      'Bạn cần đổi mã PIN mặc định lần đầu trước khi thực hiện thanh toán bằng thẻ.';
  static const String pinChangeCurrentLabel = 'Mã PIN hiện tại (6 số)';
  static const String pinChangeNewLabel = 'Mã PIN mới (6 số)';
  static const String pinChangeConfirmLabel = 'Xác nhận mã PIN mới';
  static const String pinCurrentHint = 'Mã pin hiện tại';
  static const String pinNewHint = 'Mã pin mới';
  static const String pinConfirmHint = 'Xác nhận mã pin mới';
  static const String pinChangeRules =
      'Quy tắc: Đúng 6 chữ số (0–9), không trùng PIN cũ và không dùng PIN yếu (000000, 111111, 123456, 654321).';
  static const String pinChangeSubmit = 'Lưu mã PIN mới';
  static const String pinLength = '6';

  static const String photoTitle = 'Ảnh thẻ sinh viên';
  static const String photoSubtitle = 'Tối đa 180×240 px · JPEG ≤ 15 KB';
  static const String photoPreviewSemanticLabel = 'Xem trước ảnh thẻ';
  static const String photoCurrentLabel = 'Ảnh hiện tại';
  static const String photoSizeBadge = '8.4 KB / 15 KB';
  static const String photoDimensions = '180×240';
  static const String photoPickAction = 'Chọn ảnh mới (JPEG / PNG)';
  static const String photoSourceTitle = 'Chọn nguồn ảnh thẻ';
  static const String photoSourceGallery = 'Chọn từ thư viện ảnh';
  static const String photoSourceCamera = 'Chụp ảnh mới';
  static const String photoDeleteTitle = 'Xóa ảnh thẻ sinh viên?';
  static const String photoDeleteConfirmMessage =
      'Ảnh trên chip Java Card sẽ bị xóa và cần xác thực lại khi cập nhật mới.';
  static const String photoEmptyLabel = 'Chưa có ảnh';
  static const String photoNote =
      'Hệ thống tự động thu gọn về 180×240 và nén dưới 15 KB trước khi lưu vào chip.';
  static const String photoPinTitle = 'Xác thực mã PIN 6 số';
  static const String photoPinSemanticLabel = 'Mã PIN 6 số';
  static const String photoPinNote =
      'Bắt buộc nhập PIN khi cập nhật hoặc xóa ảnh thẻ.';
  static const String photoDelete = 'Xóa ảnh';
  static const String photoUpdate = 'Cập nhật ảnh';

  static const String profileSubtitle =
      'Cập nhật thông tin & ảnh trên chip thẻ';
  static const String profileSessionHint =
      'Xác thực mã PIN qua hộp thoại (phiên thẻ có hiệu lực 5 phút).';
  static const String pinDialogSessionNote =
      'Phiên xác thực thẻ có hiệu lực trong 5 phút.';
  static const String profileFixedMeta = 'SV20260001 · CNTT';
  static const String profileFixedLabel = 'Cố định';
  static const String profileEmailLabel = 'Email sinh viên';
  static const String profileEmailValue = 'a@school.edu.vn';
  static const String profileEmailHint = 'newmail@school.edu.vn';
  static const String profileClassLabel = 'Lớp sinh hoạt';
  static const String profileClassValue = 'KTPM2026';
  static const String profileClassHint = 'KTPM2026B';
  static const String profileMajorLabel = 'Chuyên ngành';
  static const String profileMajorValue = 'Kỹ thuật phần mềm';
  static const String profilePinNote =
      'Yêu cầu nhập PIN để ghi thông tin mới lên chip thẻ.';
  static const String profileCancel = 'Hủy';
  static const String profileSave = 'Lưu lên chip thẻ';

  static const String navHome = AppStrings.navHome;
  static const String navCard = AppStrings.navCard;
  static const String navStudy = AppStrings.navStudy;
  static const String navWallet = AppStrings.navWallet;
}
