import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/campus_links_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/dashboard_info_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/gpa_summary_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/wallet_summary_card.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({this.showBottomNav = true, super.key});

  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return BlocScope<DashboardCubit>(
      child: _DashboardView(showBottomNav: showBottomNav),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.showBottomNav});

  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          const DashboardHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<DashboardCubit>().refresh(),
              child: const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.spacingLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    WalletSummaryCard(),
                    SizedBox(height: AppDimensions.spacingXl),
                    _StudySection(),
                    SizedBox(height: AppDimensions.spacingXl),
                    Text(
                      DashboardStrings.campusTitle,
                      style: AppTextStyles.titleLg,
                    ),
                    SizedBox(height: AppDimensions.spacingMd),
                    CampusLinksCard(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: showBottomNav
          ? AppBottomNav(
              key: const ValueKey<String>(DashboardKeys.navBar),
              currentIndex: 0,
              items: const <AppBottomNavItem>[
                AppBottomNavItem(
                  label: DashboardStrings.navHome,
                  icon: Icons.home,
                ),
                AppBottomNavItem(
                  label: DashboardStrings.navCard,
                  icon: Icons.credit_card,
                ),
                AppBottomNavItem(
                  label: DashboardStrings.navStudy,
                  icon: Icons.calendar_today,
                ),
                AppBottomNavItem(
                  label: DashboardStrings.navWallet,
                  icon: Icons.account_balance_wallet,
                ),
              ],
              onDestinationSelected: (index) {
                switch (index) {
                  case 1:
                    context.go(AppRoutes.card);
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
    );
  }
}

class _StudySection extends StatelessWidget {
  const _StudySection();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DashboardCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(
              child: Text(
                DashboardStrings.studyTitle,
                style: AppTextStyles.titleLg,
              ),
            ),
            TextButton(
              key: const ValueKey<String>(DashboardKeys.viewAllLink),
              onPressed: () => context.go(AppRoutes.study),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onPrimaryContainer,
                textStyle: AppTextStyles.labelLg,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(DashboardStrings.viewAll),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        GpaSummaryCard(
          gpaText: state.gpaText,
          creditsText: state.creditsText,
          onTap: () => context.push(AppRoutes.grades),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        DashboardInfoCard(
          eyebrow: DashboardStrings.nextClassEyebrow,
          eyebrowColor: AppColors.onPrimaryContainer,
          time: state.nextClassTime,
          title: state.nextClassTitle,
          meta: state.nextClassMeta,
          onTap: () => context.go(AppRoutes.study),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        DashboardInfoCard(
          eyebrow: DashboardStrings.nextExamEyebrow,
          eyebrowColor: AppColors.warning,
          time: state.nextExamTime,
          title: state.nextExamTitle,
          meta: state.nextExamMeta,
          onTap: () => context.go(AppRoutes.study),
        ),
      ],
    );
  }
}
