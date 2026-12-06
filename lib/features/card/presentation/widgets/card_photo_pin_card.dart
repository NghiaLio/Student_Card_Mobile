import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardPhotoPinCard extends StatelessWidget {
  const CardPhotoPinCard({
    required this.controller,
    required this.obscure,
    required this.errorText,
    required this.onToggleObscure,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final bool obscure;
  final String? errorText;
  final VoidCallback onToggleObscure;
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
            controller: controller,
            hintText: CardStrings.pinChangeHint,
            semanticLabel: CardStrings.photoPinSemanticLabel,
            keyboardType: TextInputType.number,
            obscureText: obscure,
            errorText: errorText,
            style: AppTextStyles.monoMd,
            maxLength: CardStrings.pinDigitCount,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: onChanged,
            suffix: IconButton(
              onPressed: onToggleObscure,
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: AppDimensions.iconSize,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          const Text(CardStrings.photoPinNote, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}
