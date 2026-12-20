import 'dart:async';

import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';

/// Converts arbitrary exceptions into short, user-friendly Vietnamese messages
/// without leaking raw technical strings such as `ApiException(...)`.
String formatUserError(
  Object error, {
  String fallback = 'Đã xảy ra lỗi. Vui lòng thử lại.',
}) {
  if (error is ApiException) {
    final msg = error.message.trim();
    if (msg.isNotEmpty && !msg.startsWith('ApiException(')) {
      return msg;
    }
    return switch (error.statusCode) {
      401 => 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.',
      403 => 'Bạn không có quyền thực hiện thao tác này.',
      404 => 'Không tìm thấy dữ liệu yêu cầu.',
      408 => 'Kết nối quá hạn. Vui lòng thử lại.',
      429 => 'Bạn thao tác quá nhanh. Vui lòng chờ một lát rồi thử lại.',
      final int code when code >= 500 => AppStrings.systemError,
      _ => fallback,
    };
  }

  if (error is TimeoutException) {
    return 'Kết nối quá hạn. Vui lòng kiểm tra mạng và thử lại.';
  }

  if (error is String) {
    final trimmed = error.trim();
    if (trimmed.isNotEmpty && !trimmed.startsWith('ApiException(')) {
      return trimmed;
    }
  }

  return fallback;
}
