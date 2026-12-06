import 'package:flutter/material.dart';

class AppSegmentedTabItem<T> {
  const AppSegmentedTabItem({required this.label, this.icon, this.key});

  final String label;
  final IconData? icon;
  final Key? key;
}
