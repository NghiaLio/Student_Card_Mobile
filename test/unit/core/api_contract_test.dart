import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_secure_session_storage.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';
import 'package:student_card_mobile/features/auth/data/datasources/local/auth_local_datasource.dart';
import 'package:student_card_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/data/datasources/local/card_local_datasource.dart';
import 'package:student_card_mobile/features/card/data/repositories/card_repository_impl.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/study/data/study_gpa_trend_dto.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_tx_dto.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';

void main() {
  test('ApiConfig base URL has no /api/v1 suffix', () {
    expect(ApiConfig.baseUrl, matches(RegExp('^https?://')));
    expect(ApiConfig.baseUrl, isNot(contains('/api/v1')));
  });

  test('ApiEndpoints builds URLs from SessionStore IDs instead of /me', () {
    final session = SessionStore()
      ..saveFromLogin(
        studentId: 'st-123',
        cardId: 'card-456',
        walletId: 'wallet-789',
        accessToken: 'tok',
      );
    final endpoints = ApiEndpoints(session);

    expect(endpoints.dashboardSummary, '/api/students/st-123/dashboard');
    expect(endpoints.cardRead, '/api/cards/card-456/read');
    expect(endpoints.cardPinVerify, '/api/cards/card-456/verify-pin');
    expect(endpoints.cardPinChange, '/api/cards/card-456/change-pin');
    expect(endpoints.cardPhoto, '/api/cards/card-456/photo');
    expect(endpoints.walletTransactions, '/api/wallets/wallet-789/transactions');
    expect(endpoints.walletTopUps, '/api/wallets/wallet-789/top-ups');
    expect(
      endpoints.walletTopUpStatus('TOPUP-1'),
      '/api/wallets/top-ups/TOPUP-1/status',
    );
  });

  test('AuthLoginResponseDto parses snake_case without {success, data} wrapper', () {
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'user': <String, dynamic>{
        'id': 'u-uuid',
        'email': 'sv01@school.edu.vn',
        'full_name': 'Nguyễn Văn A',
      },
      'student': <String, dynamic>{
        'id': 'st-uuid',
        'student_code': 'SV20260001',
        'faculty': 'CNTT',
        'major': 'Kỹ thuật phần mềm',
        'class_name': 'KTPM2026',
        'academic_year': '2026-2030',
        'primary_card_id': 'card-uuid',
      },
      'access_token': 'jwt_access',
      'refresh_token': 'rt_uuid',
      'must_change_pin': true,
    });

    expect(dto.studentId, 'st-uuid');
    expect(dto.cardId, 'card-uuid');
    expect(dto.studentCode, 'SV20260001');
    expect(dto.studentName, 'Nguyễn Văn A');
    expect(dto.mustChangePin, isTrue);

    final nestedStudentName = AuthLoginResponseDto.fromJson(
      <String, dynamic>{
        'student': <String, dynamic>{'full_name': 'Trần Thị B'},
      },
    );
    expect(nestedStudentName.studentName, 'Trần Thị B');
  });

  test('AuthCubit persists session IDs into SessionStore and clears on logout', () async {
    final session = SessionStore();
    final auth = AuthCubit(
      repository: AuthRepositoryImpl(
        localDataSource: AuthLocalDataSource(
          secureStorage: InMemorySecureSessionStorage(),
          cacheStorage: InMemoryAppCacheStorage(),
        ),
      ),
      sessionStore: session,
    );
    addTearDown(auth.close);

    final ok = await auth.login(
      studentId: 'sv20260001@school.edu.vn',
      password: 'password123',
      skipDelay: true,
    );

    expect(ok, isTrue);
    expect(session.studentId, 'SV20260001');
    expect(session.cardId, isNotEmpty);
    expect(session.walletId, isNotEmpty);

    auth.logout();
    expect(session.studentId, isNull);
    expect(session.cardId, isNull);
    expect(session.walletId, isNull);
  });

  test('ApiException parses {error} and verify-pin 401 9A0D / lock payload', () {
    final err = ApiException.fromJson(
      <String, dynamic>{'error': 'Không tìm thấy ví'},
      statusCode: 404,
    );
    expect(err.message, 'Không tìm thấy ví');

    final pinErr = ApiException.fromJson(
      <String, dynamic>{
        'attempts_left': 3,
        'temp_locked': true,
        'retry_after_sec': 900,
        'status_word': '9A0D',
        'message': 'Bắt buộc đổi PIN lần đầu',
      },
      statusCode: 401,
    );
    expect(pinErr.attemptsLeft, 3);
    expect(pinErr.lockMinutes, 15);
    expect(pinErr.isMustChangePin, isTrue);
  });

  test('CardDto & CardCubit handle photo_base64, 9A0D, and 15-min lock at batch 2', () async {
    final dto = CardDto.fromJson(<String, dynamic>{
      'card_id': 'card-uuid',
      'photo_base64': 'AAAA',
      'pin_tries_remaining': 6,
      'transaction_counter': 12,
      'must_change_pin': true,
    });
    expect(dto.photoBase64, 'AAAA');
    expect(dto.hasPhoto, isTrue);
    expect(dto.mustChangePin, isTrue);

    final cardCubit = CardCubit(
      repository: CardRepositoryImpl(
        localDataSource: CardLocalDataSource(
          cacheStorage: InMemoryAppCacheStorage(),
        ),
      ),
      sessionStore: SessionStore(),
    );
    addTearDown(cardCubit.close);

    // 3 wrong attempts -> batch 1 lock (5 min, 6 left)
    for (var i = 0; i < 3; i++) {
      expect(await cardCubit.verifyPin('000000'), isFalse);
    }
    expect(cardCubit.state.remainingPinAttempts, 6);
    expect(cardCubit.state.pinLockMinutes, 5);

    // Next 3 wrong attempts -> batch 2 lock (15 min, 3 left)
    for (var i = 0; i < 3; i++) {
      expect(await cardCubit.verifyPin('000000'), isFalse);
    }
    expect(cardCubit.state.remainingPinAttempts, 3);
    expect(cardCubit.state.pinLockMinutes, 15);

    // 9A0D forces mustChangePin, cleared after changePin
    cardCubit.handlePinErrorCode('9A0D');
    expect(cardCubit.state.mustChangePin, isTrue);
    expect(await cardCubit.verifyPin('246810'), isFalse);

    final err = await cardCubit.changePin(
      currentPin: '246810',
      newPin: '357913',
      confirmPin: '357913',
    );
    expect(err, isNull);
    expect(cardCubit.state.mustChangePin, isFalse);
    expect(cardCubit.state.remainingPinAttempts, 9);
  });

  test('GradeCourseItem.fromJson parses backend snake_case fields', () {
    final item = GradeCourseItem.fromJson(const <String, dynamic>{
      'id': '758c4c64-5b92-427b-a751-727c51be21fb',
      'course_code': 'ENG101',
      'course_name': 'Tiếng Anh chuyên ngành',
      'credits': 2,
      'score': 8.5,
      'gpa': 3.7,
      'letter_grade': 'A',
      'exclude_from_gpa': false,
      'source': 'MANUAL',
    });
    expect(item.code, 'ENG101');
    expect(item.name, 'Tiếng Anh chuyên ngành');
    expect(item.credits, 2);
    expect(item.score10, 8.5);
    expect(item.score4, 3.7);
    expect(item.letter, 'A');
    expect(item.includeInGpa, isTrue);
    expect(item.source, 'MANUAL');
  });

  test('PaymentReceipt, WalletTxDto, ScheduleItem, GpaRuleItem, SemesterGpaPoint parse backend JSON', () {
    final receipt = PaymentReceipt.fromJson(const <String, dynamic>{
      'payment': <String, dynamic>{
        'id': 'pay-1',
        'amount': 25000,
        'merchant_code': 'CANTEEN-01',
        'completed_at': '2026-12-06T14:20:00Z',
      },
      'counter': 6,
      'wallet_balance': 450000,
    });
    expect(receipt.orderId, 'pay-1');
    expect(receipt.merchantLine, 'CANTEEN-01');
    expect(receipt.amount, 25000);
    expect(receipt.balanceAfter, 450000);
    expect(receipt.txCounter, 6);

    final tx = WalletTxDto.fromJson(const <String, dynamic>{
      'id': 'tx-1',
      'description': 'Nạp tiền VietQR',
      'amount': 200000,
      'type': 'TOP_UP',
      'created_at': '2026-12-06T14:00:00Z',
    });
    expect(tx.isCredit, isTrue);
    expect(tx.title, 'Nạp tiền VietQR');
    expect(tx.amount, 200000);

    final exam = ScheduleItem.fromJson(const <String, dynamic>{
      'id': 'ex-1',
      'course_code': 'IT4120',
      'course_name': 'Cơ sở dữ liệu phân tán',
      'exam_type': 'FINAL',
      'exam_date': '2026-12-12',
      'start_time': '07:30',
      'duration_min': 90,
      'room': 'Phòng A201',
      'seat_number': '18',
    });
    expect(exam.isExam, isTrue);
    expect(exam.subjectName, 'Cơ sở dữ liệu phân tán');
    expect(exam.endTime, '09:00');
    expect(exam.extraInfo, 'SBD 18 · FINAL');

    final rule = GpaRuleItem.fromJson(const <String, dynamic>{
      'min_score': 9.0,
      'letter': 'A+',
      'gpa_point': 4.0,
      'is_passing': true,
    });
    expect(rule.scale4, 4.0);
    expect(rule.pass, isTrue);

    final point = SemesterGpaPointDto.fromJson(const <String, dynamic>{
      'label': 'HK1-25',
      'gpa4': 3.61,
    });
    expect(point.label, 'HK1-25');
    expect(point.gpa, 3.61);
  });

  test('CardDto rejects id-like values in student name fields', () {
    final leaked = CardDto.fromJson(<String, dynamic>{
      'card_id': 'card-1',
      'student_id': 'st-uuid',
      'profile': <String, dynamic>{
        'student_code': 'SV20260001',
        'student_name': 'SV20260001',
      },
    });
    expect(leaked.studentName, isEmpty);
    expect(leaked.studentId, 'SV20260001');

    final good = CardDto.fromJson(<String, dynamic>{
      'card_id': 'card-1',
      'profile': <String, dynamic>{
        'student_code': 'SV20260001',
        'student_name': 'SV20260001',
        'full_name': 'Nguyễn Văn A',
      },
    });
    expect(good.studentName, 'Nguyễn Văn A');
  });

  test('AuthLoginResponseDto rejects id-like student name', () {
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'access_token': 'a',
      'refresh_token': 'r',
      'student': <String, dynamic>{
        'id': 'st-uuid',
        'student_code': 'SV20260001',
        'student_name': 'st-uuid',
      },
    });
    expect(dto.studentName, isNull);
    expect(dto.studentCode, 'SV20260001');
  });

  test('ApiClient maps 500 responses to system error message', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = _ServerErrorAdapter();
    final client = ApiClient(sessionStore: SessionStore(), dio: dio);
    await expectLater(
      client.getMap('/boom'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          AppStrings.systemError,
        ),
      ),
    );
  });
}

class _ServerErrorAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{'error': 'Internal Server Error'}),
      500,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
