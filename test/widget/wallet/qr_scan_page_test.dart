import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/qr_scan_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/qr_scan_viewfinder.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpScan(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.qrScan,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.qrScan,
          builder: (context, state) => const QrScanPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('QrScanPage renders viewfinder, controls and manual POS form', (
    tester,
  ) async {
    await pumpScan(tester);
    expect(find.text(WalletStrings.scanTitle), findsOneWidget);
    expect(find.text(WalletStrings.scanSubtitle), findsOneWidget);
    expect(find.text(WalletStrings.scanAmount), findsOneWidget);
    expect(find.byType(QrScanViewfinder), findsOneWidget);
    expect(find.text(WalletStrings.scanFrameHint), findsOneWidget);
    expect(find.text(WalletStrings.scanFlashlight), findsOneWidget);
    expect(find.text(WalletStrings.scanPickImage), findsOneWidget);
    expect(find.text(WalletStrings.scanManualTitle), findsOneWidget);
    expect(find.text(WalletStrings.scanManualSubmit), findsOneWidget);
    expect(find.text(WalletStrings.scanManualNote), findsOneWidget);
  });

  testWidgets('QrScanPage toggles flashlight control', (tester) async {
    await pumpScan(tester);
    final flashlight = find.byKey(
      const ValueKey<String>(WalletKeys.scanFlashlightButton),
    );
    expect(flashlight, findsOneWidget);
    await tester.tap(flashlight);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final pickImage = find.byKey(
      const ValueKey<String>(WalletKeys.scanPickImageButton),
    );
    await tester.tap(pickImage);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
