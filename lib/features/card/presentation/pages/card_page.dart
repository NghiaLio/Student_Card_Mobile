import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_code_dialog.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_header.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/card_management_card.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/student_physical_card.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardPage extends StatelessWidget {
  const CardPage({this.showBottomNav = true, super.key});

  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return BlocScope<CardCubit>(
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: <Widget>[
              const CardHeader(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<CardCubit>().loadCard(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.pageMargin,
                      vertical: AppDimensions.spacingLg,
                    ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const StudentPhysicalCard(),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          key: const ValueKey<String>(
                            CardKeys.tapQrNfcButton,
                          ),
                          label: CardStrings.tapQrNfc,
                          icon: Icons.qr_code_2,
                          compact: true,
                          expanded: true,
                          onPressed: () => context.push(AppRoutes.pinVerify),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Expanded(
                        child: AppButton(
                          key: const ValueKey<String>(
                            CardKeys.showCodeButton,
                          ),
                          label: CardStrings.showCode,
                          icon: Icons.qr_code,
                          compact: true,
                          expanded: true,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _openCodeDialog(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  const Text(
                    CardStrings.manageTitle,
                    style: AppTextStyles.titleLg,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  CardManagementCard(
                    onChangePin: () => context.push(AppRoutes.pinChange),
                    onEditProfile: () => context.push(AppRoutes.cardProfile),
                    onEditPhoto: () => context.push(AppRoutes.cardPhoto),
                  ),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: showBottomNav
          ? AppBottomNav(
              currentIndex: 1,
              items: const <AppBottomNavItem>[
                AppBottomNavItem(
                  label: CardStrings.navHome,
                  icon: Icons.home,
                ),
                AppBottomNavItem(
                  label: CardStrings.navCard,
                  icon: Icons.credit_card,
                ),
                AppBottomNavItem(
                  label: CardStrings.navStudy,
                  icon: Icons.calendar_today,
                ),
                AppBottomNavItem(
                  label: CardStrings.navWallet,
                  icon: Icons.account_balance_wallet,
                ),
              ],
              onDestinationSelected: (index) {
                switch (index) {
                  case 0:
                    context.go(AppRoutes.dashboard);
                  case 2:
                    context.go(AppRoutes.study);
                  case 3:
                    context.go(AppRoutes.wallet);
                  default:
                    break;
                }
              },
            )
          : null,
        ),
      ),
    );
  }

  void _openCodeDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: AppColors.onBackground.withValues(alpha: 0.5),
      builder: (context) => const CardCodeDialog(),
    );
  }
}
