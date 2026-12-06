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

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocScope<AuthCubit>(
      child: Builder(
        builder: (context) {
          return Scaffold(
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                const LoginHeader(),
                                const SizedBox(height: AppDimensions.spacingXl),
                                LoginForm(
                                  onSuccess: () {
                                    final mustChangePin = context
                                        .read<AuthCubit>()
                                        .state
                                        .mustChangePin;
                                    context.go(
                                      mustChangePin
                                          ? AppRoutes.pinChange
                                          : AppRoutes.dashboard,
                                    );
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
          );
        },
      ),
    );
  }
}
