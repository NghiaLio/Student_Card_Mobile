import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';

/// Contract for authentication and session recovery operations.
abstract class AuthRepository {
  /// Authenticates a student with email/MSSV [identifier] and [password].
  Future<ApiResult<AuthLoginResponseDto>> login({
    required String identifier,
    required String password,
    bool skipDelay = false,
  });

  /// Authenticates using biometric refresh token or NFC card serial.
  Future<ApiResult<AuthLoginResponseDto>> loginWithBiometricOrNfc({
    required String fallbackIdentifier,
    String? refreshToken,
    bool skipDelay = false,
  });

  /// Requests a password reset link for [email].
  Future<ApiResult<String>> requestPasswordReset(String email);

  /// Revokes [refreshToken] on the backend when logging out.
  Future<void> logout(String? refreshToken);
}
