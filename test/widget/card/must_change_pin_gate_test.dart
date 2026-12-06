import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/auth/domain/entities/auth_session_entity.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/main.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';

void main() {
  setUp(() async {
    await resetServiceLocator();
    setupServiceLocator();
  });

  tearDown(resetServiceLocator);

  testWidgets(
    'shows mandatory dialog on must_change_pin and blocks until PIN is changed',
    (tester) async {
      await tester.pumpWidget(const SmartStudentCardApp());
      await tester.pumpAndSettle();

      // Simulate API login returning must_change_pin: true
      sl<AuthCubit>().applySessionEntity(
        const AuthSessionEntity(
          accessToken: 'tok',
          refreshToken: 'rt',
          studentId: 'SV20260001',
          cardId: 'card-1',
          walletId: 'wallet-1',
          mustChangePin: true,
        ),
      );
      sl<CardCubit>().markMustChangePin(errorCode: '9A0D');
      await tester.pumpAndSettle();

      // Dialog must appear (cannot be dismissed by tapping outside)
      expect(find.text(AppStrings.mustChangePinDialogTitle), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.mustChangePinDialogTitle), findsOneWidget);

      // Tap confirm -> navigates straight to PinChangePage
      await tester.tap(find.text(AppStrings.mustChangePinDialogConfirm));
      await tester.pumpAndSettle();
      expect(find.text(CardStrings.pinChangeTitle), findsOneWidget);

      // Complete PIN change -> unlocks and navigates to Dashboard
      await tester.enterText(
        find.byKey(const ValueKey<String>(CardKeys.pinChangeCurrentInput)),
        '246810',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>(CardKeys.pinChangeNewInput)),
        '357913',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>(CardKeys.pinChangeConfirmInput)),
        '357913',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>(CardKeys.pinChangeSubmitButton)),
      );
      await tester.pumpAndSettle();

      expect(sl<AuthCubit>().state.mustChangePin, isFalse);
      expect(sl<CardCubit>().state.mustChangePin, isFalse);
      expect(find.text(AppStrings.navHome), findsOneWidget);
    },
  );
}
