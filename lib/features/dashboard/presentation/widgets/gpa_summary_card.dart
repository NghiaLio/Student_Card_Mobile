import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GpaSummaryCard extends StatelessWidget {
  const GpaSummaryCard({
    this.gpaText = DashboardStrings.gpaValue,
    this.creditsText = DashboardStrings.creditsValue,
    this.onTap,
    super.key,
  });

  final String gpaText;
  final String creditsText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: const ValueKey<String>(DashboardKeys.gpaCard),
      onTap: onTap ?? () {},
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  DashboardStrings.gpaLabel,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      gpaText,
                      style: AppTextStyles.headlineLg.copyWith(
                        fontFamily: AppFonts.monoFallback,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Flexible(
                      child: Text(
                        creditsText,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                  ],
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
    );
  }
}
