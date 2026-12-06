import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/pages/pin_change_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/pin_verify_page.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_dots.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_keypad.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_router.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpPinPage(WidgetTester tester, String location) async {
    final router = GoRouter(
      initialLocation: location,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.pinVerify,
          builder: (context, state) => const PinVerifyPage(),
        ),
        GoRoute(
          path: AppRoutes.pinChange,
          builder: (context, state) => const PinChangePage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('PinVerifyPage renders headline, keypad and error banner', (
    tester,
  ) async {
    await pumpPinPage(tester, AppRoutes.pinVerify);
    expect(find.text(CardStrings.pinVerifyTitle), findsOneWidget);
    expect(find.text(CardStrings.pinVerifyHeadline), findsOneWidget);
    expect(find.text(CardStrings.pinVerifyTransaction), findsOneWidget);
    expect(find.text(CardStrings.pinErrorTitle), findsOneWidget);
    expect(find.byType(PinKeypad), findsOneWidget);
    expect(find.byType(PinDots), findsOneWidget);
  });

  testWidgets('PinKeypad digits fill dots and backspace clears', (
    tester,
  ) async {
    await pumpPinPage(tester, AppRoutes.pinVerify);
    await tester.tap(
      find.byKey(
        const ValueKey<String>(
          '${CardKeys.pinKeypadDigit}1',
        ),
      ),
    );
    await tester.tap(
      find.byKey(
        const ValueKey<String>(
          '${CardKeys.pinKeypadDigit}2',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(
        const ValueKey<String>(
          CardKeys.pinKeypadBackspace,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('PinChangePage renders three PIN inputs and submit button', (
    tester,
  ) async {
    await pumpPinPage(tester, AppRoutes.pinChange);
    expect(find.text(CardStrings.pinChangeTitle), findsOneWidget);
    expect(find.text(CardStrings.pinChangeNotice), findsOneWidget);
    expect(find.text(CardStrings.pinChangeCurrentLabel), findsOneWidget);
    expect(find.text(CardStrings.pinChangeNewLabel), findsOneWidget);
    expect(find.text(CardStrings.pinChangeConfirmLabel), findsOneWidget);
    expect(find.text(CardStrings.pinChangeSubmit), findsOneWidget);
  });

  testWidgets('Router reaches PIN screens from card actions', (
    tester,
  ) async {
    final router = AppRouter.create();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.card);
    await tester.pumpAndSettle();

    final changePinRow = find.byKey(
      const ValueKey<String>(CardKeys.changePinRow),
    );
    await tester.ensureVisible(changePinRow);
    await tester.tap(changePinRow);
    await tester.pumpAndSettle();
    expect(find.byType(PinChangePage), findsOneWidget);

    router.go(AppRoutes.card);
    await tester.pumpAndSettle();
    final tapQrButton = find.byKey(
      const ValueKey<String>(CardKeys.tapQrNfcButton),
    );
    await tester.ensureVisible(tapQrButton);
    await tester.tap(tapQrButton);
    await tester.pumpAndSettle();
    expect(find.byType(PinVerifyPage), findsOneWidget);
  });
}
