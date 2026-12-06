import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
    required SessionStore sessionStore,
  }) : _apiClient = apiClient,
       _endpoints = endpoints,
       _sessionStore = sessionStore;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;
  final SessionStore _sessionStore;

  Future<AuthLoginResponseDto> login({
    required String identifier,
    required String password,
  }) async {
    final raw = await _apiClient.postMap(
      _endpoints.login,
      data: <String, dynamic>{
        'identifier': identifier,
        'password': password,
      },
    );
    final dto = AuthLoginResponseDto.fromJson(raw);
    return _withResolvedWalletId(dto);
  }

  Future<AuthLoginResponseDto> loginWithBiometricOrNfc({
    required String refreshToken,
  }) async {
    final raw = await _apiClient.postMap(
      _endpoints.nfcBiometric,
      data: <String, dynamic>{
        'mode': 'BIOMETRIC',
        'refresh_token': refreshToken,
      },
    );
    final dto = AuthLoginResponseDto.fromJson(raw);
    return _withResolvedWalletId(dto);
  }

  Future<String> requestPasswordReset(String email) async {
    final res = await _apiClient.postMap(
      _endpoints.forgotPassword,
      data: <String, dynamic>{'email': email},
    );
    return (res['message'] ?? 'Đã gửi hướng dẫn khôi phục tới $email')
        .toString();
  }

  Future<void> logout(String refreshToken) async {
    await _apiClient.postMap(
      _endpoints.logout,
      data: <String, dynamic>{'refresh_token': refreshToken},
    );
  }

  Future<AuthLoginResponseDto> _withResolvedWalletId(
    AuthLoginResponseDto dto,
  ) async {
    if (dto.walletId.isNotEmpty || dto.studentId.isEmpty) {
      return dto;
    }
    _sessionStore.accessToken = dto.accessToken;
    try {
      final wallet = await _apiClient.getMap(
        _endpoints.walletByStudent,
        queryParameters: <String, dynamic>{'student_id': dto.studentId},
      );
      final walletId = (wallet['id'] ?? wallet['wallet_id'] ?? '').toString();
      if (walletId.isEmpty) return dto;
      return AuthLoginResponseDto(
        accessToken: dto.accessToken,
        refreshToken: dto.refreshToken,
        studentId: dto.studentId,
        cardId: dto.cardId,
        walletId: walletId,
        mustChangePin: dto.mustChangePin,
        studentCode: dto.studentCode,
        studentName: dto.studentName,
        email: dto.email,
        className: dto.className,
        major: dto.major,
        faculty: dto.faculty,
        academicYear: dto.academicYear,
      );
    } on Object {
      return dto;
    }
  }
}
