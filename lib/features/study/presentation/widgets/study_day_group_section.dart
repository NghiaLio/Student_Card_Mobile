import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

class StudyDayGroupSection extends StatelessWidget {
  const StudyDayGroupSection({
    required this.title,
    required this.count,
    required this.slots,
    super.key,
  });

  final String title;
  final String count;
  final List<Widget> slots;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(title, style: AppTextStyles.labelLg)),
            Text(
              count,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        for (final slot in slots)
          Padding(
            padding: const EdgeInsets.only(
              bottom: AppDimensions.spacingSm,
            ),
            child: slot,
          ),
      ],
    );
  }
}
