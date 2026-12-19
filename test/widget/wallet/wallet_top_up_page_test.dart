import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_top_up_data.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_counter_top_up_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_top_up_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_vietqr_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpTopUp(
    WidgetTester tester, {
    TopUpOrderEntity? initialPendingOrder,
  }) async {
    final router = GoRouter(
      initialLocation: AppRoutes.walletTopUp,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.walletTopUp,
          builder: (context, state) =>
              WalletTopUpPage(initialPendingOrder: initialPendingOrder),
        ),
        GoRoute(
          path: AppRoutes.walletVietQr,
          builder: (context, state) => WalletVietQrPage(
            order: state.extra is TopUpOrderEntity
                ? state.extra! as TopUpOrderEntity
                : null,
          ),
        ),
        GoRoute(
          path: AppRoutes.walletCounterTopUp,
          builder: (context, state) => WalletCounterTopUpPage(
            order: state.extra is TopUpOrderEntity
                ? state.extra! as TopUpOrderEntity
                : null,
          ),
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
    expect(find.text(WalletStrings.topUpMethodCounterTitle), findsOneWidget);
    expect(find.text(WalletStrings.topUpFeeValue), findsOneWidget);
    expect(find.text(WalletStrings.topUpBalanceAfterLabel), findsOneWidget);
    expect(find.text('675.000 đ'), findsOneWidget);
    expect(find.text(WalletStrings.payCancel), findsOneWidget);
    expect(find.text(WalletStrings.topUpContinue), findsOneWidget);
    for (final preset in WalletTopUpData.presets) {
      expect(find.text(preset.label), findsOneWidget);
    }
    expect(find.byType(Radio<int>), findsNWidgets(2));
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

  testWidgets(
    'WalletTopUpPage shows active pending banner and resumes VietQR',
    (tester) async {
      const pending = TopUpOrderEntity(
        txCode: 'TOPUP-261216-RESUME',
        amount: 200000,
        status: 'PENDING',
        expiresInSeconds: 600,
        qrPayload: 'VIETQR|970422|0999888777|200000|NAPVI SV01|V1',
        bankName: 'MBBank',
        bankBin: '970422',
        accountNumber: '0999888777',
        accountHolder: 'TRUONG DAI HOC',
        transferContent: 'NAPVI SV01',
      );
      await pumpTopUp(tester, initialPendingOrder: pending);

      expect(
        find.byKey(const ValueKey<String>(WalletKeys.topUpActiveBanner)),
        findsOneWidget,
      );
      expect(find.text(WalletStrings.topUpActivePendingTitle), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>(WalletKeys.topUpResumeButton)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(const ValueKey<String>(WalletKeys.vietqrScreen)),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'WalletTopUpPage counter method navigates to WalletCounterTopUpPage',
    (tester) async {
      await pumpTopUp(tester);
      await tester.tap(
        find.byKey(const ValueKey<String>('${WalletKeys.topUpMethodRadio}1')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>(WalletKeys.topUpContinueButton)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(const ValueKey<String>(WalletKeys.counterTopUpScreen)),
        findsOneWidget,
      );
      expect(find.text(WalletStrings.counterTopUpTitle), findsOneWidget);
    },
  );

  testWidgets(
    'Completing VietQR pops straight back to WalletPage with success toast',
    (tester) async {
      final router = GoRouter(
        initialLocation: AppRoutes.wallet,
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.wallet,
            builder: (context, state) => const WalletPage(),
          ),
          GoRoute(
            path: AppRoutes.walletTopUp,
            builder: (context, state) => const WalletTopUpPage(),
          ),
          GoRoute(
            path: AppRoutes.walletVietQr,
            builder: (context, state) => WalletVietQrPage(
              amount: state.extra is int ? state.extra! as int : null,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>(WalletKeys.topUpButton)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>(WalletKeys.topUpScreen)),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>(WalletKeys.topUpContinueButton)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(const ValueKey<String>(WalletKeys.vietqrScreen)),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>(WalletKeys.vietqrDoneButton)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>(WalletKeys.topUpScreen)),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>(WalletKeys.vietqrScreen)),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>(WalletKeys.topUpButton)),
        findsOneWidget,
      );
      expect(
        find.text('Đã ghi nhận nạp 200.000 đ vào ví'),
        findsOneWidget,
      );
    },
  );
}
