import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class CardProfilePage extends StatefulWidget {
  const CardProfilePage({super.key});

  @override
  State<CardProfilePage> createState() => _CardProfilePageState();
}

class _CardProfilePageState extends State<CardProfilePage> {
  late final TextEditingController _emailController = TextEditingController(
    text: CardStrings.profileEmailValue,
  );
  late final TextEditingController _classController = TextEditingController(
    text: CardStrings.profileClassValue,
  );
  late final TextEditingController _majorController = TextEditingController(
    text: CardStrings.profileMajorValue,
  );
  final TextEditingController _pinController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _classController.dispose();
    _majorController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.pop();
  }

  void _onSave() {
    // TODO(student-card-team): call PUT /api/cards/{cardId}/profile with
    // email, class, major and the 6-digit PIN.
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(CardKeys.profileScreen),
            title: CardStrings.editProfileTitle,
            subtitle: CardStrings.profileSubtitle,
            onBack: _onCancel,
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
                  _ProfileFieldsCard(
                    emailController: _emailController,
                    classController: _classController,
                    majorController: _majorController,
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  _PinConfirmCard(pinController: _pinController),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingMd,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(CardKeys.profileCancelButton),
                  label: CardStrings.profileCancel,
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressed: _onCancel,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>(CardKeys.profileSaveButton),
                  label: CardStrings.profileSave,
                  expanded: true,
                  onPressed: _onSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileFieldsCard extends StatelessWidget {
  const _ProfileFieldsCard({
    required this.emailController,
    required this.classController,
    required this.majorController,
  });

  final TextEditingController emailController;
  final TextEditingController classController;
  final TextEditingController majorController;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      CardStrings.cardName,
                      style: AppTextStyles.labelLg,
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      CardStrings.profileFixedMeta,
                      style: AppTextStyles.monoMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                CardStrings.profileFixedLabel,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const Divider(height: AppDimensions.spacingLg * 2),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profileEmailInput),
            label: CardStrings.profileEmailLabel,
            controller: emailController,
            hintText: CardStrings.profileEmailHint,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profileClassInput),
            label: CardStrings.profileClassLabel,
            controller: classController,
            hintText: CardStrings.profileClassHint,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profileMajorInput),
            label: CardStrings.profileMajorLabel,
            controller: majorController,
          ),
        ],
      ),
    );
  }
}

class _PinConfirmCard extends StatelessWidget {
  const _PinConfirmCard({required this.pinController});

  final TextEditingController pinController;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            CardStrings.photoPinTitle,
            style: AppTextStyles.labelLg,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(CardKeys.profilePinInput),
            hintText: CardStrings.pinChangeHint,
            semanticLabel: CardStrings.photoPinSemanticLabel,
            controller: pinController,
            keyboardType: TextInputType.number,
            obscureText: true,
            style: AppTextStyles.monoMd,
            maxLength: CardStrings.pinLength.length,
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          const Text(
            CardStrings.profilePinNote,
            style: AppTextStyles.bodySm,
          ),
        ],
      ),
    );
  }
}
