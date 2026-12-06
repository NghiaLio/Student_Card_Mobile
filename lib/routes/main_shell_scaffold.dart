import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class MainShellScaffold extends StatefulWidget {
  const MainShellScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkMustChangePin());
  }

  void _checkMustChangePin() {
    if (!mounted || _isDialogOpen) return;
    final auth = sl<AuthCubit>().state;
    final card = sl<CardCubit>().state;
    final mustChange = auth.mustChangePin || card.mustChangePin;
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

  @override
  Widget build(BuildContext context) {
    final authCubit = sl<AuthCubit>();
    final cardCubit = sl<CardCubit>();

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
      ],
      child: BlocBuilder<CardCubit, CardState>(
        bloc: cardCubit,
        builder: (context, cardState) {
          return BlocBuilder<AuthCubit, AuthState>(
            bloc: authCubit,
            builder: (context, authState) {
              final mustChange =
                  authState.mustChangePin || cardState.mustChangePin;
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
