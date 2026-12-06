import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/logging/app_logger.dart';

void main() {
  test('AppLogger is silent in flutter test env', () {
    expect(AppLogger.level, Level.off);
    expect(AppLogger.root, isA<Logger>());
  });

  test('AppLogger.tagged does not throw when logging', () {
    final logger = AppLogger.tagged('unit-test');
    expect(
      () => logger
        ..d('debug message')
        ..i('info message')
        ..w('warning message')
        ..e('error message'),
      returnsNormally,
    );
  });
}
