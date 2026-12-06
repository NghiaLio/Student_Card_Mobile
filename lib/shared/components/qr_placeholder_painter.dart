import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';

class QrPlaceholderPainter extends CustomPainter {
  QrPlaceholderPainter(this.seed);

  final String seed;

  static const int _grid = 21;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / _grid;
    final foreground = Paint()..color = AppColors.onBackground;
    final background = Paint()..color = AppColors.surface;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), background);
    var state = seed.hashCode;
    for (var y = 0; y < _grid; y++) {
      for (var x = 0; x < _grid; x++) {
        if (_inFinder(x, y)) continue;
        state = (state * 1103515245 + 12345) & 0x7fffffff;
        if (state % 3 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(x * unit, y * unit, unit, unit),
            foreground,
          );
        }
      }
    }
    for (final origin in <Offset>[
      Offset.zero,
      const Offset(AppDimensions.qrFinderOffset, 0),
      const Offset(0, AppDimensions.qrFinderOffset),
    ]) {
      _paintFinder(canvas, unit, origin.dx, origin.dy, foreground, background);
    }
  }

  bool _inFinder(int x, int y) {
    return (x < 8 && y < 8) || (x > 12 && y < 8) || (x < 8 && y > 12);
  }

  void _paintFinder(
    Canvas canvas,
    double unit,
    double dx,
    double dy,
    Paint foreground,
    Paint background,
  ) {
    canvas
      ..drawRect(
        Rect.fromLTWH(dx * unit, dy * unit, unit * 7, unit * 7),
        foreground,
      )
      ..drawRect(
        Rect.fromLTWH(
          (dx + 1) * unit,
          (dy + 1) * unit,
          unit * 5,
          unit * 5,
        ),
        background,
      )
      ..drawRect(
        Rect.fromLTWH(
          (dx + 2) * unit,
          (dy + 2) * unit,
          unit * 3,
          unit * 3,
        ),
        foreground,
      );
  }

  @override
  bool shouldRepaint(QrPlaceholderPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
