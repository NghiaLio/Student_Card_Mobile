import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradeComponentScoresCard extends StatelessWidget {
  const GradeComponentScoresCard({
    required this.components,
    this.onEditComponent,
    super.key,
  });

  final List<GradeComponentItem> components;
  final void Function(int index, GradeComponentItem component)? onEditComponent;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (var index = 0; index < components.length; index++) ...<Widget>[
            if (index > 0) const Divider(height: AppDimensions.outlineWidth),
            _ComponentScoreRow(
              component: components[index],
              onTap: onEditComponent == null
                  ? null
                  : () => onEditComponent!(index, components[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _ComponentScoreRow extends StatelessWidget {
  const _ComponentScoreRow({required this.component, this.onTap});

  final GradeComponentItem component;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(component.name, style: AppTextStyles.labelLg),
                Text(
                  component.weightLabel,
                  style: AppTextStyles.bodySm.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Text(
            component.scoreLabel,
            style: AppTextStyles.monoMd.copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          if (onTap != null) ...<Widget>[
            const SizedBox(width: AppDimensions.spacingXs),
            const Icon(
              Icons.edit_outlined,
              size: AppDimensions.iconSizeSm,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
