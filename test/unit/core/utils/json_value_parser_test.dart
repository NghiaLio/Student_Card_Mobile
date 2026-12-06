import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/utils/json_value_parser.dart';

void main() {
  group('JsonValueParser', () {
    test('converts values to strings and applies null defaults', () {
      expect(JsonValueParser.asString(123), '123');
      expect(JsonValueParser.asString(null), '');
      expect(
        JsonValueParser.asString(null, defaultValue: 'unknown'),
        'unknown',
      );
      expect(JsonValueParser.asNullableString(null), isNull);
    });

    test('parses numeric values and numeric strings', () {
      expect(JsonValueParser.asNum(12), 12);
      expect(JsonValueParser.asNum('12.5'), 12.5);
      expect(JsonValueParser.asInt('12.5'), 12);
      expect(JsonValueParser.asDouble('12'), 12.0);
    });

    test('returns null for values that are not numeric', () {
      expect(JsonValueParser.asNum('not a number'), isNull);
      expect(JsonValueParser.asInt(true), isNull);
      expect(JsonValueParser.asDouble(null), isNull);
    });
  });
}
