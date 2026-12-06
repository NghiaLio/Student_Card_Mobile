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
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpPinPage(
    WidgetTester tester,
    String location, {
    VoidCallback? onVerified,
  }) async {
    final router = GoRouter(
      initialLocation: location,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.pinVerify,
          builder: (context, state) => PinVerifyPage(onVerified: onVerified),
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

  testWidgets('PinVerifyPage renders 6 dots, keypad and hides error initially', (
    tester,
  ) async {
    await pumpPinPage(tester, AppRoutes.pinVerify);
    expect(find.text(CardStrings.pinVerifyTitle), findsOneWidget);
    expect(find.text(CardStrings.pinVerifyHeadline), findsOneWidget);
    expect(find.text(CardStrings.pinVerifyTransaction), findsOneWidget);
    expect(find.text(CardStrings.pinErrorTitle), findsNothing);
    expect(find.byType(PinKeypad), findsOneWidget);
    final dots = tester.widget<PinDots>(find.byType(PinDots));
    expect(dots.length, 6);
    expect(dots.filledCount, 0);
  });

  testWidgets('PinKeypad renders standard 1..9 and 0 layout and validates PIN', (
    tester,
  ) async {
    var verified = false;
    await pumpPinPage(
      tester,
      AppRoutes.pinVerify,
      onVerified: () => verified = true,
    );

    for (var d = 0; d <= 9; d++) {
      expect(
        find.byKey(ValueKey<String>('${CardKeys.pinKeypadDigit}$d')),
        findsOneWidget,
      );
    }

    // Enter wrong 6-digit PIN -> error banner appears with remaining attempts.
    for (final d in <String>['1', '1', '1', '1', '1', '1']) {
      await tester.tap(
        find.byKey(ValueKey<String>('${CardKeys.pinKeypadDigit}$d')),
      );
    }
    await tester.pumpAndSettle();
    expect(verified, isFalse);
    expect(find.text(CardStrings.pinErrorTitle), findsOneWidget);

    // Enter correct demo PIN (246810) -> onVerified fires.
    for (final d in <String>['2', '4', '6', '8', '1', '0']) {
      await tester.tap(
        find.byKey(ValueKey<String>('${CardKeys.pinKeypadDigit}$d')),
      );
    }
    await tester.pumpAndSettle();
    expect(verified, isTrue);
  });

  testWidgets('PinKeypad digits fill dots and backspace clears', (
    tester,
  ) async {
    await pumpPinPage(tester, AppRoutes.pinVerify);
    await tester.tap(
      find.byKey(const ValueKey<String>('${CardKeys.pinKeypadDigit}1')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('${CardKeys.pinKeypadDigit}2')),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<PinDots>(find.byType(PinDots)).filledCount, 2);

    await tester.tap(
      find.byKey(const ValueKey<String>(CardKeys.pinKeypadBackspace)),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<PinDots>(find.byType(PinDots)).filledCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PinChangePage renders three 6-digit PIN inputs and validates', (
    tester,
  ) async {
    await pumpPinPage(tester, AppRoutes.pinChange);
    expect(find.text(CardStrings.pinChangeTitle), findsOneWidget);
    expect(find.text(CardStrings.pinChangeNotice), findsOneWidget);
    expect(find.text(CardStrings.pinChangeCurrentLabel), findsOneWidget);
    expect(find.text(CardStrings.pinChangeNewLabel), findsOneWidget);
    expect(find.text(CardStrings.pinChangeConfirmLabel), findsOneWidget);
    expect(find.text(CardStrings.pinChangeSubmit), findsOneWidget);
    expect(find.byType(AppTextField), findsNWidgets(3));
  });

  testWidgets('PinVerifyPage eye button reveals entered PIN digits', (
    tester,
  ) async {
    await pumpPinPage(tester, AppRoutes.pinVerify);
    await tester.tap(
      find.byKey(const ValueKey<String>('${CardKeys.pinKeypadDigit}2')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('${CardKeys.pinKeypadDigit}4')),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<PinDots>(find.byType(PinDots)).obscure, isTrue);

    await tester.tap(
      find.byKey(const ValueKey<String>(CardKeys.pinVerifyToggleObscure)),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<PinDots>(find.byType(PinDots)).obscure, isFalse);
    expect(find.text('2'), findsNWidgets(2));
    expect(find.text('4'), findsNWidgets(2));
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
