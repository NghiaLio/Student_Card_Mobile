abstract final class JsonValueParser {
  static String asString(Object? value, {String defaultValue = ''}) =>
      value?.toString() ?? defaultValue;

  static String? asNullableString(Object? value) => value?.toString();

  static num? asNum(Object? value) {
    if (value is num) {
      return value;
    }
    if (value is String) {
      return num.tryParse(value.trim());
    }
    return null;
  }

  static int? asInt(Object? value) => asNum(value)?.toInt();

  static double? asDouble(Object? value) => asNum(value)?.toDouble();
}
