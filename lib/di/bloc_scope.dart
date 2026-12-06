import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/di/service_locator.dart';

/// Resolves Cubit [B] from [BlocProvider] in context or falls back to `get_it`.
///
/// In production, `main.dart` provides app-wide singletons from `sl<B>()`.
/// In standalone widget tests that pump a single page, a fresh instance is
/// created from `sl<B>(instanceName: kFreshInstanceName)` so tests stay isolated.
class BlocScope<B extends StateStreamableSource<Object?>>
    extends StatelessWidget {
  const BlocScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    try {
      context.read<B>();
      return child;
    } on ProviderNotFoundException {
      setupServiceLocator();
      if (isFlutterTestEnv) {
        return BlocProvider<B>(
          create: (_) => sl<B>(instanceName: kFreshInstanceName),
          child: child,
        );
      }
      return BlocProvider<B>.value(
        value: sl<B>(),
        child: child,
      );
    }
  }
}
