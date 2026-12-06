import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_page.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_code_dialog.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CardPage()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('CardPage renders physical card and status sections', (
    tester,
  ) async {
    await pumpCard(tester);
    expect(find.text(CardStrings.headerTitle), findsOneWidget);
    expect(find.text(CardStrings.activeBadge), findsOneWidget);
    expect(find.text(CardStrings.cardBrandLabel), findsOneWidget);
    expect(find.text(CardStrings.cardStudentId), findsWidgets);
    expect(find.text(CardStrings.tapQrNfc), findsOneWidget);
    expect(find.text(CardStrings.showCode), findsOneWidget);
    expect(find.text(CardStrings.pinAttemptsLabel), findsOneWidget);
    expect(find.text(CardStrings.ecdsaKeyLabel), findsOneWidget);
    expect(find.text(CardStrings.changePinTitle), findsOneWidget);
    expect(find.text(CardStrings.editPhotoTitle), findsOneWidget);
  });

  testWidgets('CardPage opens code dialog with real QR, Barcode and timer', (
    tester,
  ) async {
    await pumpCard(tester);
    await tester.tap(find.text(CardStrings.showCode));
    await tester.pumpAndSettle();
    expect(find.byType(CardCodeDialog), findsOneWidget);
    expect(find.text(CardStrings.dialogTitle), findsOneWidget);
    expect(find.text(CardStrings.qrPayload), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('Tự làm mới 58s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Tự làm mới 56s'), findsOneWidget);

    await tester.tap(find.text(CardStrings.tabBarcode));
    await tester.pumpAndSettle();
    expect(find.byType(BarcodeWidget), findsOneWidget);
    expect(find.text(CardStrings.barcodeOwner), findsOneWidget);
    expect(find.text(CardStrings.qrPayload), findsNothing);

    await tester.tap(find.text(CardStrings.close));
    await tester.pumpAndSettle();
    expect(find.byType(CardCodeDialog), findsNothing);
  });

  testWidgets('CardPage shows bottom navigation with card active', (
    tester,
  ) async {
    await pumpCard(tester);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });
}
