import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';

class CardRemoteDataSource {
  const CardRemoteDataSource({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
  }) : _apiClient = apiClient,
       _endpoints = endpoints;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;

  Future<CardDto> readCard() async {
    final json = await _apiClient.postMap(
      _endpoints.cardRead,
      data: const <String, dynamic>{},
    );
    return CardDto.fromJson(json);
  }

  Future<Map<String, dynamic>> generatePaymentQr() {
    return _apiClient.postMap(
      _endpoints.cardPaymentQr,
      data: const <String, dynamic>{},
    );
  }

  Future<Map<String, dynamic>> verifyPin(String pin) {
    return _apiClient.postMap(
      _endpoints.cardPinVerify,
      data: <String, dynamic>{'pin': pin},
    );
  }

  Future<void> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    await _apiClient.postMap(
      _endpoints.cardPinChange,
      data: <String, dynamic>{
        'old_pin': oldPin,
        'new_pin': newPin,
      },
    );
  }

  Future<void> updateProfile({
    required String pin,
    required String email,
    required String className,
    required String major,
  }) async {
    await _apiClient.putMap(
      _endpoints.cardProfile,
      data: <String, dynamic>{
        'pin': pin,
        'profile': <String, dynamic>{
          'email': email,
          'class_name': className,
          'major': major,
        },
      },
    );
  }

  Future<int> updatePhoto({
    required String pin,
    required String photoBase64,
  }) async {
    final res = await _apiClient.putMap(
      _endpoints.cardPhoto,
      data: <String, dynamic>{
        'pin': pin,
        'photo_base64': photoBase64,
      },
    );
    return (res['photo_bytes'] as num?)?.toInt() ?? 0;
  }

  Future<void> deletePhoto({required String pin}) async {
    await _apiClient.deleteMap(
      _endpoints.cardPhoto,
      data: <String, dynamic>{'pin': pin},
    );
  }
}
