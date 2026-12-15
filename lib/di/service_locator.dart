import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/logging/app_logger.dart';
import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/network/stomp_ws_client.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/flutter_secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/hive_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/secure_session_storage.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/di/dashboard_gateway_impl.dart';
import 'package:student_card_mobile/features/auth/auth_feature.dart';
import 'package:student_card_mobile/features/card/card_feature.dart';
import 'package:student_card_mobile/features/dashboard/dashboard_feature.dart';
import 'package:student_card_mobile/features/study/study_feature.dart';
import 'package:student_card_mobile/features/wallet/wallet_feature.dart';

final GetIt sl = GetIt.instance;

const String kFreshInstanceName = 'fresh';

void setupServiceLocator() {
  if (!sl.isRegistered<Logger>()) {
    sl.registerLazySingleton<Logger>(() => AppLogger.root);
  }
  if (!sl.isRegistered<SecureSessionStorage>()) {
    sl.registerLazySingleton<SecureSessionStorage>(
      () => isFlutterTestEnv
          ? InMemorySecureSessionStorage()
          : FlutterSecureSessionStorage(),
    );
  }
  if (!sl.isRegistered<AppCacheStorage>()) {
    sl.registerLazySingleton<AppCacheStorage>(
      () => isFlutterTestEnv
          ? InMemoryAppCacheStorage()
          : HiveAppCacheStorage(),
    );
  }
  if (!sl.isRegistered<SessionStore>()) {
    sl.registerLazySingleton<SessionStore>(SessionStore.new);
  }
  if (!sl.isRegistered<ApiEndpoints>()) {
    sl.registerLazySingleton<ApiEndpoints>(
      () => ApiEndpoints(sl<SessionStore>()),
    );
  }
  if (!sl.isRegistered<ApiClient>()) {
    sl.registerLazySingleton<ApiClient>(
      () => ApiClient(sessionStore: sl<SessionStore>()),
    );
  }
  if (!sl.isRegistered<StompWsClient>()) {
    sl.registerFactory<StompWsClient>(
      () => StompWsClient(sessionStore: sl<SessionStore>()),
    );
  }

  AuthModule.register(sl, freshInstanceName: kFreshInstanceName);
  CardModule.register(sl, freshInstanceName: kFreshInstanceName);
  WalletModule.register(sl, freshInstanceName: kFreshInstanceName);
  StudyModule.register(sl, freshInstanceName: kFreshInstanceName);

  if (!sl.isRegistered<DashboardGateway>()) {
    sl.registerLazySingleton<DashboardGateway>(
      () => DashboardGatewayImpl(
        authCubit: sl<AuthCubit>(),
        cardCubit: sl<CardCubit>(),
        walletCubit: sl<WalletCubit>(),
        studyCubit: sl<StudyCubit>(),
        apiClient: sl<ApiClient>(),
        endpoints: sl<ApiEndpoints>(),
      ),
    );
  }
  if (!sl.isRegistered<DashboardCubit>()) {
    sl.registerLazySingleton<DashboardCubit>(
      () => DashboardCubit(sl<DashboardGateway>()),
    );
  }
  if (!sl.isRegistered<DashboardCubit>(instanceName: kFreshInstanceName)) {
    sl.registerFactory<DashboardCubit>(
      () => DashboardCubit(
        DashboardGatewayImpl(
          authCubit: sl<AuthCubit>(instanceName: kFreshInstanceName),
          cardCubit: sl<CardCubit>(instanceName: kFreshInstanceName),
          walletCubit: sl<WalletCubit>(instanceName: kFreshInstanceName),
          studyCubit: sl<StudyCubit>(instanceName: kFreshInstanceName),
        ),
      ),
      instanceName: kFreshInstanceName,
    );
  }
}

Future<void> resetServiceLocator() => sl.reset();
