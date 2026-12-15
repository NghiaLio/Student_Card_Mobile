import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/auth/auth_feature.dart';
import 'package:student_card_mobile/features/card/card_feature.dart';
import 'package:student_card_mobile/features/dashboard/dashboard_feature.dart';
import 'package:student_card_mobile/features/study/study_feature.dart';
import 'package:student_card_mobile/features/wallet/wallet_feature.dart';
import 'package:student_card_mobile/routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();
  sl<Logger>().i('Smart Student Card starting');
  await sl<AppCacheStorage>().init();
  await sl<AuthCubit>().restoreSession();
  await Future.wait(<Future<void>>[
    sl<CardCubit>().restoreFromCache(),
    sl<WalletCubit>().restoreFromCache(),
    sl<StudyCubit>().restoreFromCache(),
  ]);
  if (!ApiConfig.useMockApi &&
      sl<AuthCubit>().state.isAuthenticated &&
      (sl<SessionStore>().cardId?.isNotEmpty ?? false)) {
    await sl<CardCubit>().loadCard().timeout(
      const Duration(seconds: 3),
      onTimeout: () {},
    );
  }
  runApp(const SmartStudentCardApp());
}

class SmartStudentCardApp extends StatefulWidget {
  const SmartStudentCardApp({super.key});

  @override
  State<SmartStudentCardApp> createState() => _SmartStudentCardAppState();
}

class _SmartStudentCardAppState extends State<SmartStudentCardApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    setupServiceLocator();
    _router = AppRouter.create();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
        BlocProvider<CardCubit>.value(value: sl<CardCubit>()),
        BlocProvider<WalletCubit>.value(value: sl<WalletCubit>()),
        BlocProvider<StudyCubit>.value(value: sl<StudyCubit>()),
        BlocProvider<DashboardCubit>.value(value: sl<DashboardCubit>()),
      ],
      child: MaterialApp.router(
        title: 'Smart Student Card',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('vi', 'VN'),
        supportedLocales: const <Locale>[
          Locale('vi', 'VN'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: _router,
      ),
    );
  }
}
