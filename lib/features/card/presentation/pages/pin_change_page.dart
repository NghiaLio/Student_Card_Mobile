import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PinChangePage extends StatefulWidget {
  const PinChangePage({super.key});

  @override
  State<PinChangePage> createState() => _PinChangePageState();
}

class _PinChangePageState extends State<PinChangePage> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    // TODO(student-card-team): call POST /api/cards/{cardId}/change-pin
    // with validation (6 digits, no weak PINs, differs from current PIN).
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(CardKeys.pinChangeScreen),
            title: CardStrings.pinChangeTitle,
            subtitle: CardStrings.pinChangeSubtitle,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const AppNoticeBanner(
                    icon: Icons.info,
                    message: CardStrings.pinChangeNotice,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        AppTextField(
                          key: const ValueKey<String>(
                            CardKeys.pinChangeCurrentInput,
                          ),
                          label: CardStrings.pinChangeCurrentLabel,
                          controller: _currentController,
                          hintText: CardStrings.pinChangeHint,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          style: AppTextStyles.monoMd,
                          maxLength: CardStrings.pinLength.length,
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        AppTextField(
                          key: const ValueKey<String>(
                            CardKeys.pinChangeNewInput,
                          ),
                          label: CardStrings.pinChangeNewLabel,
                          controller: _newController,
                          hintText: CardStrings.pinChangeHint,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          style: AppTextStyles.monoMd,
                          maxLength: CardStrings.pinLength.length,
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        AppTextField(
                          key: const ValueKey<String>(
                            CardKeys.pinChangeConfirmInput,
                          ),
                          label: CardStrings.pinChangeConfirmLabel,
                          controller: _confirmController,
                          hintText: CardStrings.pinChangeHint,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          style: AppTextStyles.monoMd,
                          maxLength: CardStrings.pinLength.length,
                        ),
                        const Padding(
                          padding: EdgeInsets.only(
                            top: AppDimensions.spacingSm,
                          ),
                          child: Divider(height: AppDimensions.outlineWidth),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(
                            top: AppDimensions.spacingSm,
                          ),
                          child: Text(
                            CardStrings.pinChangeRules,
                            style: AppTextStyles.bodySm,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.outlineVariant),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingMd,
          ),
          child: AppButton(
            key: const ValueKey<String>(CardKeys.pinChangeSubmitButton),
            label: CardStrings.pinChangeSubmit,
            expanded: true,
            onPressed: _onSubmit,
          ),
        ),
      ),
    );
  }
}
