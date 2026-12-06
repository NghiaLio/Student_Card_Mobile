import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  bool _obscurePins = true;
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
    final digitFormatters = <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ];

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
                subtitle: CardStrings.pinChangeSubtitle,
                onBack: mustChangePin ? null : () => context.pop(),
                trailing: AppIconButton(
                  icon: _obscurePins
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  tooltip: _obscurePins
                      ? CardStrings.pinShowTooltip
                      : CardStrings.pinHideTooltip,
                  onPressed: () =>
                      setState(() => _obscurePins = !_obscurePins),
                ),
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
                              label: CardStrings.pinChangeCurrentLabel,
                              hintText: CardStrings.pinChangeHint,
                              icon: Icons.lock_outline,
                              controller: _currentController,
                              obscureText: _obscurePins,
                              keyboardType: TextInputType.number,
                              maxLength: CardStrings.pinDigitCount,
                              inputFormatters: digitFormatters,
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
                              label: CardStrings.pinChangeNewLabel,
                              hintText: CardStrings.pinChangeHint,
                              icon: Icons.pin_outlined,
                              controller: _newController,
                              obscureText: _obscurePins,
                              keyboardType: TextInputType.number,
                              maxLength: CardStrings.pinDigitCount,
                              inputFormatters: digitFormatters,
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
                              label: CardStrings.pinChangeConfirmLabel,
                              hintText: CardStrings.pinChangeHint,
                              icon: Icons.verified_user_outlined,
                              controller: _confirmController,
                              obscureText: _obscurePins,
                              keyboardType: TextInputType.number,
                              maxLength: CardStrings.pinDigitCount,
                              inputFormatters: digitFormatters,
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
            onPressed: _onSubmit,
          ),
        ),
      ),
    );
  }
}
