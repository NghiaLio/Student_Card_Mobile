import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';

void main() {
  setUp(() async {
    await resetServiceLocator();
    setupServiceLocator();
  });

  tearDown(resetServiceLocator);

  test('setupServiceLocator registers all Cubits and DashboardGateway', () {
    expect(sl.isRegistered<AuthCubit>(), isTrue);
    expect(sl.isRegistered<CardCubit>(), isTrue);
    expect(sl.isRegistered<WalletCubit>(), isTrue);
    expect(sl.isRegistered<StudyCubit>(), isTrue);
    expect(sl.isRegistered<DashboardCubit>(), isTrue);

    expect(identical(sl<WalletCubit>(), sl<WalletCubit>()), isTrue);
    expect(
      identical(
        sl<WalletCubit>(instanceName: kFreshInstanceName),
        sl<WalletCubit>(instanceName: kFreshInstanceName),
      ),
      isFalse,
    );
  });

  test('DashboardCubit reflects live updates from Card, Wallet and Study', () async {
    final wallet = sl<WalletCubit>();
    final card = sl<CardCubit>();
    final dashboard = sl<DashboardCubit>();

    expect(dashboard.state.balance, 475000);
    expect(dashboard.state.txCounterLabel, 'TX #5');

    wallet.completeTopUp(amount: 100000, methodLabel: 'VietQR');
    card.incrementTxCounter();
    await Future<void>.delayed(Duration.zero);

    expect(dashboard.state.balance, 575000);
    expect(dashboard.state.txCounterLabel, 'TX #6');
  });
}
