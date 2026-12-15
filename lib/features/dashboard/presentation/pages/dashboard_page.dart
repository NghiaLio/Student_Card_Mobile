import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/domain/entities/campus_link_entity.dart';
import 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/campus_links_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/dashboard_info_card.dart';
import 'package:student_card_mobile/features/dashboard/presentation/widgets/gpa_summary_card.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<DashboardCubit>(
      child: _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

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
                    _StudySection(),
                    SizedBox(height: AppDimensions.spacingXl),
                    Text(
                      DashboardStrings.campusTitle,
                      style: AppTextStyles.titleLg,
                    ),
                    SizedBox(height: AppDimensions.spacingMd),
                    _CampusLinksSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CampusLinksSection extends StatelessWidget {
  const _CampusLinksSection();

  @override
  Widget build(BuildContext context) {
    final links = context.select<DashboardCubit, List<CampusLinkEntity>>(
      (cubit) => cubit.state.campusLinks,
    );
    return CampusLinksCard(links: links);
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
            AppButton(
              key: const ValueKey<String>(DashboardKeys.viewAllLink),
              label: DashboardStrings.viewAll,
              variant: AppButtonVariant.text,
              compact: true,
              onPressed: () => context.go(AppRoutes.study),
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
