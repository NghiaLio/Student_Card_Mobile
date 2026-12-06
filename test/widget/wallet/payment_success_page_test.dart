import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_success_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  testWidgets('PaymentSuccessPage renders hero and receipt rows', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.paySuccess,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.paySuccess,
          builder: (context, state) => const PaymentSuccessPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.text(WalletStrings.paySuccessTitle), findsOneWidget);
    expect(find.text(WalletStrings.payAmountValue), findsOneWidget);
    expect(find.text(WalletStrings.payMerchantLine), findsOneWidget);
    expect(find.text(WalletStrings.payOrderIdValue), findsOneWidget);
    expect(find.text(WalletStrings.receiptSignatureValue), findsOneWidget);
    expect(find.text(WalletStrings.receiptTimeValue), findsOneWidget);
    expect(find.text(WalletStrings.payBalanceAfterValue), findsOneWidget);
    expect(find.text(WalletStrings.goHome), findsOneWidget);
  });

  testWidgets('PaymentSuccessPage go home button has analytics key', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.paySuccess,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.paySuccess,
          builder: (context, state) => const PaymentSuccessPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>(WalletKeys.goHomeButton)),
      findsOneWidget,
    );
  });
}
