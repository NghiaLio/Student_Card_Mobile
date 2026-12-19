import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_counter_top_up_page.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

void main() {
  testWidgets('WalletCounterTopUpPage renders receipt QR and info', (
    tester,
  ) async {
    const order = TopUpOrderEntity(
      txCode: 'TOPUP-261216-CNT01',
      amount: 150000,
      status: 'PENDING',
      expiresInSeconds: 900,
      qrPayload: 'SC_TOPUP|v1|TOPUP-261216-CNT01|w1|SC-2026-0001|150000',
      bankName: '',
      bankBin: '',
      accountNumber: '',
      accountHolder: '',
      transferContent: '',
      method: 'counter',
      cardSerial: 'SC-2026-0001',
      studentCode: '20210001',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const WalletCounterTopUpPage(order: order),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(WalletStrings.counterTopUpTitle), findsOneWidget);
    expect(find.text('150.000 đ'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('TOPUP-261216-CNT01'), findsOneWidget);
    expect(find.text('SC-2026-0001'), findsOneWidget);
    expect(find.text('20210001'), findsOneWidget);
    expect(find.text(WalletStrings.counterTopUpNotice), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>(WalletKeys.counterTopUpCheckButton)),
      findsOneWidget,
    );
  });
}
