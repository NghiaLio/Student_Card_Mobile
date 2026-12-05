import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CampusLinksCard extends StatelessWidget {
  const CampusLinksCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _CampusLinkRow(
            icon: Icons.school,
            title: DashboardStrings.campusAcademicTitle,
            subtitle: DashboardStrings.campusAcademicSubtitle,
          ),
          Divider(height: AppDimensions.outlineWidth),
          _CampusLinkRow(
            icon: Icons.local_library,
            title: DashboardStrings.campusLibraryTitle,
            subtitle: DashboardStrings.campusLibrarySubtitle,
          ),
          Divider(height: AppDimensions.outlineWidth),
          _CampusLinkRow(
            icon: Icons.workspace_premium,
            title: DashboardStrings.campusScholarshipTitle,
            subtitle: DashboardStrings.campusScholarshipSubtitle,
          ),
        ],
      ),
    );
  }
}

class _CampusLinkRow extends StatelessWidget {
  const _CampusLinkRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: AppDimensions.iconSize,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTextStyles.labelLg),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.open_in_new,
              size: AppDimensions.iconSize,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
