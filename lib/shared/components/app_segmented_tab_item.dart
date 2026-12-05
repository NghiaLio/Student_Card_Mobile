import 'package:flutter/material.dart';

class AppSegmentedTabItem<T> {
  const AppSegmentedTabItem({required this.label, this.icon});

  final String label;
  final IconData? icon;
}
