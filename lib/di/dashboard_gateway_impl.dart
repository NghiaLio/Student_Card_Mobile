import 'dart:async';

import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/features/auth/auth_feature.dart';
import 'package:student_card_mobile/features/card/card_feature.dart';
import 'package:student_card_mobile/features/dashboard/dashboard_feature.dart';
import 'package:student_card_mobile/features/study/study_feature.dart';
import 'package:student_card_mobile/features/wallet/wallet_feature.dart';

class DashboardGatewayImpl implements DashboardGateway {
  DashboardGatewayImpl({
    required AuthCubit authCubit,
    required CardCubit cardCubit,
    required WalletCubit walletCubit,
    required StudyCubit studyCubit,
  }) : _authCubit = authCubit,
       _cardCubit = cardCubit,
       _walletCubit = walletCubit,
       _studyCubit = studyCubit;

  final AuthCubit _authCubit;
  final CardCubit _cardCubit;
  final WalletCubit _walletCubit;
  final StudyCubit _studyCubit;

  @override
  DashboardState readSnapshot() {
    final cardState = _cardCubit.state;
    final walletState = _walletCubit.state;
    final studyState = _studyCubit.state;
    final nextClass = studyState.classSchedules.isNotEmpty
        ? studyState.classSchedules.first
        : null;
    final nextExam = studyState.examSchedules.isNotEmpty
        ? studyState.examSchedules.first
        : null;

    return DashboardState(
      studentName: cardState.studentName.isNotEmpty
          ? cardState.studentName
          : (ApiConfig.useMockApi
                ? DashboardStrings.headerName
                : (_authCubit.state.resolvedStudentId ?? 'Sinh viên')),
      studentId: cardState.studentId.isNotEmpty
          ? cardState.studentId
          : (_authCubit.state.resolvedStudentId ?? ''),
      className: cardState.className,
      email: cardState.email,
      hasPhoto: cardState.hasPhoto,
      photoPath: cardState.photoPath,
      photoBase64: cardState.photoBase64,
      balance: walletState.balance,
      hideBalance: walletState.hideBalance,
      txCounterLabel: cardState.txCounterLabel,
      gpaText: studyState.formattedGpa4,
      creditsText: '· ${studyState.formattedCredits} tín chỉ',
      nextClassTime: nextClass?.timeRange ??
          (ApiConfig.useMockApi ? DashboardStrings.nextClassTime : '--:--'),
      nextClassTitle: nextClass?.subjectName ??
          (ApiConfig.useMockApi
              ? DashboardStrings.nextClassTitle
              : 'Chưa có lịch học sắp tới'),
      nextClassMeta: nextClass != null
          ? '${DashboardStrings.nextClassTodayPrefix}${nextClass.room} · ${nextClass.extraInfo}'
          : (ApiConfig.useMockApi
                ? DashboardStrings.nextClassMeta
                : 'Thêm lịch hoặc dùng AI Import để cập nhật'),
      nextExamTime: nextExam != null
          ? '${nextExam.date.day.toString().padLeft(2, '0')}/${nextExam.date.month.toString().padLeft(2, '0')} · ${nextExam.startTime}'
          : (ApiConfig.useMockApi ? DashboardStrings.nextExamTime : '--/--'),
      nextExamTitle: nextExam?.subjectName ??
          (ApiConfig.useMockApi
              ? DashboardStrings.nextExamTitle
              : 'Chưa có lịch thi sắp tới'),
      nextExamMeta: nextExam != null
          ? '${nextExam.room} · ${nextExam.extraInfo}'
          : (ApiConfig.useMockApi
                ? DashboardStrings.nextExamMeta
                : 'Lịch thi mới sẽ hiển thị tại đây'),
    );
  }

  @override
  Stream<DashboardState> watchSnapshots() {
    late StreamController<DashboardState> controller;
    final subs = <StreamSubscription<Object?>>[];

    void emitSnapshot(Object? _) {
      if (!controller.isClosed) {
        controller.add(readSnapshot());
      }
    }

    controller = StreamController<DashboardState>(
      onListen: () {
        subs
          ..add(_cardCubit.stream.listen(emitSnapshot))
          ..add(_walletCubit.stream.listen(emitSnapshot))
          ..add(_studyCubit.stream.listen(emitSnapshot))
          ..add(_authCubit.stream.listen(emitSnapshot));
      },
      onCancel: () async {
        for (final sub in subs) {
          await sub.cancel();
        }
        subs.clear();
      },
    );
    return controller.stream;
  }

  @override
  void toggleHideBalance() => _walletCubit.toggleHideBalance();

  @override
  Future<void> refresh({bool skipDelay = false}) async {
    await Future.wait(<Future<void>>[
      _cardCubit.loadCard(),
      _walletCubit.refresh(skipDelay: skipDelay),
      _studyCubit.refresh(skipDelay: skipDelay),
    ]);
  }

  @override
  void logout() => _authCubit.logout();

  @override
  Future<void> showCodeDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.onBackground.withValues(alpha: 0.5),
      builder: (_) => const CardCodeDialog(),
    );
  }
}
