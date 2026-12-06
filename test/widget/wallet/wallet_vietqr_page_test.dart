import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_vietqr_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpVietQr(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.walletVietQr,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.walletVietQr,
          builder: (context, state) => const WalletVietQrPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('WalletVietQrPage renders QR card, bank info and footer', (
    tester,
  ) async {
    await pumpVietQr(tester);
    expect(find.text(WalletStrings.vietqrTitle), findsOneWidget);
    expect(find.text(WalletStrings.vietqrTxCode), findsOneWidget);
    expect(find.text(WalletStrings.vietqrAmountLabel), findsOneWidget);
    expect(find.text(WalletStrings.vietqrAmountValue), findsOneWidget);
    expect(find.text(WalletStrings.vietqrExpiry), findsOneWidget);
    expect(find.text(WalletStrings.vietqrScanNote), findsOneWidget);
    expect(find.text(WalletStrings.vietqrManualTitle), findsOneWidget);
    expect(find.text(WalletStrings.vietqrBankValue), findsOneWidget);
    expect(find.text(WalletStrings.vietqrAccountValue), findsOneWidget);
    expect(find.text(WalletStrings.vietqrHolderValue), findsOneWidget);
    expect(find.text(WalletStrings.vietqrContentValue), findsOneWidget);
    expect(find.text(WalletStrings.vietqrCopy), findsNWidgets(2));
    expect(find.text(WalletStrings.vietqrDone), findsOneWidget);
  });

  testWidgets('WalletVietQrPage copy buttons flip to copied state', (
    tester,
  ) async {
    await pumpVietQr(tester);
    final copyButton = find.byKey(
      const ValueKey<String>(WalletKeys.vietqrCopyAccountButton),
    );
    await tester.ensureVisible(copyButton);
    await tester.pumpAndSettle();
    await tester.tap(copyButton);
    await tester.pump();
    expect(find.text(WalletStrings.vietqrCopied), findsOneWidget);
    expect(find.text(WalletStrings.vietqrCopy), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text(WalletStrings.vietqrCopy), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
