import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';

class BarcodePlaceholderPainter extends CustomPainter {
  BarcodePlaceholderPainter(this.seed);

  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    final foreground = Paint()..color = AppColors.onBackground;
    final background = Paint()..color = AppColors.surface;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), background);
    var state = seed.hashCode;
    var x = 0.0;
    var bar = true;
    while (x < size.width) {
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      final width = 2.0 + (state % 4) * 1.5;
      if (bar) {
        canvas.drawRect(
          Rect.fromLTWH(x, 0, width, size.height),
          foreground,
        );
      }
      x += width;
      bar = !bar;
    }
  }

  @override
  bool shouldRepaint(BarcodePlaceholderPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
