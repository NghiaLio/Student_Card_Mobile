import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';
import 'package:student_card_mobile/features/auth/data/datasources/remote/auth_remote_datasource.dart';
import 'package:student_card_mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({AuthRemoteDataSource? remoteDataSource})
    : _remote = remoteDataSource;

  final AuthRemoteDataSource? _remote;

  @override
  Future<ApiResult<AuthLoginResponseDto>> login({
    required String identifier,
    required String password,
    bool skipDelay = false,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final dto = await _remote.login(
          identifier: identifier,
          password: password,
        );
        return ApiResult<AuthLoginResponseDto>.success(dto);
      } on ApiException catch (e) {
        return ApiResult<AuthLoginResponseDto>.failure(e.message, code: e.code);
      }
    }

    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    return ApiResult<AuthLoginResponseDto>.success(
      AuthLoginResponseDto.fromJson(<String, dynamic>{
        'access_token': 'demo_access_token',
        'refresh_token': 'demo_refresh_token',
        'student_id': _resolveStudentCode(identifier),
        'card_id': 'card-sv20260001',
        'wallet_id': 'wallet-sv20260001',
        'must_change_pin': false,
      }),
    );
  }

  @override
  Future<ApiResult<AuthLoginResponseDto>> loginWithBiometricOrNfc({
    required String fallbackIdentifier,
    String? refreshToken,
    bool skipDelay = false,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final dto = await _remote.loginWithBiometricOrNfc(
          refreshToken: refreshToken ?? '',
        );
        return ApiResult<AuthLoginResponseDto>.success(dto);
      } on ApiException catch (e) {
        return ApiResult<AuthLoginResponseDto>.failure(e.message, code: e.code);
      }
    }

    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    return ApiResult<AuthLoginResponseDto>.success(
      AuthLoginResponseDto.fromJson(<String, dynamic>{
        'access_token': 'demo_access_token',
        'refresh_token': 'demo_refresh_token',
        'student_id': _resolveStudentCode(fallbackIdentifier),
        'card_id': 'card-sv20260001',
        'wallet_id': 'wallet-sv20260001',
        'must_change_pin': false,
      }),
    );
  }

  @override
  Future<ApiResult<String>> requestPasswordReset(String email) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final msg = await _remote.requestPasswordReset(email);
        return ApiResult<String>.success(msg);
      } on ApiException catch (e) {
        return ApiResult<String>.failure(e.message, code: e.code);
      }
    }
    return ApiResult<String>.success(
      'Đã gửi hướng dẫn khôi phục tới $email',
    );
  }

  @override
  Future<void> logout(String? refreshToken) async {
    if (!ApiConfig.useMockApi &&
        _remote != null &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      try {
        await _remote.logout(refreshToken);
      } on Object {
        // Best-effort token revocation on logout.
      }
    }
  }

  String _resolveStudentCode(String identifier) {
    final lower = identifier.trim().toLowerCase();
    if (lower.startsWith('sv') && lower.contains('@')) {
      return lower.split('@').first.toUpperCase();
    }
    return identifier.trim().toUpperCase();
  }
}
