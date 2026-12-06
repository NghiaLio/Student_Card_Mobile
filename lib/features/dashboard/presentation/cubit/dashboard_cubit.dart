import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';

import 'package:student_card_mobile/features/dashboard/domain/dashboard_gateway.dart';
import 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_state.dart';

export 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._gateway) : super(_gateway.readSnapshot()) {
    _subscription = _gateway.watchSnapshots().listen(emit);
  }

  final DashboardGateway _gateway;
  StreamSubscription<DashboardState>? _subscription;

  void toggleHideBalance() => _gateway.toggleHideBalance();

  Future<void> refresh({bool skipDelay = false}) =>
      _gateway.refresh(skipDelay: skipDelay);

  void logout() => _gateway.logout();

  Future<void> showCodeDialog(BuildContext context) =>
      _gateway.showCodeDialog(context);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
