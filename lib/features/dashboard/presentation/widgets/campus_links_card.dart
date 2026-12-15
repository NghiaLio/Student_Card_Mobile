import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/dashboard/domain/entities/campus_link_entity.dart';
import 'package:student_card_mobile/shared/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

class CampusLinksCard extends StatelessWidget {
  const CampusLinksCard({
    this.links = CampusLinkEntity.defaults,
    super.key,
  });

  final List<CampusLinkEntity> links;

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

  IconData _iconForCategory(String category) {
    return switch (category.toUpperCase()) {
      'LIBRARY' => Icons.local_library,
      'SCHOLARSHIP' => Icons.workspace_premium,
      'NEWS' => Icons.campaign,
      'SUPPORT' => Icons.support_agent,
      _ => Icons.school,
    };
  }

  @override
  Widget build(BuildContext context) {
    final items = links.isNotEmpty ? links : CampusLinkEntity.defaults;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (final (int idx, CampusLinkEntity item) in items.indexed) ...<Widget>[
            if (idx > 0) const Divider(height: AppDimensions.outlineWidth),
            _CampusLinkRow(
              icon: _iconForCategory(item.category),
              title: item.title,
              subtitle: item.subtitle,
              onTap: () => _openPortal(context, item.title, item.url),
            ),
          ],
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
