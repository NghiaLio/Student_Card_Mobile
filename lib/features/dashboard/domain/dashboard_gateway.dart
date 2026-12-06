import 'package:flutter/widgets.dart';

import 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_state.dart';

/// Bridges cross-feature state into the Dashboard feature via the DI layer.
abstract class DashboardGateway {
  DashboardState readSnapshot();

  Stream<DashboardState> watchSnapshots();

  void toggleHideBalance();

  Future<void> refresh({bool skipDelay = false});

  void logout();

  Future<void> showCodeDialog(BuildContext context);
}
