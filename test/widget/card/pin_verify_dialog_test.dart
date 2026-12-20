import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_dots.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_keypad.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_verify_dialog.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';

void main() {
  testWidgets(
    'showPinVerifyDialog docks PinVirtualKeyboard below card, hides/reopens on tap, reveals & submits PIN',
    (tester) async {
      String? resultPin;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider<CardCubit>(
            create: (_) => CardCubit(),
            child: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    unawaited(
                      showPinVerifyDialog(
                        context,
                        summary: 'Xác nhận cập nhật ảnh thẻ',
                      ).then((pin) => resultPin = pin),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final dialogCard = find.byKey(
        const ValueKey<String>(CardKeys.pinVerifyDialog),
      );
      final keyboard = find.byKey(
        const ValueKey<String>(CardKeys.pinVirtualKeyboard),
      );
      expect(dialogCard, findsOneWidget);
      expect(keyboard, findsOneWidget);

      // Card dialog sits strictly above the docked virtual keyboard.
      expect(
        tester.getCenter(dialogCard).dy,
        lessThan(tester.getTopLeft(keyboard).dy),
      );
      expect(
        find.descendant(of: dialogCard, matching: find.byType(PinKeypad)),
        findsNothing,
      );

      // Hide virtual keyboard -> hint appears; tap PinDots -> reopens keyboard.
      await tester.tap(
        find.byKey(const ValueKey<String>(CardKeys.pinKeyboardHideButton)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PinKeypad), findsNothing);
      expect(find.text(CardStrings.pinTapDotsToType), findsOneWidget);

      await tester.tap(find.byType(PinDots));
      await tester.pumpAndSettle();
      expect(find.byType(PinKeypad), findsOneWidget);

      // Reveal toggle inside keyboard reveals digits.
      await tester.tap(
        find.byKey(const ValueKey<String>('${CardKeys.pinKeypadDigit}2')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>(CardKeys.pinVerifyToggleObscure)),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<PinDots>(find.byType(PinDots)).obscure, isFalse);

      // Entering remaining demo PIN (246810) pops dialog with the entered PIN.
      for (final d in <String>['4', '6', '8', '1', '0']) {
        await tester.tap(
          find.byKey(ValueKey<String>('${CardKeys.pinKeypadDigit}$d')),
        );
      }
      await tester.pumpAndSettle();

      expect(resultPin, '246810');
      expect(find.byType(PinVerifyDialog), findsNothing);
    },
  );
}
