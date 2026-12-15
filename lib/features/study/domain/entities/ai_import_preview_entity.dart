import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';

class AiImportPreviewEntity {
  const AiImportPreviewEntity({
    required this.parserUsed,
    required this.rawRows,
    required this.displayRows,
    required this.warnings,
    required this.errors,
  });

  factory AiImportPreviewEntity.fromSchedulePreviewJson(
    Map<String, dynamic> json,
  ) {
    final rawList = json['rows'];
    final rows = <Map<String, dynamic>>[];
    final display = <AiImportPreviewRecord>[];

    if (rawList is List) {
      for (final item in rawList.whereType<Map<dynamic, dynamic>>()) {
        final map = Map<String, dynamic>.from(item);
        rows.add(map);
        final code = JsonValueParser.asString(map['course_code']);
        final name = JsonValueParser.asString(map['course_name']);
        final day = JsonValueParser.asInt(map['day_of_week']);
        final start = JsonValueParser.asString(map['start_time']);
        final end = JsonValueParser.asString(map['end_time']);
        final room = JsonValueParser.asString(map['room']);
        final dayLabel = day != null && day >= 2 && day <= 7
            ? 'Thứ $day'
            : (day == 8 || day == 1 ? 'CN' : '');
        final timeLabel = (start.isNotEmpty && end.isNotEmpty)
            ? '$start – $end'
            : start;
        final metaParts = <String>[
          if (dayLabel.isNotEmpty) dayLabel,
          if (timeLabel.isNotEmpty) timeLabel,
          if (room.isNotEmpty) room,
        ];
        final title = code.isNotEmpty && name.isNotEmpty
            ? '$code · $name'
            : (name.isNotEmpty ? name : code);
        display.add((name: title, meta: metaParts.join(' · ')));
      }
    }

    return AiImportPreviewEntity(
      parserUsed: JsonValueParser.asString(
        json['parser_used'],
        defaultValue: 'STANDARD',
      ),
      rawRows: rows,
      displayRows: display,
      warnings: _toStringList(json['warnings']),
      errors: _toStringList(json['errors']),
    );
  }

  final String parserUsed;
  final List<Map<String, dynamic>> rawRows;
  final List<AiImportPreviewRecord> displayRows;
  final List<String> warnings;
  final List<String> errors;

  static List<String> _toStringList(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
  }
}
