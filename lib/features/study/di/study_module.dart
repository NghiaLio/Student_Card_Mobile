import 'package:get_it/get_it.dart';

import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/features/study/data/datasources/local/study_local_datasource.dart';
import 'package:student_card_mobile/features/study/data/datasources/remote/study_remote_datasource.dart';
import 'package:student_card_mobile/features/study/data/repositories/study_repository_impl.dart';
import 'package:student_card_mobile/features/study/domain/repositories/study_repository.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';

abstract final class StudyModule {
  static void register(GetIt getIt, {required String freshInstanceName}) {
    if (!getIt.isRegistered<StudyLocalDataSource>()) {
      getIt.registerLazySingleton<StudyLocalDataSource>(
        () => StudyLocalDataSource(cacheStorage: getIt<AppCacheStorage>()),
      );
    }
    if (!getIt.isRegistered<StudyRemoteDataSource>()) {
      getIt.registerLazySingleton<StudyRemoteDataSource>(
        () => StudyRemoteDataSource(
          apiClient: getIt<ApiClient>(),
          endpoints: getIt<ApiEndpoints>(),
        ),
      );
    }
    if (!getIt.isRegistered<StudyRepository>()) {
      getIt.registerLazySingleton<StudyRepository>(
        () => StudyRepositoryImpl(
          remoteDataSource: getIt<StudyRemoteDataSource>(),
          localDataSource: getIt<StudyLocalDataSource>(),
        ),
      );
    }
    if (!getIt.isRegistered<StudyCubit>()) {
      getIt.registerLazySingleton<StudyCubit>(
        () => StudyCubit(repository: getIt<StudyRepository>()),
      );
    }
    if (!getIt.isRegistered<StudyCubit>(instanceName: freshInstanceName)) {
      getIt.registerFactory<StudyCubit>(
        StudyCubit.new,
        instanceName: freshInstanceName,
      );
    }
  }
}
