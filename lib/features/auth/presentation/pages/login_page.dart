import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/auth/presentation/widgets/login_footer.dart';
import 'package:student_card_mobile/features/auth/presentation/widgets/login_form.dart';
import 'package:student_card_mobile/features/auth/presentation/widgets/login_header.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPinDialogOpen = false;

  Future<void> _handleMustChangePin(BuildContext ctx) async {
    if (!mounted || _isPinDialogOpen) return;
    _isPinDialogOpen = true;
    await MustChangePinDialog.show(
      ctx,
      onConfirm: () {
        _isPinDialogOpen = false;
        if (ctx.mounted) {
          ctx.go(AppRoutes.pinChange);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocScope<AuthCubit>(
      child: Builder(
        builder: (context) {
          return BlocListener<AuthCubit, AuthState>(
            listenWhen: (prev, curr) =>
                curr.isAuthenticated &&
                curr.mustChangePin &&
                (!prev.isAuthenticated || !prev.mustChangePin),
            listener: (ctx, state) => unawaited(_handleMustChangePin(ctx)),
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.pageMargin,
                                vertical: AppDimensions.spacingXl,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  const LoginHeader(),
                                  const SizedBox(height: AppDimensions.spacingXl),
                                  LoginForm(
                                    onSuccess: () async {
                                      final mustChangePin = context
                                          .read<AuthCubit>()
                                          .state
                                          .mustChangePin;
                                      if (!mustChangePin) {
                                        context.go(AppRoutes.dashboard);
                                        return;
                                      }
                                      await _handleMustChangePin(context);
                                    },
                                  ),
                                  const SizedBox(height: AppDimensions.spacingXl),
                                  const LoginFooter(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
