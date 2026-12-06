import 'package:get_it/get_it.dart';

import 'package:student_card_mobile/di/dashboard_gateway_impl.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/dashboard/domain/dashboard_gateway.dart';
import 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';

final GetIt sl = GetIt.instance;

const String kFreshInstanceName = 'fresh';

void setupServiceLocator() {
  if (!sl.isRegistered<AuthCubit>()) {
    sl.registerLazySingleton<AuthCubit>(AuthCubit.new);
  }
  if (!sl.isRegistered<CardCubit>()) {
    sl.registerLazySingleton<CardCubit>(CardCubit.new);
  }
  if (!sl.isRegistered<WalletCubit>()) {
    sl.registerLazySingleton<WalletCubit>(WalletCubit.new);
  }
  if (!sl.isRegistered<StudyCubit>()) {
    sl.registerLazySingleton<StudyCubit>(StudyCubit.new);
  }
  if (!sl.isRegistered<DashboardGateway>()) {
    sl.registerLazySingleton<DashboardGateway>(
      () => DashboardGatewayImpl(
        authCubit: sl<AuthCubit>(),
        cardCubit: sl<CardCubit>(),
        walletCubit: sl<WalletCubit>(),
        studyCubit: sl<StudyCubit>(),
      ),
    );
  }
  if (!sl.isRegistered<DashboardCubit>()) {
    sl.registerLazySingleton<DashboardCubit>(
      () => DashboardCubit(sl<DashboardGateway>()),
    );
  }

  if (!sl.isRegistered<AuthCubit>(instanceName: kFreshInstanceName)) {
    sl.registerFactory<AuthCubit>(
      AuthCubit.new,
      instanceName: kFreshInstanceName,
    );
  }
  if (!sl.isRegistered<CardCubit>(instanceName: kFreshInstanceName)) {
    sl.registerFactory<CardCubit>(
      CardCubit.new,
      instanceName: kFreshInstanceName,
    );
  }
  if (!sl.isRegistered<WalletCubit>(instanceName: kFreshInstanceName)) {
    sl.registerFactory<WalletCubit>(
      WalletCubit.new,
      instanceName: kFreshInstanceName,
    );
  }
  if (!sl.isRegistered<StudyCubit>(instanceName: kFreshInstanceName)) {
    sl.registerFactory<StudyCubit>(
      StudyCubit.new,
      instanceName: kFreshInstanceName,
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
