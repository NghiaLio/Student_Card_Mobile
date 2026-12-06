import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/campus_links_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/dashboard_info_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/gpa_summary_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/wallet_summary_card.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: const Column(
        children: <Widget>[
          DashboardHeader(),
          Expanded(
            child: SingleChildScrollView(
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
        ],
      ),
      bottomNavigationBar: AppBottomNav(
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
      ),
    );
  }
}

class _StudySection extends StatelessWidget {
  const _StudySection();

  @override
  Widget build(BuildContext context) {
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
              onPressed: () {},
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
          onTap: () => context.push(AppRoutes.grades),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        const DashboardInfoCard(
          eyebrow: DashboardStrings.nextClassEyebrow,
          eyebrowColor: AppColors.onPrimaryContainer,
          time: DashboardStrings.nextClassTime,
          title: DashboardStrings.nextClassTitle,
          meta: DashboardStrings.nextClassMeta,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        const DashboardInfoCard(
          eyebrow: DashboardStrings.nextExamEyebrow,
          eyebrowColor: AppColors.warning,
          time: DashboardStrings.nextExamTime,
          title: DashboardStrings.nextExamTitle,
          meta: DashboardStrings.nextExamMeta,
        ),
      ],
    );
  }
}
