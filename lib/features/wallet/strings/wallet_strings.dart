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

  static const String topUpTitle = 'Nạp tiền vào ví';
  static const String topUpCurrentBalance = 'Số dư hiện tại: 475.000 đ';
  static const String topUpAmountTitle = 'Số tiền muốn nạp';
  static const String topUpMinAmount = 'Tối thiểu 10.000 đ';
  static const String topUpMinAmountError = 'Số tiền nạp tối thiểu 10.000 đ';
  static const String topUpMaxAmountError =
      'Số tiền nạp tối đa 5.000.000 đ / lần';
  static const String topUpAmountInitial = '200.000';
  static const String topUpUnit = 'đ';
  static const String topUpPresetsSemanticLabel = 'Mệnh giá nạp nhanh';
  static const String topUpSourceTitle = 'Nguồn tiền nạp';
  static const String topUpMethodVietqrTitle = 'Chuyển khoản VietQR 24/7';
  static const String topUpMethodVietqrSubtitle =
      'Miễn phí · Cộng số dư tức thì';
  static const String topUpMethodCounterTitle = 'Nạp tại quầy / POS căng-tin';
  static const String topUpMethodCounterSubtitle =
      'Trả tiền mặt hoặc chuyển khoản tại quầy · Tạo mã phiếu';
  static const String topUpFeeLabel = 'Phí giao dịch';
  static const String topUpFeeValue = 'Miễn phí (0 đ)';
  static const String topUpBalanceAfterLabel = 'Số dư sau nạp';
  static const String topUpContinue = 'Tiếp tục nạp tiền';

  static const String vietqrTitle = 'Chuyển khoản VietQR';
  static const String vietqrTxCode = 'Mã giao dịch #TOPUP-261205';
  static const String vietqrAmountLabel = 'Số tiền cần chuyển';
  static const String vietqrAmountValue = '200.000 đ';
  static const String vietqrExpiry = '14:52';
  static const String vietqrSemanticLabel = 'Mã VietQR chuyển khoản nạp tiền';
  static const String vietqrScanNote =
      'Mở ứng dụng ngân hàng bất kỳ để quét mã VietQR 24/7';
  static const String vietqrManualTitle = 'Hoặc chuyển khoản thủ công';
  static const String vietqrBankLabel = 'Ngân hàng';
  static const String vietqrBankValue = 'BIDV · CN Đại học';
  static const String vietqrAccountLabel = 'Số tài khoản';
  static const String vietqrAccountValue = '21510008899012';
  static const String vietqrHolderLabel = 'Chủ tài khoản';
  static const String vietqrHolderValue = 'TRUONG DH CONG NGHE';
  static const String vietqrContentLabel = 'Nội dung chuyển khoản';
  static const String vietqrContentValue = 'NAPVI SV20260001';
  static const String vietqrCopy = 'Chép';
  static const String vietqrCopied = 'Đã chép';
  static const String vietqrCopyAccountSemanticLabel = 'Sao chép số tài khoản';
  static const String vietqrCopyContentSemanticLabel =
      'Sao chép nội dung chuyển khoản';
  static const String vietqrDone = 'Tôi đã chuyển khoản';
  static const String topUpConfirmTitle = 'Xác nhận nạp tiền';
  static const String topUpConfirmAction = 'Xác nhận nạp';
  static const String txDetailLabel = 'Chi tiết';
  static const String txDetailClose = 'Đóng';
  static const String txEmptyMessage = 'Chưa có giao dịch nào.';
  static const String scanCameraUnavailable =
      'Chưa cấp quyền camera hoặc thiết bị không hỗ trợ quét trực tiếp.';
  static const String hiddenBalanceMask = '•••.••• đ';
  static const String vietqrExpired = 'Hết hạn';
  static const String vietqrRegenerate = 'Tạo mã mới';

  static const String navHome = AppStrings.navHome;
  static const String navCard = AppStrings.navCard;
  static const String navStudy = AppStrings.navStudy;
  static const String navWallet = AppStrings.navWallet;

  static const String txDefaultCreditTitle = 'Nhận tiền vào ví';
  static const String txDefaultDebitTitle = 'Chi tiêu từ ví';
  static const String frozenBadge = 'FROZEN';
  static const String frozenBannerTitle = 'Ví đang bị khóa';
  static const String frozenBannerBody =
      'Ví của bạn hiện đang bị tạm khóa. Vui lòng liên hệ Quản trị viên để được hỗ trợ.';
  static const String vietqrWaitingLabel =
      'Đang chờ nhận chuyển khoản tự động...';
  static const String vietqrCheckStatus = 'Kiểm tra giao dịch';
  static const String vietqrPendingToast =
      'Chưa ghi nhận giao dịch, vui lòng thử lại sau vài giây.';
  static const String vietqrMatchedToast =
      'Nạp tiền thành công! Số dư ví đã được cập nhật.';
  static const String vietqrRegeneratedToast =
      'Đã tạo mã QR mới thành công.';
  static const String vietqrRegenerateError =
      'Không thể làm mới mã QR. Vui lòng thử lại.';
  static const String payResumePendingTitle = 'Giao dịch đang xử lý';
  static const String payResumePendingBody =
      'Hệ thống thanh toán đang tạm bận sau khi thẻ đã ký. Bấm Thử lại để tiếp tục mà không trừ tiền 2 lần.';
  static const String payFrozenTitle = 'Ví đang bị khóa';
  static const String payInsufficientAction = 'Nạp tiền ngay';
  static const String payResumeAction = 'Kiểm tra & tiếp tục';
  static const String topUpCreateError =
      'Không thể tạo đơn nạp tiền. Vui lòng thử lại.';
  static const String vietqrExpiredError =
      'Mã QR đã hết hạn, vui lòng tạo mã mới.';
  static const String topUpActivePendingTitle =
      'Bạn có giao dịch nạp đang chờ';
  static const String topUpActivePendingAction = 'Tiếp tục nạp';
  static const String topUpCompletedRealtimeToast =
      'Nạp tiền vào ví thành công!';
  static const String counterTopUpTitle = 'Phiếu nạp tại quầy';
  static const String counterTopUpSubtitle =
      'Đưa mã phiếu cho thu ngân / POS căng-tin';
  static const String counterTopUpQrSemanticLabel =
      'Mã QR phiếu nạp tiền tại quầy';
  static const String counterTopUpNotice =
      'Đưa mã QR hoặc mã phiếu này cho thu ngân / quầy căng-tin. Số dư ví sẽ tự động cập nhật ngay khi quầy xác nhận.';
  static const String counterTopUpTxCodeLabel = 'Mã phiếu nạp';
  static const String counterTopUpCardSerialLabel = 'Số serial thẻ';
  static const String counterTopUpStudentCodeLabel = 'Mã sinh viên';
  static const String counterTopUpCheckStatus = 'Kiểm tra trạng thái';
  static const String counterTopUpPendingToast =
      'Phiếu nạp đang chờ thu ngân xác nhận.';
  static const String counterTopUpMatchedToast =
      'Đã nạp tiền tại quầy thành công!';
  static const String counterTopUpExpiredError =
      'Phiếu nạp đã hết hạn, vui lòng tạo phiếu mới.';
}
