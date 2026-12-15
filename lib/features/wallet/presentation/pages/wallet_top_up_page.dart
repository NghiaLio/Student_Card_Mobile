import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_top_up_data.dart';
import 'package:student_card_mobile/features/wallet/domain/top_up_method.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/top_up_amount_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/top_up_funding_source_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/top_up_summary_card.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletTopUpPage extends StatelessWidget {
  const WalletTopUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<WalletCubit>(
      child: _WalletTopUpView(),
    );
  }
}

class _WalletTopUpView extends StatefulWidget {
  const _WalletTopUpView();

  @override
  State<_WalletTopUpView> createState() => _WalletTopUpViewState();
}

class _WalletTopUpViewState extends State<_WalletTopUpView> {
  late final TextEditingController _amountController = TextEditingController(
    text: WalletStrings.topUpAmountInitial,
  );
  int _selectedPresetIndex = WalletTopUpData.initialPresetIndex;
  TopUpMethod _selectedMethod = TopUpMethod.vietQr;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int get _parsedAmount => AppFormatters.parseVnd(_amountController.text);

  String? get _validationError =>
      WalletCubit.validateTopUpAmount(_parsedAmount);

  void _onAmountChanged(String value) {
    final amount = AppFormatters.parseVnd(value);
    setState(() {
      _selectedPresetIndex = WalletTopUpData.presets.indexWhere(
        (preset) => preset.value == amount,
      );
    });
  }

  void _onPresetSelected(int index) {
    HapticFeedback.selectionClick();
    final value = WalletTopUpData.presets[index].value;
    final formatted = AppFormatters.formatVndPlain(value);
    setState(() {
      _selectedPresetIndex = index;
      _amountController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }

  void _onCancel() => context.pop();

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();
    final amount = _parsedAmount;
    if (_validationError != null) return;
    final walletCubit = context.read<WalletCubit>();
    final created = await walletCubit.createTopUp(
      amount: amount,
      method: _selectedMethod.apiKey,
    );
    if (!mounted) return;
    if (!ApiConfig.useMockApi && created == null) {
      showAppSnackBar(
        context,
        walletCubit.state.errorMessage ?? WalletStrings.topUpCreateError,
        isError: true,
      );
      return;
    }

    if (_selectedMethod.requiresQr) {
      await context.push(AppRoutes.walletVietQr, extra: created ?? amount);
      return;
    }

    final methodLabel = _selectedMethod == TopUpMethod.eWallet
        ? 'MoMo / ZaloPay'
        : 'Quầy tài chính';
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: WalletStrings.topUpConfirmTitle,
      message:
          'Nạp ${AppFormatters.formatVnd(amount)} vào ví qua $methodLabel?',
      confirmLabel: WalletStrings.topUpConfirmAction,
    );
    if (!confirmed || !mounted) return;
    final txCode = created?['tx_code']?.toString();
    if (txCode != null && txCode.isNotEmpty) {
      await walletCubit.confirmTopUpOnServer(txCode);
      if (!mounted) return;
    } else {
      walletCubit.completeTopUp(amount: amount, methodLabel: methodLabel);
    }
    showAppSnackBar(
      context,
      'Đã nạp ${AppFormatters.formatVnd(amount)} vào ví',
      isSuccess: true,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final currentBalance = walletState.balance;
    final balanceAfter = walletState.balanceAfterTopUp(_parsedAmount);
    final validationError = _validationError;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: <Widget>[
            AppScreenHeader(
              key: const ValueKey<String>(WalletKeys.topUpScreen),
              title: WalletStrings.topUpTitle,
              subtitle:
                  'Số dư hiện tại: ${AppFormatters.formatVnd(currentBalance)}',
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
                    TopUpAmountCard(
                      controller: _amountController,
                      errorText: validationError,
                      selectedPresetIndex: _selectedPresetIndex,
                      onAmountChanged: _onAmountChanged,
                      onPresetSelected: _onPresetSelected,
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    TopUpFundingSourceCard(
                      selectedMethodIndex: _selectedMethod.index,
                      onMethodSelected: (index) {
                        if (index < 0 || index >= TopUpMethod.values.length) {
                          return;
                        }
                        setState(
                          () => _selectedMethod = TopUpMethod.values[index],
                        );
                      },
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    TopUpSummaryCard(balanceAfter: balanceAfter),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                key: const ValueKey<String>(WalletKeys.topUpCancelButton),
                label: WalletStrings.payCancel,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: _onCancel,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(WalletKeys.topUpContinueButton),
                label: WalletStrings.topUpContinue,
                icon: Icons.add_card,
                expanded: true,
                onPressedAsync: validationError == null ? _onContinue : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
