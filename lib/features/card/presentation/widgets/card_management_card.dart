import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardManagementCard extends StatelessWidget {
  const CardManagementCard({
    this.onChangePin,
    this.onEditProfile,
    this.onForgotPin,
    super.key,
  });

  final VoidCallback? onChangePin;
  final VoidCallback? onEditProfile;
  final VoidCallback? onForgotPin;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _ManagementRow(
            key: const ValueKey<String>(CardKeys.changePinRow),
            icon: Icons.pin,
            title: CardStrings.changePinTitle,
            subtitle: CardStrings.changePinSubtitle,
            onTap: onChangePin,
          ),
          const Divider(height: AppDimensions.outlineWidth),
          _ManagementRow(
            key: const ValueKey<String>(CardKeys.editProfileRow),
            icon: Icons.badge_outlined,
            title: CardStrings.editProfileTitle,
            subtitle: CardStrings.editProfileSubtitle,
            onTap: onEditProfile,
          ),
          if (onForgotPin != null) ...<Widget>[
            const Divider(height: AppDimensions.outlineWidth),
            _ManagementRow(
              icon: Icons.lock_reset,
              title: 'Quên mã PIN thẻ',
              subtitle: 'Gửi yêu cầu Admin cấp mã PIN tạm qua email',
              onTap: onForgotPin,
            ),
          ],
        ],
      ),
    );
  }
}

class _ManagementRow extends StatelessWidget {
  const _ManagementRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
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
              Icons.chevron_right,
              size: AppDimensions.iconSize,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
