import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/domain/entities/card_entity.dart';
import 'package:student_card_mobile/features/card/domain/entities/pin_verify_outcome.dart';
import 'package:student_card_mobile/features/card/domain/repositories/card_repository.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_profile_page.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_keypad.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_verify_dialog.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

class _FakeCardRepository implements CardRepository {
  @override
  Future<CardEntity?> readCachedCard() async => null;

  @override
  Future<void> saveCachedCard(CardEntity card) async {}

  @override
  Future<ApiResult<CardEntity>> readCard() async =>
      const ApiResult<CardEntity>.failure('unused');

  @override
  Future<PinVerifyOutcome> verifyPin(String pin) async =>
      PinVerifyOutcome(verified: pin == '246810', remainingAttempts: 9);

  @override
  Future<ApiResult<void>> changePin({
    required String oldPin,
    required String newPin,
  }) async => const ApiResult<void>.success(null);

  @override
  Future<ApiResult<void>> updateProfile({
    required String pin,
    String? email,
    String? className,
    String? major,
  }) async => const ApiResult<void>.success(null);

  @override
  Future<ApiResult<int>> updatePhoto({
    required String pin,
    required String photoBase64,
  }) async => const ApiResult<int>.success(1024);

  @override
  Future<ApiResult<void>> deletePhoto({required String pin}) async =>
      const ApiResult<void>.success(null);

  @override
  Future<ApiResult<Map<String, dynamic>>> generatePaymentQr() async =>
      const ApiResult<Map<String, dynamic>>.failure('unused');
}

void main() {
  late CardCubit cardCubit;

  setUp(() async {
    await resetServiceLocator();
    setupServiceLocator();
    sl<SessionStore>().clear();
    cardCubit = CardCubit(
      repository: _FakeCardRepository(),
      sessionStore: sl<SessionStore>(),
    )..applyEntity(
        const CardEntity(
          cardId: 'card-sv20260001',
          studentName: CardStrings.cardName,
          studentId: CardStrings.cardStudentId,
          email: CardStrings.profileEmailValue,
          className: CardStrings.profileClassValue,
          major: CardStrings.profileMajorValue,
          cohort: CardStrings.cardCohort,
          serial: CardStrings.cardSerial,
          hasPhoto: true,
          photoSizeKb: 8.4,
          remainingPinAttempts: 9,
          txCounter: 5,
          mustChangePin: false,
        ),
      );
  });

  tearDown(() async {
    await cardCubit.close();
    await resetServiceLocator();
  });

  Future<void> pumpProfile(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.cardProfile,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.cardProfile,
          builder: (context, state) => BlocProvider<CardCubit>.value(
            value: cardCubit,
            child: const CardProfilePage(),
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

  testWidgets(
    'CardProfilePage merges profile fields and photo section without inline PIN',
    (tester) async {
      await pumpProfile(tester);
      expect(find.text(CardStrings.editProfileTitle), findsOneWidget);
      expect(find.text(CardStrings.profileSubtitle), findsOneWidget);
      expect(find.text(CardStrings.cardName), findsOneWidget);
      expect(find.text(CardStrings.profileFixedMeta), findsOneWidget);
      expect(find.text(CardStrings.profileFixedLabel), findsOneWidget);
      expect(find.text(CardStrings.profileEmailLabel), findsOneWidget);
      expect(find.text(CardStrings.profileClassLabel), findsOneWidget);
      expect(find.text(CardStrings.profileMajorLabel), findsOneWidget);
      expect(find.text(CardStrings.photoPickAction), findsOneWidget);
      expect(find.text(CardStrings.photoDelete), findsOneWidget);
      expect(find.text(CardStrings.profileCancel), findsOneWidget);
      expect(find.text(CardStrings.profileSave), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>(CardKeys.profilePinInput)),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>(CardKeys.photoPinInput)),
        findsNothing,
      );
    },
  );

  testWidgets(
    'CardProfilePage opens PinVerifyDialog when no active card session and caches session',
    (tester) async {
      await pumpProfile(tester);

      await tester.enterText(
        find.byKey(const ValueKey<String>(CardKeys.profileEmailInput)),
        'newmail@school.edu.vn',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>(CardKeys.profileSaveButton)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PinVerifyDialog), findsOneWidget);
      expect(find.byType(PinKeypad), findsOneWidget);
      expect(find.text(CardStrings.pinDialogSessionNote), findsOneWidget);

      for (final digit in <String>['2', '4', '6', '8', '1', '0']) {
        await tester.tap(
          find.byKey(ValueKey<String>('${CardKeys.pinKeypadDigit}$digit')),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.byType(PinVerifyDialog), findsNothing);
      expect(
        sl<SessionStore>().getValidCardPinSession('card-sv20260001'),
        '246810',
      );
    },
  );

  testWidgets(
    'CardProfilePage skips PinVerifyDialog while card PIN session is still valid',
    (tester) async {
      sl<SessionStore>().saveCardPinSession(
        cardId: 'card-sv20260001',
        pin: '246810',
      );

      await pumpProfile(tester);
      expect(find.text('Phiên thẻ đang hoạt động'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>(CardKeys.profileSaveButton)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PinVerifyDialog), findsNothing);
    },
  );

  test('SessionStore card PIN session expires after TTL', () {
    final store = SessionStore();
    final t0 = DateTime(2026, 12, 15, 12);
    store.saveCardPinSession(
      cardId: 'card-1',
      pin: '246810',
      ttl: const Duration(minutes: 2),
      now: t0,
    );

    expect(
      store.getValidCardPinSession(
        'card-1',
        now: t0.add(const Duration(minutes: 1, seconds: 59)),
      ),
      '246810',
    );
    expect(
      store.getValidCardPinSession(
        'card-1',
        now: t0.add(const Duration(minutes: 2)),
      ),
      isNull,
    );
  });
}
