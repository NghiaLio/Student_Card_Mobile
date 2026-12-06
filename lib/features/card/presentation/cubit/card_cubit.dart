import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

export 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

class CardCubit extends Cubit<CardState> {
  CardCubit() : super(const CardState());

  bool verifyPin(String pin) {
    if (state.remainingPinAttempts <= 0) {
      return false;
    }
    if (pin == state.currentPin) {
      emit(state.copyWith(remainingPinAttempts: 9));
      return true;
    }
    final nextAttempts = (state.remainingPinAttempts - 1).clamp(0, 9);
    emit(state.copyWith(remainingPinAttempts: nextAttempts));
    return false;
  }

  String? changePin({
    required String currentPin,
    required String newPin,
    required String confirmPin,
  }) {
    if (currentPin.length != 6 ||
        newPin.length != 6 ||
        confirmPin.length != 6) {
      return 'Vui lòng nhập đầy đủ 6 chữ số cho cả 3 ô PIN.';
    }
    if (currentPin != state.currentPin) {
      return 'Mã PIN hiện tại không đúng (PIN mặc định: ${state.currentPin}).';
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
    emit(state.copyWith(currentPin: newPin, remainingPinAttempts: 9));
    return null;
  }

  String? updateProfile({
    required String email,
    required String className,
    required String major,
    required String pin,
  }) {
    final trimmedEmail = email.trim();
    final trimmedClass = className.trim();
    final trimmedMajor = major.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmedEmail)) {
      return 'Email sinh viên không đúng định dạng.';
    }
    if (trimmedClass.isEmpty || trimmedMajor.isEmpty) {
      return 'Vui lòng điền đầy đủ lớp sinh hoạt và chuyên ngành.';
    }
    if (pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    emit(
      state.copyWith(
        email: trimmedEmail,
        className: trimmedClass,
        major: trimmedMajor,
      ),
    );
    return null;
  }

  String? updatePhoto({
    required String pin,
    String? photoPath,
    double? sizeKb,
  }) {
    if (pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    emit(
      state.copyWith(
        photoPath: photoPath ?? state.photoPath,
        photoSizeKb: sizeKb ?? state.photoSizeKb,
        hasPhoto: true,
      ),
    );
    return null;
  }

  String? deletePhoto({required String pin}) {
    if (pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    emit(
      state.copyWith(
        clearPhotoPath: true,
        photoSizeKb: 0,
        hasPhoto: false,
      ),
    );
    return null;
  }

  int incrementTxCounter() {
    final next = state.txCounter + 1;
    emit(state.copyWith(txCounter: next));
    return next;
  }
}
