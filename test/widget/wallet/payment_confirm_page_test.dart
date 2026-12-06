import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/card/presentation/pages/pin_verify_page.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_confirm_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpConfirm(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: AppRoutes.payConfirm,
          builder: (context, state) => const PaymentConfirmPage(),
        ),
        GoRoute(
          path: AppRoutes.pinVerify,
          builder: (context, state) => const PinVerifyPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    unawaited(router.push(AppRoutes.payConfirm));
    await tester.pumpAndSettle();
  }

  testWidgets('PaymentConfirmPage renders amount, details and safety note', (
    tester,
  ) async {
    await pumpConfirm(tester);
    expect(find.text(WalletStrings.payConfirmTitle), findsOneWidget);
    expect(find.text(WalletStrings.payAmountValue), findsOneWidget);
    expect(find.text(WalletStrings.payMerchantLine), findsOneWidget);
    expect(find.text(WalletStrings.payDetailsTitle), findsOneWidget);
    expect(find.text(WalletStrings.payOrderIdValue), findsOneWidget);
    expect(find.text(WalletStrings.payBalanceAfterValue), findsOneWidget);
    expect(find.text(WalletStrings.payTxCounterValue), findsOneWidget);
    expect(find.text(WalletStrings.paySafetyNote), findsOneWidget);
  });

  testWidgets('PaymentConfirmPage confirm navigates to PIN verify', (
    tester,
  ) async {
    await pumpConfirm(tester);
    await tester.tap(
      find.byKey(const ValueKey<String>(WalletKeys.payConfirmPinButton)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PinVerifyPage), findsOneWidget);
  });

  testWidgets('PaymentConfirmPage cancel pops back', (tester) async {
    await pumpConfirm(tester);
    await tester.tap(
      find.byKey(const ValueKey<String>(WalletKeys.payCancelButton)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
