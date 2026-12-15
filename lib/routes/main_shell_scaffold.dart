import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/logging/app_logger.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/auth/auth_feature.dart';
import 'package:student_card_mobile/features/card/card_feature.dart';
import 'package:student_card_mobile/features/dashboard/dashboard_feature.dart';
import 'package:student_card_mobile/features/study/study_feature.dart';
import 'package:student_card_mobile/features/wallet/wallet_feature.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class MainShellScaffold extends StatefulWidget {
  const MainShellScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  static final Logger _routeLog = AppLogger.tagged('ROUTE');
  static const List<String> _tabRoutes = <String>[
    AppRoutes.dashboard,
    AppRoutes.card,
    AppRoutes.study,
    AppRoutes.wallet,
  ];
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    if (!ApiConfig.useMockApi) {
      unawaited(sl<DashboardCubit>().refresh());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkMustChangePin());
  }

  void _checkMustChangePin() {
    if (!mounted || _isDialogOpen) return;
    final auth = sl<AuthCubit>().state;
    final card = sl<CardCubit>().state;
    final mustChange =
        auth.mustChangePin ||
        card.mustChangePin ||
        sl<SessionStore>().mustChangePin;
    if (!mustChange) return;

    _isDialogOpen = true;
    unawaited(
      MustChangePinDialog.show(
        context,
        onConfirm: () {
          _isDialogOpen = false;
          if (mounted) {
            context.go(AppRoutes.pinChange);
          }
        },
      ),
    );
  }

  void _refreshTab(int index) {
    if (ApiConfig.useMockApi) return;
    switch (index) {
      case 0:
        unawaited(sl<DashboardCubit>().refresh());
      case 1:
        unawaited(sl<CardCubit>().loadCard());
      case 2:
        unawaited(sl<StudyCubit>().refresh());
      case 3:
        unawaited(sl<WalletCubit>().refresh());
    }
  }

  void _showErrorSnackBar(String? message, VoidCallback clear) {
    if (!mounted || message == null || message.trim().isEmpty) return;
    showAppSnackBar(context, message, isError: true);
    clear();
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = sl<AuthCubit>();
    final cardCubit = sl<CardCubit>();
    final walletCubit = sl<WalletCubit>();
    final studyCubit = sl<StudyCubit>();

    return MultiBlocListener(
      listeners: <BlocListener<dynamic, dynamic>>[
        BlocListener<AuthCubit, AuthState>(
          bloc: authCubit,
          listenWhen: (prev, curr) => !prev.mustChangePin && curr.mustChangePin,
          listener: (context, state) => _checkMustChangePin(),
        ),
        BlocListener<CardCubit, CardState>(
          bloc: cardCubit,
          listenWhen: (prev, curr) => !prev.mustChangePin && curr.mustChangePin,
          listener: (context, state) => _checkMustChangePin(),
        ),
        BlocListener<CardCubit, CardState>(
          bloc: cardCubit,
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              curr.errorMessage != prev.errorMessage,
          listener: (context, state) =>
              _showErrorSnackBar(state.errorMessage, cardCubit.clearError),
        ),
        BlocListener<WalletCubit, WalletState>(
          bloc: walletCubit,
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              curr.errorMessage != prev.errorMessage,
          listener: (context, state) =>
              _showErrorSnackBar(state.errorMessage, walletCubit.clearError),
        ),
        BlocListener<StudyCubit, StudyState>(
          bloc: studyCubit,
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              curr.errorMessage != prev.errorMessage,
          listener: (context, state) =>
              _showErrorSnackBar(state.errorMessage, studyCubit.clearError),
        ),
      ],
      child: BlocBuilder<CardCubit, CardState>(
        bloc: cardCubit,
        builder: (context, cardState) {
          return BlocBuilder<AuthCubit, AuthState>(
            bloc: authCubit,
            builder: (context, authState) {
              final mustChange =
                  authState.mustChangePin ||
                  cardState.mustChangePin ||
                  sl<SessionStore>().mustChangePin;
              return AbsorbPointer(
                absorbing: mustChange,
                child: Scaffold(
                  backgroundColor: AppColors.background,
                  body: widget.navigationShell,
                  bottomNavigationBar: AppBottomNav(
                    currentIndex: widget.navigationShell.currentIndex,
                    items: const <AppBottomNavItem>[
                      AppBottomNavItem(
                        label: AppStrings.navHome,
                        icon: Icons.home,
                      ),
                      AppBottomNavItem(
                        label: AppStrings.navCard,
                        icon: Icons.credit_card,
                      ),
                      AppBottomNavItem(
                        label: AppStrings.navStudy,
                        icon: Icons.calendar_today,
                      ),
                      AppBottomNavItem(
                        label: AppStrings.navWallet,
                        icon: Icons.account_balance_wallet,
                      ),
                    ],
                    onDestinationSelected: (index) {
                      if (mustChange) return;
                      if (index >= 0 && index < _tabRoutes.length) {
                        _routeLog.i('SWITCH TAB → ${_tabRoutes[index]}');
                      }
                      _refreshTab(index);
                      widget.navigationShell.goBranch(
                        index,
                        initialLocation:
                            index == widget.navigationShell.currentIndex,
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
