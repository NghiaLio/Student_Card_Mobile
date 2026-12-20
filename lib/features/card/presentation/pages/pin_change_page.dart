import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/forgot_pin_sheet.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PinChangePage extends StatelessWidget {
  const PinChangePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<CardCubit>(
      child: _PinChangeView(),
    );
  }
}

class _PinChangeView extends StatefulWidget {
  const _PinChangeView();

  @override
  State<_PinChangeView> createState() => _PinChangeViewState();
}

class _PinChangeViewState extends State<_PinChangeView> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    FocusScope.of(context).unfocus();
    final error = await context.read<CardCubit>().changePin(
      currentPin: _currentController.text.trim(),
      newPin: _newController.text.trim(),
      confirmPin: _confirmController.text.trim(),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }
    if (sl.isRegistered<SessionStore>()) {
      sl<SessionStore>().setMustChangePin(value: false);
    }
    showAppSnackBar(context, 'Đổi mã PIN 6 số thành công', isSuccess: true);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mustChangePin =
        context.watch<CardCubit>().state.mustChangePin ||
        (sl.isRegistered<SessionStore>() && sl<SessionStore>().mustChangePin);
    final pinTextStyle = AppTextStyles.monoMd.copyWith(
      letterSpacing: AppDimensions.trackingWide,
    );

    return PopScope(
      canPop: !mustChangePin,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: <Widget>[
              AppScreenHeader(
                key: const ValueKey<String>(CardKeys.pinChangeScreen),
                title: CardStrings.pinChangeTitle,
                onBack: mustChangePin ? null : () => context.pop(),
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
                      if (_errorMessage != null) ...<Widget>[
                        const SizedBox(height: AppDimensions.spacingMd),
                        AppNoticeBanner(
                          icon: Icons.error_outline,
                          tone: AppNoticeTone.error,
                          message: _errorMessage!,
                        ),
                      ],
                      const SizedBox(height: AppDimensions.spacingLg),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            AppTextField(
                              key: const ValueKey<String>(
                                CardKeys.pinChangeCurrentInput,
                              ),
                              type: AppTextFieldType.pin,
                              label: CardStrings.pinChangeCurrentLabel,
                              hintText: CardStrings.pinCurrentHint,
                              icon: Icons.lock_outline,
                              controller: _currentController,
                              maxLength: CardStrings.pinDigitCount,
                              style: pinTextStyle,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) =>
                                  setState(() => _errorMessage = null),
                            ),
                            const SizedBox(height: AppDimensions.spacingLg),
                            AppTextField(
                              key: const ValueKey<String>(
                                CardKeys.pinChangeNewInput,
                              ),
                              type: AppTextFieldType.pin,
                              label: CardStrings.pinChangeNewLabel,
                              hintText: CardStrings.pinNewHint,
                              controller: _newController,
                              maxLength: CardStrings.pinDigitCount,
                              style: pinTextStyle,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) =>
                                  setState(() => _errorMessage = null),
                            ),
                            const SizedBox(height: AppDimensions.spacingLg),
                            AppTextField(
                              key: const ValueKey<String>(
                                CardKeys.pinChangeConfirmInput,
                              ),
                              type: AppTextFieldType.pin,
                              label: CardStrings.pinChangeConfirmLabel,
                              hintText: CardStrings.pinConfirmHint,
                              icon: Icons.verified_user_outlined,
                              controller: _confirmController,
                              maxLength: CardStrings.pinDigitCount,
                              style: pinTextStyle,
                              onChanged: (_) =>
                                  setState(() => _errorMessage = null),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(
                                top: AppDimensions.spacingMd,
                              ),
                              child: Divider(
                                height: AppDimensions.outlineWidth,
                              ),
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
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => showForgotPinSheet(
                                  context,
                                  initialIdentifier:
                                      context.read<CardCubit>().state.studentId,
                                ),
                                child: const Text('Quên mã PIN hiện tại?'),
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
        ),
        bottomNavigationBar: AppBottomBar(
          child: AppButton(
            key: const ValueKey<String>(CardKeys.pinChangeSubmitButton),
            label: CardStrings.pinChangeSubmit,
            expanded: true,
            onPressedAsync: _onSubmit,
          ),
        ),
      ),
    );
  }
}
