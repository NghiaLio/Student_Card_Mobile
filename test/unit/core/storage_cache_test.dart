import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_secure_session_storage.dart';
import 'package:student_card_mobile/features/auth/data/datasources/local/auth_local_datasource.dart';
import 'package:student_card_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:student_card_mobile/features/auth/domain/entities/auth_session_entity.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/data/datasources/local/card_local_datasource.dart';
import 'package:student_card_mobile/features/card/data/repositories/card_repository_impl.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/study/data/datasources/local/study_local_datasource.dart';
import 'package:student_card_mobile/features/study/data/repositories/study_repository_impl.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/wallet/data/datasources/local/wallet_local_datasource.dart';
import 'package:student_card_mobile/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';

void main() {
  test(
    'BR-AUTH-002 · persists and restores the student display name',
    () async {
      final secure = InMemorySecureSessionStorage();
      final repository = AuthRepositoryImpl(
        localDataSource: AuthLocalDataSource(
          secureStorage: secure,
          cacheStorage: InMemoryAppCacheStorage(),
        ),
      );
      const session = AuthSessionEntity(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
        studentId: 'student-id',
        cardId: 'card-id',
        walletId: 'wallet-id',
        mustChangePin: false,
        studentName: 'Nguyễn Văn A',
        loginIdentifier: 'SV20260001',
      );
      await repository.saveSession(session);

      final auth = AuthCubit(
        repository: repository,
        sessionStore: SessionStore(),
      );
      await auth.restoreSession();

      expect(auth.state.studentName, 'Nguyễn Văn A');
      auth.logout();
      expect(auth.state.studentName, isNull);
      await auth.close();

      await Future<void>.delayed(Duration.zero);
      final loggedOutAuth = AuthCubit(
        repository: repository,
        sessionStore: SessionStore(),
      );
      await loggedOutAuth.restoreSession();
      expect(loggedOutAuth.state.isAuthenticated, isFalse);
      expect(loggedOutAuth.state.studentName, isNull);
      await loggedOutAuth.close();
    },
  );

  test(
    'AuthCubit restores persisted session from SecureSessionStorage and clears on logout',
    () async {
      final secure = InMemorySecureSessionStorage();
      final cache = InMemoryAppCacheStorage();

      final auth1 = AuthCubit(
        repository: AuthRepositoryImpl(
          localDataSource: AuthLocalDataSource(
            secureStorage: secure,
            cacheStorage: cache,
          ),
        ),
        sessionStore: SessionStore(),
      );
      await auth1.login(
        studentId: 'sv20260001@school.edu.vn',
        password: 'password123',
        skipDelay: true,
      );
      await auth1.close();

      final restoredSession = SessionStore();
      final auth2 = AuthCubit(
        repository: AuthRepositoryImpl(
          localDataSource: AuthLocalDataSource(
            secureStorage: secure,
            cacheStorage: cache,
          ),
        ),
        sessionStore: restoredSession,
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
        repository: AuthRepositoryImpl(
          localDataSource: AuthLocalDataSource(
            secureStorage: secure,
            cacheStorage: cache,
          ),
        ),
        sessionStore: SessionStore(),
      );
      await auth3.restoreSession();
      expect(auth3.state.isAuthenticated, isFalse);

      await auth2.close();
      await auth3.close();
    },
  );

  test(
    'AuthCubit does not restore session when rememberDevice is false',
    () async {
      final secure = InMemorySecureSessionStorage();
      final cache = InMemoryAppCacheStorage();
      final auth1 = AuthCubit(
        repository: AuthRepositoryImpl(
          localDataSource: AuthLocalDataSource(
            secureStorage: secure,
            cacheStorage: cache,
          ),
        ),
        sessionStore: SessionStore(),
      )..toggleRememberDevice(value: false);

      await auth1.login(
        studentId: 'sv20260001@school.edu.vn',
        password: 'password123',
        skipDelay: true,
      );
      await auth1.close();

      final auth2 = AuthCubit(
        repository: AuthRepositoryImpl(
          localDataSource: AuthLocalDataSource(
            secureStorage: secure,
            cacheStorage: cache,
          ),
        ),
        sessionStore: SessionStore(),
      );
      await auth2.restoreSession();
      expect(auth2.state.isAuthenticated, isFalse);
      await auth2.close();
    },
  );

  test('CardCubit caches profile & photo_base64 without storing PIN', () async {
    final cache = InMemoryAppCacheStorage();
    final card1 = CardCubit(
      repository: CardRepositoryImpl(
        localDataSource: CardLocalDataSource(cacheStorage: cache),
      ),
      sessionStore: SessionStore(),
    );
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

    final card2 = CardCubit(
      repository: CardRepositoryImpl(
        localDataSource: CardLocalDataSource(cacheStorage: cache),
      ),
      sessionStore: SessionStore(),
    );
    await card2.restoreFromCache();
    expect(card2.state.email, 'updated@school.edu.vn');
    expect(card2.state.className, 'KTPM2026B');
    expect(card2.state.photoBase64, 'BASE64DATA');
    expect(card2.state.txCounter, 6);

    await card1.close();
    await card2.close();
  });

  test(
    'WalletCubit and StudyCubit persist and restore cached snapshots',
    () async {
      final cache = InMemoryAppCacheStorage();

      final wallet1 =
          WalletCubit(
              repository: WalletRepositoryImpl(
                localDataSource: WalletLocalDataSource(cacheStorage: cache),
              ),
              sessionStore: SessionStore(),
            )
            ..toggleHideBalance()
            ..completeTopUp(amount: 100000, methodLabel: 'VietQR');
      final study1 =
          StudyCubit(
            repository: StudyRepositoryImpl(
              localDataSource: StudyLocalDataSource(cacheStorage: cache),
            ),
          )..addCourse(
            code: 'IT4999',
            name: 'Đồ án tốt nghiệp',
            credits: 4,
            score10: 9.5,
          );
      await Future<void>.delayed(Duration.zero);

      final wallet2 = WalletCubit(
        repository: WalletRepositoryImpl(
          localDataSource: WalletLocalDataSource(cacheStorage: cache),
        ),
        sessionStore: SessionStore(),
      );
      await wallet2.restoreFromCache();
      expect(wallet2.state.hideBalance, isTrue);
      expect(wallet2.state.balance, 575000);
      expect(wallet2.state.walletTransactions.length, 4);

      final study2 = StudyCubit(
        repository: StudyRepositoryImpl(
          localDataSource: StudyLocalDataSource(cacheStorage: cache),
        ),
      );
      await study2.restoreFromCache();
      expect(study2.state.courses.any((c) => c.code == 'IT4999'), isTrue);

      await wallet1.close();
      await wallet2.close();
      await study1.close();
      await study2.close();
    },
  );
}
