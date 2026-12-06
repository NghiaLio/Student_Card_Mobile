import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardPhotoPinCard extends StatelessWidget {
  const CardPhotoPinCard({
    required this.controller,
    required this.errorText,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(CardStrings.photoPinTitle, style: AppTextStyles.labelLg),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(CardKeys.photoPinInput),
            type: AppTextFieldType.pin,
            controller: controller,
            hintText: CardStrings.pinCurrentHint,
            semanticLabel: CardStrings.photoPinSemanticLabel,
            errorText: errorText,
            maxLength: CardStrings.pinDigitCount,
            helperText: CardStrings.photoPinNote,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
