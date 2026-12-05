import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/routes/app_router.dart';

void main() {
  runApp(const SmartStudentCardApp());
}

class SmartStudentCardApp extends StatelessWidget {
  const SmartStudentCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Smart Student Card',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: AppRouter.create(),
    );
  }
}
