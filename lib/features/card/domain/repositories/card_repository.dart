import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/domain/entities/pin_verify_outcome.dart';

/// Contract for smart card chip operations, PIN management, and card profile/photo.
abstract class CardRepository {
  /// Reads card profile, photo_base64, PIN tries, and transaction counter.
  Future<ApiResult<CardDto>> readCard();

  /// Generates a dynamic 60-second payment QR payload and barcode payload.
  Future<ApiResult<Map<String, dynamic>>> generatePaymentQr();

  /// Verifies the 6-digit [pin] against the card/backend.
  Future<PinVerifyOutcome> verifyPin(String pin);

  /// Changes card PIN from [oldPin] to [newPin].
  Future<ApiResult<void>> changePin({
    required String oldPin,
    required String newPin,
  });

  /// Updates mutable card profile fields authorized by [pin].
  Future<ApiResult<void>> updateProfile({
    required String pin,
    required String email,
    required String className,
    required String major,
  });

  /// Uploads a Base64-encoded card photo authorized by [pin].
  Future<ApiResult<int>> updatePhoto({
    required String pin,
    required String photoBase64,
  });

  /// Deletes the card photo authorized by [pin].
  Future<ApiResult<void>> deletePhoto({required String pin});
}
