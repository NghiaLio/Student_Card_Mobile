import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

abstract final class CardPinValidator {
  static String? validateChangePin({
    required String currentPin,
    required String newPin,
    required String confirmPin,
    required String expectedPin,
  }) {
    if (currentPin.length != 6 ||
        newPin.length != 6 ||
        confirmPin.length != 6) {
      return 'Vui lòng nhập đầy đủ 6 chữ số cho cả 3 ô PIN.';
    }
    if (ApiConfig.useMockApi && currentPin != expectedPin) {
      return 'Mã PIN hiện tại không đúng (PIN mặc định: $expectedPin).';
    }
    if (newPin == currentPin) {
      return 'Mã PIN mới không được trùng với mã PIN hiện tại.';
    }
    if (CardState.weakPins.contains(newPin)) {
      return 'Không được dùng mã PIN yếu (000000, 111111, 123456, 654321...).';
    }
    if (newPin != confirmPin) {
      return 'Xác nhận mã PIN mới không khớp.';
    }
    return null;
  }

  static String? validateProfile({
    required String email,
    required String className,
    required String major,
    required String pin,
    required String expectedPin,
  }) {
    if (!isValidEmail(email)) {
      return 'Email sinh viên không đúng định dạng.';
    }
    if (className.isEmpty || major.isEmpty) {
      return 'Vui lòng điền đầy đủ lớp sinh hoạt và chuyên ngành.';
    }
    if (ApiConfig.useMockApi && pin != expectedPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: $expectedPin).';
    }
    return null;
  }

  static bool isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
}
