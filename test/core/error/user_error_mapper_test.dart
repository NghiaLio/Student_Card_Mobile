import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/error/user_error_mapper.dart';

void main() {
  group('formatUserError', () {
    test('returns friendly message from ApiException', () {
      const err = ApiException(
        code: 'INVALID_OTP',
        message: 'Mã OTP không chính xác.',
        statusCode: 401,
      );
      expect(formatUserError(err), 'Mã OTP không chính xác.');
    });

    test('maps empty ApiException message by status code', () {
      const err = ApiException(
        code: 'HTTP_401',
        message: '',
        statusCode: 401,
      );
      expect(
        formatUserError(err),
        'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.',
      );
    });

    test('maps TimeoutException to Vietnamese message', () {
      expect(
        formatUserError(TimeoutException('timed out')),
        'Kết nối quá hạn. Vui lòng kiểm tra mạng và thử lại.',
      );
    });

    test('never leaks raw ApiException(...) string', () {
      expect(
        formatUserError('ApiException(UNKNOWN, status: 400): bad'),
        'Đã xảy ra lỗi. Vui lòng thử lại.',
      );
    });

    test('returns fallback for unknown exception objects', () {
      expect(
        formatUserError(StateError('internal crash')),
        'Đã xảy ra lỗi. Vui lòng thử lại.',
      );
    });
  });
}
