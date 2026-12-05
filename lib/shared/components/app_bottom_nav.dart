import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_bottom_nav_item.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.items,
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppDimensions.pageMargin,
          right: AppDimensions.pageMargin,
          bottom: AppDimensions.spacingMd,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingSm,
              vertical: AppDimensions.spacingSm,
            ),
            child: Row(
              children: <Widget>[
                for (var index = 0; index < items.length; index++)
                  Expanded(
                    child: _BottomNavItemButton(
                      item: items[index],
                      active: index == currentIndex,
                      onTap: () => onDestinationSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItemButton extends StatelessWidget {
  const _BottomNavItemButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final AppBottomNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = active
        ? AppColors.onPrimaryContainer
        : AppColors.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: active ? AppColors.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: active ? AppDimensions.spacingMd : 0,
                  vertical: AppDimensions.spacingXs,
                ),
                child: Icon(
                  item.icon,
                  fill: active ? 1 : 0,
                  size: AppDimensions.iconSize,
                  color: foreground,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXs),
            Text(
              item.label,
              style: AppTextStyles.labelSm.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
