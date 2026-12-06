import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

export 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());

  void toggleRememberDevice({bool? value}) {
    emit(state.copyWith(rememberDevice: value ?? !state.rememberDevice));
  }

  Future<bool> login({
    required String studentId,
    required String password,
    bool skipDelay = false,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    if (isClosed) return false;
    final trimmedId = studentId.trim();
    if (trimmedId.isEmpty || password.length < 6) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Vui lòng nhập MSSV/Email và mật khẩu tối thiểu 6 ký tự.',
        ),
      );
      return false;
    }
    emit(
      state.copyWith(
        studentId: trimmedId,
        isLoading: false,
        isAuthenticated: true,
        clearError: true,
      ),
    );
    return true;
  }

  Future<bool> loginWithBiometricOrNfc({bool skipDelay = false}) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (isClosed) return false;
    emit(
      state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        clearError: true,
      ),
    );
    return true;
  }

  void logout() {
    emit(
      state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        clearError: true,
      ),
    );
  }
}
