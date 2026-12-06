import 'package:get_it/get_it.dart';

import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/secure_session_storage.dart';
import 'package:student_card_mobile/features/auth/data/datasources/local/auth_local_datasource.dart';
import 'package:student_card_mobile/features/auth/data/datasources/remote/auth_remote_datasource.dart';
import 'package:student_card_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:student_card_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';

abstract final class AuthModule {
  static void register(GetIt getIt, {required String freshInstanceName}) {
    if (!getIt.isRegistered<AuthLocalDataSource>()) {
      getIt.registerLazySingleton<AuthLocalDataSource>(
        () => AuthLocalDataSource(
          secureStorage: getIt<SecureSessionStorage>(),
          cacheStorage: getIt<AppCacheStorage>(),
        ),
      );
    }
    if (!getIt.isRegistered<AuthRemoteDataSource>()) {
      getIt.registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSource(
          apiClient: getIt<ApiClient>(),
          endpoints: getIt<ApiEndpoints>(),
          sessionStore: getIt<SessionStore>(),
        ),
      );
    }
    if (!getIt.isRegistered<AuthRepository>()) {
      getIt.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
          remoteDataSource: getIt<AuthRemoteDataSource>(),
          localDataSource: getIt<AuthLocalDataSource>(),
        ),
      );
    }
    if (!getIt.isRegistered<AuthCubit>()) {
      getIt.registerLazySingleton<AuthCubit>(
        () => AuthCubit(
          repository: getIt<AuthRepository>(),
          sessionStore: getIt<SessionStore>(),
        ),
      );
    }
    if (!getIt.isRegistered<AuthCubit>(instanceName: freshInstanceName)) {
      getIt.registerFactory<AuthCubit>(
        AuthCubit.new,
        instanceName: freshInstanceName,
      );
    }
  }
}
