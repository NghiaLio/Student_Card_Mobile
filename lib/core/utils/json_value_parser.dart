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

  /// Returns the first non-empty candidate that is not one of [forbidden]
  /// (compared case-insensitively), so id-like values never leak into names.
  static String resolveName(
    List<Object?> candidates, {
    Set<String> forbidden = const <String>{},
  }) {
    for (final candidate in candidates) {
      final value = asString(candidate).trim();
      if (value.isEmpty) continue;
      final lower = value.toLowerCase();
      final isForbidden = forbidden.any(
        (entry) =>
            entry.trim().isNotEmpty && entry.trim().toLowerCase() == lower,
      );
      if (isForbidden) continue;
      return value;
    }
    return '';
  }
}
