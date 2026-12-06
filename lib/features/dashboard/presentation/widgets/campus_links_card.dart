import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

class CampusLinksCard extends StatelessWidget {
  const CampusLinksCard({super.key});

  Future<void> _openPortal(
    BuildContext context,
    String title,
    String url,
  ) async {
    try {
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        showAppSnackBar(context, 'Đang mở $title ($url)');
      }
    } on Object {
      if (context.mounted) {
        showAppSnackBar(
          context,
          'Không thể mở liên kết $title trên thiết bị này.',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _CampusLinkRow(
            icon: Icons.school,
            title: DashboardStrings.campusAcademicTitle,
            subtitle: DashboardStrings.campusAcademicSubtitle,
            onTap: () => _openPortal(
              context,
              DashboardStrings.campusAcademicTitle,
              'https://portal.school.edu.vn',
            ),
          ),
          const Divider(height: AppDimensions.outlineWidth),
          _CampusLinkRow(
            icon: Icons.local_library,
            title: DashboardStrings.campusLibraryTitle,
            subtitle: DashboardStrings.campusLibrarySubtitle,
            onTap: () => _openPortal(
              context,
              DashboardStrings.campusLibraryTitle,
              'https://library.school.edu.vn',
            ),
          ),
          const Divider(height: AppDimensions.outlineWidth),
          _CampusLinkRow(
            icon: Icons.workspace_premium,
            title: DashboardStrings.campusScholarshipTitle,
            subtitle: DashboardStrings.campusScholarshipSubtitle,
            onTap: () => _openPortal(
              context,
              DashboardStrings.campusScholarshipTitle,
              'https://ctsv.school.edu.vn',
            ),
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
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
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
