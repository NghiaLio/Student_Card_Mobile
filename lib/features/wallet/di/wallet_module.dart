import 'package:get_it/get_it.dart';

import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/network/stomp_ws_client.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/features/wallet/data/datasources/local/wallet_local_datasource.dart';
import 'package:student_card_mobile/features/wallet/data/datasources/remote/wallet_remote_datasource.dart';
import 'package:student_card_mobile/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:student_card_mobile/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_realtime_controller.dart';

abstract final class WalletModule {
  static void register(GetIt getIt, {required String freshInstanceName}) {
    if (!getIt.isRegistered<WalletLocalDataSource>()) {
      getIt.registerLazySingleton<WalletLocalDataSource>(
        () => WalletLocalDataSource(cacheStorage: getIt<AppCacheStorage>()),
      );
    }
    if (!getIt.isRegistered<WalletRemoteDataSource>()) {
      getIt.registerLazySingleton<WalletRemoteDataSource>(
        () => WalletRemoteDataSource(
          apiClient: getIt<ApiClient>(),
          endpoints: getIt<ApiEndpoints>(),
          sessionStore: getIt<SessionStore>(),
        ),
      );
    }
    if (!getIt.isRegistered<WalletRepository>()) {
      getIt.registerLazySingleton<WalletRepository>(
        () => WalletRepositoryImpl(
          remoteDataSource: getIt<WalletRemoteDataSource>(),
          localDataSource: getIt<WalletLocalDataSource>(),
        ),
      );
    }
    if (!getIt.isRegistered<WalletCubit>()) {
      getIt.registerLazySingleton<WalletCubit>(
        () => WalletCubit(
          repository: getIt<WalletRepository>(),
          sessionStore: getIt<SessionStore>(),
        ),
      );
    }
    if (!getIt.isRegistered<WalletCubit>(instanceName: freshInstanceName)) {
      getIt.registerFactory<WalletCubit>(
        WalletCubit.new,
        instanceName: freshInstanceName,
      );
    }
    if (!getIt.isRegistered<WalletRealtimeController>()) {
      getIt.registerLazySingleton<WalletRealtimeController>(
        () => WalletRealtimeController(
          stompClient: getIt<StompWsClient>(),
          sessionStore: getIt<SessionStore>(),
          repository: getIt<WalletRepository>(),
        ),
      );
    }
  }
}
