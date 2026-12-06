import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_top_up_data.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_top_up_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpTopUp(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.walletTopUp,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.walletTopUp,
          builder: (context, state) => const WalletTopUpPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('WalletTopUpPage renders amount, presets, methods and summary', (
    tester,
  ) async {
    await pumpTopUp(tester);
    expect(find.text(WalletStrings.topUpTitle), findsOneWidget);
    expect(find.text(WalletStrings.topUpCurrentBalance), findsOneWidget);
    expect(find.text(WalletStrings.topUpAmountTitle), findsOneWidget);
    expect(find.text(WalletStrings.topUpMinAmount), findsOneWidget);
    expect(find.text(WalletStrings.topUpSourceTitle), findsOneWidget);
    expect(find.text(WalletStrings.topUpMethodVietqrTitle), findsOneWidget);
    expect(find.text(WalletStrings.topUpMethodEwalletTitle), findsOneWidget);
    expect(find.text(WalletStrings.topUpMethodCounterTitle), findsOneWidget);
    expect(find.text(WalletStrings.topUpFeeValue), findsOneWidget);
    expect(find.text(WalletStrings.topUpBalanceAfterLabel), findsOneWidget);
    expect(find.text('675.000 đ'), findsOneWidget);
    expect(find.text(WalletStrings.payCancel), findsOneWidget);
    expect(find.text(WalletStrings.topUpContinue), findsOneWidget);
    for (final preset in WalletTopUpData.presets) {
      expect(find.text(preset.label), findsOneWidget);
    }
    expect(find.byType(Radio<int>), findsNWidgets(3));
  });

  testWidgets('WalletTopUpPage preset updates amount and balance after', (
    tester,
  ) async {
    await pumpTopUp(tester);
    await tester.tap(
      find.byKey(
        const ValueKey<String>(
          '${WalletKeys.topUpPresetButton}500000',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('500k'), findsOneWidget);
    expect(find.text('975.000 đ'), findsOneWidget);
    final field = find.byKey(
      const ValueKey<String>(WalletKeys.topUpAmountInput),
    );
    expect(tester.widget<TextField>(field).controller?.text, '500.000');
    expect(tester.takeException(), isNull);
  });

  testWidgets('WalletTopUpPage validates minimum amount', (tester) async {
    await pumpTopUp(tester);
    final field = find.byKey(
      const ValueKey<String>(WalletKeys.topUpAmountInput),
    );
    await tester.enterText(field, '5000');
    await tester.pumpAndSettle();
    expect(find.text('Số tiền nạp tối thiểu 10.000 đ'), findsOneWidget);
  });
}
