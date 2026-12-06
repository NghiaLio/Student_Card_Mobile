import 'package:student_card_mobile/shared/strings/app_strings.dart';

abstract final class WalletStrings {
  static const String headerTitle = 'Ví sinh viên';
  static const String headerSubtitle = 'Quản lý số dư & lịch sử thanh toán';
  static const String activeBadge = 'ACTIVE';

  static const String balanceLabel = 'Số dư khả dụng';
  static const String balanceValue = '475.000 đ';
  static const String payAction = 'Thanh toán';
  static const String topUpAction = 'Nạp tiền';

  static const String tabWalletTx = 'Giao dịch ví';
  static const String tabCardPayments = 'Thanh toán thẻ';

  static const String tx1Title = 'Cơm trưa căn tin';
  static const String tx1Meta = '05/12/2026 · 14:20 · CANTEEN-01';
  static const String tx1Amount = '-25.000 đ';
  static const String tx2Title = 'Nạp tiền vào ví';
  static const String tx2Meta = '03/12/2026 · 09:15 · Chuyển khoản';
  static const String tx2Amount = '+500.000 đ';
  static const String tx3Title = 'In tài liệu thư viện';
  static const String tx3Meta = '01/12/2026 · 16:05 · LIBRARY-POS';
  static const String tx3Amount = '-12.000 đ';

  static const String pay1Title = 'CANTEEN-01 · TX #6';
  static const String pay1Meta = 'pos-order-20261205-0001 · COMPLETED';
  static const String pay1Amount = '25.000 đ';

  static const String scanTitle = 'Quét QR thanh toán';
  static const String scanSubtitle = 'Quét mã QR tại quầy POS';
  static const String scanAmount = '475.000 đ';
  static const String scanFrameSemanticLabel = 'Khung quét mã QR';
  static const String scanFrameHint = 'Đặt mã QR vào giữa khung';
  static const String scanFlashlight = 'Đèn pin';
  static const String scanPickImage = 'Chọn ảnh QR';
  static const String scanManualTitle = 'Hoặc nhập mã quầy POS';
  static const String scanManualHint = 'Ví dụ: CANTEEN-01';
  static const String scanManualSemanticLabel = 'Mã quầy POS';
  static const String scanManualSubmit = 'Tiếp tục';
  static const String scanManualNote =
      'Sau khi quét mã, ứng dụng sẽ hiển thị chi tiết đơn hàng và yêu cầu mã PIN 6 số.';

  static const String payConfirmTitle = 'Xác nhận thanh toán';
  static const String payConfirmSubtitle = 'Ký số ECDSA P-256 & Trừ ví Atomic';
  static const String payAmountLabel = 'Số tiền thanh toán';
  static const String payAmountValue = '25.000 đ';
  static const String payMerchantLine = 'CANTEEN-01 · Cơm trưa căn tin';
  static const String payDetailsTitle = 'Chi tiết giao dịch';
  static const String payOrderIdLabel = 'Mã đơn (Idempotency)';
  static const String payOrderIdValue = 'pos-20261205-0001';
  static const String payCurrentBalanceLabel = 'Số dư hiện tại';
  static const String payCurrentBalanceValue = '475.000 đ';
  static const String payBalanceAfterLabel = 'Số dư sau thanh toán';
  static const String payBalanceAfterValue = '450.000 đ';
  static const String payTxCounterLabel = 'Bộ đếm giao dịch tiếp theo';
  static const String payTxCounterValue = 'TX #6';
  static const String paySafetyNote =
      'Giao dịch được bảo vệ bởi challenge 32-byte và chữ ký ECDSA P-256 trên chip thẻ.';
  static const String payCancel = 'Hủy';
  static const String payConfirmPin = 'Xác nhận & Nhập PIN';

  static const String paySuccessTitle = 'Thanh toán thành công';
  static const String receiptSemanticTitle = 'Chi tiết biên lai';
  static const String receiptOrderIdLabel = 'Mã đơn';
  static const String receiptSignatureLabel = 'Xác thực chữ ký';
  static const String receiptSignatureValue = 'ECDSA Verified · TX #6';
  static const String receiptTimeLabel = 'Thời gian';
  static const String receiptTimeValue = '05/12/2026 · 14:20';
  static const String receiptBalanceLabel = 'Số dư ví mới';
  static const String goHome = 'Về Trang chủ';

  static const String payFailureTitle = 'Thanh toán thất bại';
  static const String payFailureReasonTitle = 'Số dư ví không đủ';
  static const String payFailureReasonBody =
      'Số dư ví không đủ để thực hiện giao dịch. Vui lòng nạp thêm tiền vào ví.';
  static const String payFailureStatusLabel = 'Trạng thái';
  static const String payFailureStatusValue = 'Không thành công';
  static const String payFailureRetryNote =
      'Nếu gặp lỗi mạng hoặc 503, hãy kiểm tra lịch sử thanh toán trước khi quẹt lại.';
  static const String payFailureCheckHistory = 'Kiểm tra lịch sử';
  static const String payFailureRetry = 'Thử lại';

  static const String navHome = AppStrings.navHome;
  static const String navCard = AppStrings.navCard;
  static const String navStudy = AppStrings.navStudy;
  static const String navWallet = AppStrings.navWallet;
}
