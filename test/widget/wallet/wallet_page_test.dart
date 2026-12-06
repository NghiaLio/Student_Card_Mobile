import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpWallet(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const WalletPage()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('WalletPage renders balance card and wallet transactions', (
    tester,
  ) async {
    await pumpWallet(tester);
    expect(find.text(WalletStrings.headerTitle), findsOneWidget);
    expect(find.text(WalletStrings.activeBadge), findsOneWidget);
    expect(find.text(WalletStrings.balanceValue), findsOneWidget);
    expect(find.text(WalletStrings.payAction), findsOneWidget);
    expect(find.text(WalletStrings.topUpAction), findsOneWidget);
    expect(find.text(WalletStrings.tx1Title), findsOneWidget);
    expect(find.text(WalletStrings.tx1Amount), findsOneWidget);
    expect(find.text(WalletStrings.tx2Amount), findsOneWidget);
    expect(find.text(WalletStrings.pay1Title), findsNothing);
  });

  testWidgets('WalletPage switches to card payments tab', (tester) async {
    await pumpWallet(tester);
    await tester.tap(find.text(WalletStrings.tabCardPayments));
    await tester.pumpAndSettle();
    expect(find.text(WalletStrings.pay1Title), findsOneWidget);
    expect(find.text(WalletStrings.pay1Amount), findsOneWidget);
    expect(find.text(WalletStrings.tx1Title), findsNothing);
  });

  testWidgets('WalletPage shows bottom navigation with wallet active', (
    tester,
  ) async {
    await pumpWallet(tester);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });
}
