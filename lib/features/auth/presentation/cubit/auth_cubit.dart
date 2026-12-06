import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

export 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({SessionStore? sessionStore})
    : _sessionStore = sessionStore ?? SessionStore(),
      super(const AuthState());

  final SessionStore _sessionStore;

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
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'access_token': 'demo_access_token',
      'refresh_token': 'demo_refresh_token',
      'student_id': _resolveStudentCode(trimmedId),
      'card_id': 'card-sv20260001',
      'wallet_id': 'wallet-sv20260001',
      'must_change_pin': false,
    });
    _applySession(dto, loginIdentifier: trimmedId);
    return true;
  }

  Future<bool> loginWithBiometricOrNfc({bool skipDelay = false}) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (isClosed) return false;
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'access_token': 'demo_access_token',
      'refresh_token': 'demo_refresh_token',
      'student_id': _resolveStudentCode(state.studentId),
      'card_id': 'card-sv20260001',
      'wallet_id': 'wallet-sv20260001',
      'must_change_pin': false,
    });
    _applySession(dto, loginIdentifier: state.studentId);
    return true;
  }

  void applyLoginResponse(AuthLoginResponseDto dto, {String? loginIdentifier}) {
    _applySession(dto, loginIdentifier: loginIdentifier);
  }

  void clearMustChangePin() {
    _sessionStore.mustChangePin = false;
    emit(state.copyWith(mustChangePin: false));
  }

  void logout() {
    _sessionStore.clear();
    emit(
      state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        clearError: true,
        clearSession: true,
      ),
    );
  }

  void _applySession(
    AuthLoginResponseDto dto, {
    String? loginIdentifier,
  }) {
    _sessionStore.saveFromLogin(
      studentId: dto.studentId,
      cardId: dto.cardId,
      walletId: dto.walletId,
      accessToken: dto.accessToken,
      refreshToken: dto.refreshToken,
      mustChangePin: dto.mustChangePin,
    );
    emit(
      state.copyWith(
        studentId: loginIdentifier ?? state.studentId,
        resolvedStudentId: dto.studentId,
        cardId: dto.cardId,
        walletId: dto.walletId,
        accessToken: dto.accessToken,
        refreshToken: dto.refreshToken,
        mustChangePin: dto.mustChangePin,
        isLoading: false,
        isAuthenticated: true,
        clearError: true,
      ),
    );
  }

  String _resolveStudentCode(String identifier) {
    final lower = identifier.trim().toLowerCase();
    if (lower.startsWith('sv') && lower.contains('@')) {
      return lower.split('@').first.toUpperCase();
    }
    return identifier.trim().toUpperCase();
  }
}
