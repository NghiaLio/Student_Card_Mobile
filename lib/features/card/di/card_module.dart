import 'package:get_it/get_it.dart';

import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/features/card/data/datasources/local/card_local_datasource.dart';
import 'package:student_card_mobile/features/card/data/datasources/remote/card_remote_datasource.dart';
import 'package:student_card_mobile/features/card/data/repositories/card_repository_impl.dart';
import 'package:student_card_mobile/features/card/domain/repositories/card_repository.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';

abstract final class CardModule {
  static void register(GetIt getIt, {required String freshInstanceName}) {
    if (!getIt.isRegistered<CardLocalDataSource>()) {
      getIt.registerLazySingleton<CardLocalDataSource>(
        () => CardLocalDataSource(cacheStorage: getIt<AppCacheStorage>()),
      );
    }
    if (!getIt.isRegistered<CardRemoteDataSource>()) {
      getIt.registerLazySingleton<CardRemoteDataSource>(
        () => CardRemoteDataSource(
          apiClient: getIt<ApiClient>(),
          endpoints: getIt<ApiEndpoints>(),
        ),
      );
    }
    if (!getIt.isRegistered<CardRepository>()) {
      getIt.registerLazySingleton<CardRepository>(
        () => CardRepositoryImpl(
          remoteDataSource: getIt<CardRemoteDataSource>(),
          localDataSource: getIt<CardLocalDataSource>(),
        ),
      );
    }
    if (!getIt.isRegistered<CardCubit>()) {
      getIt.registerLazySingleton<CardCubit>(
        () => CardCubit(
          repository: getIt<CardRepository>(),
          sessionStore: getIt<SessionStore>(),
        ),
      );
    }
    if (!getIt.isRegistered<CardCubit>(instanceName: freshInstanceName)) {
      getIt.registerFactory<CardCubit>(
        CardCubit.new,
        instanceName: freshInstanceName,
      );
    }
  }
}
