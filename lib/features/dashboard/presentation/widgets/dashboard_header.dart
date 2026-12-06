import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/base64_image_helper.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  Future<void> _openProfileSheet(
    BuildContext context,
    DashboardState state,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(state.studentName, style: AppTextStyles.titleLg),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                state.profileSubtitle,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AppButton(
                label: DashboardStrings.profileCardAction,
                icon: Icons.badge_outlined,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.cardProfile);
                },
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              AppButton(
                label: DashboardStrings.logoutAction,
                icon: Icons.logout,
                variant: AppButtonVariant.destructive,
                expanded: true,
                onPressed: () async {
                  Navigator.of(sheetContext).pop();
                  final ok = await showAppConfirmDialog(
                    context: context,
                    title: DashboardStrings.logoutConfirmTitle,
                    message: DashboardStrings.logoutConfirmMessage,
                    confirmLabel: DashboardStrings.logoutAction,
                    destructive: true,
                  );
                  if (ok && context.mounted) {
                    context.read<DashboardCubit>().logout();
                    context.go(AppRoutes.login);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showAppConfirmDialog(
      context: context,
      title: DashboardStrings.logoutConfirmTitle,
      message: DashboardStrings.logoutConfirmMessage,
      confirmLabel: DashboardStrings.logoutAction,
      destructive: true,
    );
    if (ok && context.mounted) {
      context.read<DashboardCubit>().logout();
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DashboardCubit>().state;
    final memoryBytes = state.hasPhoto
        ? Base64ImageHelper.tryDecode(state.photoBase64)
        : null;
    final photoFile = state.photoPath != null ? File(state.photoPath!) : null;
    final hasFile =
        memoryBytes == null &&
        state.hasPhoto &&
        photoFile != null &&
        photoFile.existsSync();

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingLg,
          ),
          child: Row(
            children: <Widget>[
              InkWell(
                onTap: () => _openProfileSheet(context, state),
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                child: Container(
                  width: AppDimensions.avatarSize,
                  height: AppDimensions.avatarSize,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: memoryBytes != null
                      ? Image.memory(memoryBytes, fit: BoxFit.cover)
                      : (hasFile
                          ? Image.file(photoFile, fit: BoxFit.cover)
                          : const Icon(
                              Icons.person,
                              size: AppDimensions.iconSize,
                              color: AppColors.onSurfaceContainer,
                            )),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(state.studentName, style: AppTextStyles.titleLg),
                    Text(
                      state.studentIdLine,
                      style: AppTextStyles.monoSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AppIconButton(
                key: const ValueKey<String>(DashboardKeys.quickQrButton),
                icon: Icons.qr_code_scanner,
                tooltip: DashboardStrings.quickQrTooltip,
                onPressed: () =>
                    context.read<DashboardCubit>().showCodeDialog(context),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              AppIconButton(
                key: const ValueKey<String>(DashboardKeys.logoutButton),
                icon: Icons.logout,
                tooltip: DashboardStrings.logoutAction,
                onPressed: () => _confirmLogout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
