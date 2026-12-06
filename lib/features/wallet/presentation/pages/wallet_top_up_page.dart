import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_top_up_data.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletTopUpPage extends StatefulWidget {
  const WalletTopUpPage({super.key});

  @override
  State<WalletTopUpPage> createState() => _WalletTopUpPageState();
}

class _WalletTopUpPageState extends State<WalletTopUpPage> {
  late final TextEditingController _amountController = TextEditingController(
    text: WalletStrings.topUpAmountInitial,
  );
  int _selectedPresetIndex = WalletTopUpData.initialPresetIndex;
  int _selectedMethodIndex = WalletTopUpData.initialMethodIndex;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int get _parsedAmount {
    final digits = _amountController.text.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  void _onAmountChanged(String value) {
    final amount = int.tryParse(value.replaceAll(RegExp('[^0-9]'), ''));
    setState(() {
      final match = WalletTopUpData.presets.indexWhere(
        (preset) => preset.value == amount,
      );
      _selectedPresetIndex = match;
    });
  }

  void _onPresetSelected(int index) {
    setState(() {
      _selectedPresetIndex = index;
      _amountController.text = WalletTopUpData.formatVnd(
        WalletTopUpData.presets[index].value,
      );
    });
  }

  void _onCancel() {
    context.pop();
  }

  void _onContinue() {
    if (_selectedMethodIndex == 0) {
      // TODO(student-card-team): call POST /api/wallet/top-ups with the
      // amount before opening the VietQR confirmation screen.
      context.push(AppRoutes.walletVietQr);
      return;
    }
    // TODO(student-card-team): call POST /api/wallet/top-ups with the amount
    // and funding method, then open the e-wallet / counter confirmation flow.
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final balanceAfter =
        WalletTopUpData.currentBalance + _parsedAmount;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(WalletKeys.topUpScreen),
            title: WalletStrings.topUpTitle,
            subtitle: WalletStrings.topUpCurrentBalance,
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
                  _AmountCard(
                    controller: _amountController,
                    selectedPresetIndex: _selectedPresetIndex,
                    onAmountChanged: _onAmountChanged,
                    onPresetSelected: _onPresetSelected,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _FundingSourceCard(
                    selectedMethodIndex: _selectedMethodIndex,
                    onMethodSelected: (index) =>
                        setState(() => _selectedMethodIndex = index),
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _TopUpSummaryCard(balanceAfter: balanceAfter),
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
                  onPressed: _onContinue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({
    required this.controller,
    required this.selectedPresetIndex,
    required this.onAmountChanged,
    required this.onPresetSelected,
  });

  final TextEditingController controller;
  final int selectedPresetIndex;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<int> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  WalletStrings.topUpAmountTitle,
                  style: AppTextStyles.labelLg,
                ),
              ),
              Text(
                WalletStrings.topUpMinAmount,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          TextField(
            key: const ValueKey<String>(WalletKeys.topUpAmountInput),
            controller: controller,
            keyboardType: TextInputType.number,
            onChanged: onAmountChanged,
            style: AppTextStyles.displayLgMobile.copyWith(
              fontFamily: AppFonts.monoFallback,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              suffixText: WalletStrings.topUpUnit,
              suffixStyle: AppTextStyles.titleLg.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              filled: true,
              fillColor: AppColors.surfaceContainer,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Semantics(
            container: true,
            label: WalletStrings.topUpPresetsSemanticLabel,
            child: Row(
              children: <Widget>[
                for (final (int index, preset) in WalletTopUpData.presets
                    .indexed) ...<Widget>[
                  Expanded(
                    child: _PresetChip(
                      key: ValueKey<String>(
                        '${WalletKeys.topUpPresetButton}${preset.value}',
                      ),
                      label: preset.label,
                      selected: index == selectedPresetIndex,
                      onTap: () => onPresetSelected(index),
                    ),
                  ),
                  if (index < WalletTopUpData.presets.length - 1)
                    const SizedBox(width: AppDimensions.spacingXs),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? AppColors.primaryContainer
            : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.outlineVariant,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.spacingSm,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSm.copyWith(
                fontFamily: AppFonts.monoFallback,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                color: selected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FundingSourceCard extends StatelessWidget {
  const _FundingSourceCard({
    required this.selectedMethodIndex,
    required this.onMethodSelected,
  });

  final int selectedMethodIndex;
  final ValueChanged<int> onMethodSelected;

  static const List<({String title, String subtitle, IconData icon})> methods =
      <({String title, String subtitle, IconData icon})>[
        (
          title: WalletStrings.topUpMethodVietqrTitle,
          subtitle: WalletStrings.topUpMethodVietqrSubtitle,
          icon: Icons.qr_code_2,
        ),
        (
          title: WalletStrings.topUpMethodEwalletTitle,
          subtitle: WalletStrings.topUpMethodEwalletSubtitle,
          icon: Icons.account_balance_wallet,
        ),
        (
          title: WalletStrings.topUpMethodCounterTitle,
          subtitle: WalletStrings.topUpMethodCounterSubtitle,
          icon: Icons.storefront,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text(
          WalletStrings.topUpSourceTitle,
          style: AppTextStyles.titleLg,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        AppCard(
          padding: EdgeInsets.zero,
          child: RadioGroup<int>(
            groupValue: selectedMethodIndex,
            onChanged: (value) {
              if (value != null) onMethodSelected(value);
            },
            child: Column(
              children: <Widget>[
                for (final (int index, method) in methods.indexed) ...<Widget>[
                  if (index > 0)
                    const Divider(height: AppDimensions.outlineWidth),
                  _FundingMethodRow(
                    key: ValueKey<String>(
                      '${WalletKeys.topUpMethodRadio}$index',
                    ),
                    method: method,
                    methodIndex: index,
                    selectedMethodIndex: selectedMethodIndex,
                    onTap: () => onMethodSelected(index),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FundingMethodRow extends StatelessWidget {
  const _FundingMethodRow({
    required this.method,
    required this.methodIndex,
    required this.selectedMethodIndex,
    required this.onTap,
    super.key,
  });

  final ({String title, String subtitle, IconData icon}) method;
  final int methodIndex;
  final int selectedMethodIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = methodIndex == selectedMethodIndex;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryContainer
                    : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Icon(
                method.icon,
                size: AppDimensions.iconSizeLg,
                color: selected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(method.title, style: AppTextStyles.labelLg),
                  Text(
                    method.subtitle,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Radio<int>(value: methodIndex),
          ],
        ),
      ),
    );
  }
}

class _TopUpSummaryCard extends StatelessWidget {
  const _TopUpSummaryCard({required this.balanceAfter});

  final int balanceAfter;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  WalletStrings.topUpFeeLabel,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                WalletStrings.topUpFeeValue,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const Divider(height: AppDimensions.spacingLg),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  WalletStrings.topUpBalanceAfterLabel,
                  style: AppTextStyles.labelLg,
                ),
              ),
              Text(
                '${WalletTopUpData.formatVnd(balanceAfter)} ${WalletStrings.topUpUnit}',
                style: AppTextStyles.monoMd.copyWith(
                  color: AppColors.onPrimaryContainer,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
