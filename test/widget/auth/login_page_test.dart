import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';

void main() {
  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const LoginPage()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('LoginPage renders header, form and footer', (tester) async {
    await pumpLogin(tester);
    expect(find.text(AppStrings.loginBrandBadge), findsOneWidget);
    expect(find.text(AppStrings.loginTitle), findsOneWidget);
    expect(find.text(AppStrings.loginEmailLabel), findsOneWidget);
    expect(find.text(AppStrings.loginPasswordLabel), findsOneWidget);
    expect(find.text(AppStrings.loginRememberDevice), findsOneWidget);
    expect(find.text(AppStrings.loginSubmit), findsOneWidget);
    expect(find.text(AppStrings.loginNfcBiometric), findsOneWidget);
    expect(find.text(AppStrings.loginSecurityNote), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('LoginPage submit shows placeholder snackbar', (tester) async {
    await pumpLogin(tester);
    await tester.tap(find.text(AppStrings.loginSubmit));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.loginComingSoon), findsOneWidget);
  });

  testWidgets('LoginPage toggles password visibility', (tester) async {
    await pumpLogin(tester);
    int obscuredCount() => tester
        .widgetList<TextField>(find.byType(TextField))
        .where((field) => field.obscureText)
        .length;
    expect(obscuredCount(), 1);
    await tester.tap(
      find.byKey(const ValueKey<String>('au.button.toggle_password')),
    );
    await tester.pump();
    expect(obscuredCount(), 0);
  });
}
