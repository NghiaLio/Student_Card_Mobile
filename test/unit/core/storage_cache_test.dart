import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_secure_session_storage.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';

void main() {
  test('AuthCubit restores persisted session from SecureSessionStorage and clears on logout', () async {
    final secure = InMemorySecureSessionStorage();
    final cache = InMemoryAppCacheStorage();

    final auth1 = AuthCubit(
      sessionStore: SessionStore(),
      secureStorage: secure,
      cacheStorage: cache,
    );
    await auth1.login(
      studentId: 'sv20260001@school.edu.vn',
      password: 'password123',
      skipDelay: true,
    );
    await auth1.close();

    final restoredSession = SessionStore();
    final auth2 = AuthCubit(
      sessionStore: restoredSession,
      secureStorage: secure,
      cacheStorage: cache,
    );
    await auth2.restoreSession();

    expect(auth2.state.isAuthenticated, isTrue);
    expect(auth2.state.resolvedStudentId, 'SV20260001');
    expect(restoredSession.studentId, 'SV20260001');
    expect(restoredSession.cardId, isNotEmpty);
    expect(restoredSession.walletId, isNotEmpty);

    auth2.logout();
    await Future<void>.delayed(Duration.zero);

    final auth3 = AuthCubit(
      sessionStore: SessionStore(),
      secureStorage: secure,
      cacheStorage: cache,
    );
    await auth3.restoreSession();
    expect(auth3.state.isAuthenticated, isFalse);

    await auth2.close();
    await auth3.close();
  });

  test('AuthCubit does not restore session when rememberDevice is false', () async {
    final secure = InMemorySecureSessionStorage();
    final auth1 = AuthCubit(
      sessionStore: SessionStore(),
      secureStorage: secure,
    )..toggleRememberDevice(value: false);

    await auth1.login(
      studentId: 'sv20260001@school.edu.vn',
      password: 'password123',
      skipDelay: true,
    );
    await auth1.close();

    final auth2 = AuthCubit(
      sessionStore: SessionStore(),
      secureStorage: secure,
    );
    await auth2.restoreSession();
    expect(auth2.state.isAuthenticated, isFalse);
    await auth2.close();
  });

  test('CardCubit caches profile & photo_base64 without storing PIN', () async {
    final cache = InMemoryAppCacheStorage();
    final card1 = CardCubit(cacheStorage: cache);
    await card1.updateProfile(
      email: 'updated@school.edu.vn',
      className: 'KTPM2026B',
      major: 'Kỹ thuật phần mềm',
      pin: '246810',
    );
    await card1.updatePhoto(
      pin: '246810',
      photoBase64: 'BASE64DATA',
      sizeKb: 9.2,
    );
    card1.incrementTxCounter();
    await Future<void>.delayed(Duration.zero);

    final raw = await cache.readJson(CardDto.cacheKey);
    expect(raw, isNotNull);
    expect(raw!.containsKey('current_pin'), isFalse);
    expect(raw['photo_base64'], 'BASE64DATA');

    final card2 = CardCubit(cacheStorage: cache);
    await card2.restoreFromCache();
    expect(card2.state.email, 'updated@school.edu.vn');
    expect(card2.state.className, 'KTPM2026B');
    expect(card2.state.photoBase64, 'BASE64DATA');
    expect(card2.state.txCounter, 6);

    await card1.close();
    await card2.close();
  });

  test('WalletCubit and StudyCubit persist and restore cached snapshots', () async {
    final cache = InMemoryAppCacheStorage();

    final wallet1 = WalletCubit(cacheStorage: cache)
      ..toggleHideBalance()
      ..completeTopUp(amount: 100000, methodLabel: 'VietQR');
    final study1 = StudyCubit(cacheStorage: cache)
      ..addCourse(
        code: 'IT4999',
        name: 'Đồ án tốt nghiệp',
        credits: 4,
        score10: 9.5,
      );
    await Future<void>.delayed(Duration.zero);

    final wallet2 = WalletCubit(cacheStorage: cache);
    await wallet2.restoreFromCache();
    expect(wallet2.state.hideBalance, isTrue);
    expect(wallet2.state.balance, 575000);
    expect(wallet2.state.walletTransactions.length, 4);

    final study2 = StudyCubit(cacheStorage: cache);
    await study2.restoreFromCache();
    expect(study2.state.courses.any((c) => c.code == 'IT4999'), isTrue);

    await wallet1.close();
    await wallet2.close();
    await study1.close();
    await study2.close();
  });
}
