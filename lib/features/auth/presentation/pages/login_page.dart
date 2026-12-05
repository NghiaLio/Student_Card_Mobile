import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/features/auth/presentation/widgets/login_footer.dart';
import 'package:student_card_mobile/features/auth/presentation/widgets/login_form.dart';
import 'package:student_card_mobile/features/auth/presentation/widgets/login_header.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                        LoginForm(onSubmit: () => _openDashboard(context)),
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
    );
  }

  void _openDashboard(BuildContext context) {
    context.go(AppRoutes.dashboard);
  }
}
