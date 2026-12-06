import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

import 'package:student_card_mobile/shared/components/app_icon_button.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';

class AppScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppScreenHeader({
    required this.title,
    this.subtitle,
    this.onBack,
    this.backIcon = Icons.arrow_back,
    this.backTooltip,
    this.trailing,
    this.centerTitle = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final IconData backIcon;
  final String? backTooltip;
  final Widget? trailing;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(
    AppDimensions.appBarHeight + AppDimensions.spacingLg,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.outlineVariant,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingLg,
          ),
          child: Row(
            children: <Widget>[
              if (onBack != null) ...<Widget>[
                AppIconButton(
                  icon: backIcon,
                  onPressed: onBack!,
                  tooltip: backTooltip ?? AppStrings.back,
                ),
                const SizedBox(width: AppDimensions.spacingMd),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: centerTitle
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppTextStyles.titleLg),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
