import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_segmented_tab_item.dart';

class AppSegmentedTab<T> extends StatelessWidget {
  const AppSegmentedTab({
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.labelTextStyle,
    super.key,
  });

  final List<AppSegmentedTabItem<T>> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final TextStyle? labelTextStyle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: AppColors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXs),
        child: Row(
          children: <Widget>[
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _SegmentButton<T>(
                  key: items[i].key,
                  item: items[i],
                  selected: i == selectedIndex,
                  labelTextStyle: labelTextStyle,
                  onTap: () => onChanged(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.item,
    required this.selected,
    required this.onTap,
    this.labelTextStyle,
    super.key,
  });

  final AppSegmentedTabItem<T> item;
  final bool selected;
  final TextStyle? labelTextStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        child: AnimatedContainer(
          duration: AppDimensions.motionStateChange,
          curve: AppDimensions.motionEaseOut,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            border: selected
                ? Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.6),
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (item.icon != null) ...<Widget>[
                Icon(
                  item.icon,
                  size: AppDimensions.iconSizeSm,
                  color: selected
                      ? AppColors.onSurface
                      : AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppDimensions.spacingXs),
              ],
              Flexible(
                child: Text(
                  item.label,
                  overflow: TextOverflow.ellipsis,
                  style: (labelTextStyle ?? AppTextStyles.labelLg).copyWith(
                    color: selected
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
