import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/utils/runtime_env.dart';

abstract final class AppLogger {
  static const String rootTag = 'APP';

  static Level get level {
    if (isFlutterTestEnv) return Level.off;
    if (kReleaseMode) return Level.warning;
    return Level.debug;
  }

  static Logger get root => tagged(rootTag);

  static Logger tagged(String tag) {
    return Logger(
      printer: _CompactTagPrinter(tag),
      level: level,
      filter: ProductionFilter(),
    );
  }
}

class _CompactTagPrinter extends LogPrinter {
  _CompactTagPrinter(this.tag);

  final String tag;

  static const String _reset = '\x1B[0m';
  static const String _gray = '\x1B[90m';
  static const String _cyan = '\x1B[36m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _red = '\x1B[31m';

  @override
  List<String> log(LogEvent event) {
    final badge = switch (event.level) {
      Level.trace || Level.debug => '•',
      Level.info => 'ℹ',
      Level.warning => '▲',
      Level.error || Level.fatal => '✖',
      _ => '•',
    };
    final color = switch (event.level) {
      Level.trace || Level.debug => _cyan,
      Level.info => _green,
      Level.warning => _yellow,
      Level.error || Level.fatal => _red,
      _ => _gray,
    };

    final time = _formatTime(event.time);
    final upperTag = tag.toUpperCase();
    final msg = event.message;

    final lines = <String>[
      if (kReleaseMode)
        '[$upperTag] $badge $msg'
      else
        '$_gray$time$_reset $color[$upperTag] $badge$_reset $msg',
    ];

    if (event.error != null) {
      lines.add(
        kReleaseMode
            ? '  error: ${event.error}'
            : '$color  └─ error: ${event.error}$_reset',
      );
    }
    if (event.stackTrace != null && event.level.index >= Level.error.index) {
      lines.add(
        kReleaseMode
            ? '${event.stackTrace}'
            : '$_gray${event.stackTrace}$_reset',
      );
    }
    return lines;
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    final s = t.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
