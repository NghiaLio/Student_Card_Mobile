import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_failure_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpFailure(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: AppRoutes.payFailure,
          builder: (context, state) => const PaymentFailurePage(),
        ),
        GoRoute(
          path: AppRoutes.wallet,
          builder: (context, state) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    unawaited(router.push(AppRoutes.payFailure));
    await tester.pumpAndSettle();
  }

  testWidgets('PaymentFailurePage renders hero, reason and receipt', (
    tester,
  ) async {
    await pumpFailure(tester);
    expect(find.text(WalletStrings.payFailureTitle), findsOneWidget);
    expect(find.text(WalletStrings.payAmountValue), findsOneWidget);
    expect(find.text(WalletStrings.payFailureReasonTitle), findsOneWidget);
    expect(find.text(WalletStrings.payFailureReasonBody), findsOneWidget);
    expect(find.text(WalletStrings.payFailureStatusValue), findsOneWidget);
    expect(find.text(WalletStrings.payFailureRetryNote), findsOneWidget);
    expect(find.text(WalletStrings.payFailureCheckHistory), findsOneWidget);
    expect(find.text(WalletStrings.payFailureRetry), findsOneWidget);
  });

  testWidgets('PaymentFailurePage buttons navigate', (tester) async {
    await pumpFailure(tester);
    await tester.tap(
      find.byKey(const ValueKey<String>(WalletKeys.payFailureHistoryButton)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
