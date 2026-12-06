import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Shared Vietnamese formatting & parsing helpers backed by `intl`.
abstract final class AppFormatters {
  static final NumberFormat _vndGrouping = NumberFormat.decimalPattern('vi_VN');

  /// Formats an integer amount in VND with a trailing ` đ`, e.g. `475.000 đ`.
  static String formatVnd(int amount) {
    final absFormatted = _vndGrouping.format(amount.abs());
    return amount < 0 ? '-$absFormatted đ' : '$absFormatted đ';
  }

  /// Formats an integer amount with dot grouping only, e.g. `475.000`.
  static String formatVndPlain(int amount) {
    final absFormatted = _vndGrouping.format(amount.abs());
    return amount < 0 ? '-$absFormatted' : absFormatted;
  }

  /// Parses a grouped VND string (like `200.000` or `200.000 đ`) to an int.
  static int parseVnd(String raw) {
    final digits = raw.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  /// Formats a [DateTime] as `dd/MM/yyyy`.
  static String formatDateVi(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  /// Formats a [DateTime] with weekday prefix, e.g. `Thứ 7 · 05/12/2026`.
  static String formatWeekdayDateVi(DateTime date) {
    final weekday = switch (date.weekday) {
      DateTime.monday => 'Thứ 2',
      DateTime.tuesday => 'Thứ 3',
      DateTime.wednesday => 'Thứ 4',
      DateTime.thursday => 'Thứ 5',
      DateTime.friday => 'Thứ 6',
      DateTime.saturday => 'Thứ 7',
      DateTime.sunday => 'Chủ nhật',
      _ => '',
    };
    return '$weekday · ${formatDateVi(date)}';
  }

  /// Formats a [TimeOfDay] as `HH:mm`.
  static String formatTimeVi(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
