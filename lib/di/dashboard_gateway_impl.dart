import 'dart:async';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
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
    ApiClient? apiClient,
    ApiEndpoints? endpoints,
  }) : _authCubit = authCubit,
       _cardCubit = cardCubit,
       _walletCubit = walletCubit,
       _studyCubit = studyCubit,
       _apiClient = apiClient,
       _endpoints = endpoints;

  final AuthCubit _authCubit;
  final CardCubit _cardCubit;
  final WalletCubit _walletCubit;
  final StudyCubit _studyCubit;
  final ApiClient? _apiClient;
  final ApiEndpoints? _endpoints;
  List<CampusLinkEntity> _campusLinks = CampusLinkEntity.defaults;
  final StreamController<void> _localRefreshSignal =
      StreamController<void>.broadcast();

  @override
  DashboardState readSnapshot() {
    final cardState = _cardCubit.state;
    final authState = _authCubit.state;
    final authStudentName = authState.studentName?.trim() ?? '';
    final cardStudentName = cardState.studentName.trim();
    final walletState = _walletCubit.state;
    final studyState = _studyCubit.state;
    final nextClass = studyState.classSchedules.isNotEmpty
        ? studyState.classSchedules.first
        : null;
    final nextExam = studyState.examSchedules.isNotEmpty
        ? studyState.examSchedules.first
        : null;

    return DashboardState(
      studentName: authStudentName.isNotEmpty
          ? authStudentName
          : (cardStudentName.isNotEmpty
                ? cardStudentName
                : (ApiConfig.useMockApi
                      ? DashboardStrings.headerName
                      : 'Sinh viên')),
      studentId: cardState.studentId.isNotEmpty
          ? cardState.studentId
          : (authState.resolvedStudentId ?? ''),
      className: cardState.className,
      email: cardState.email,
      hasPhoto: cardState.hasPhoto,
      photoPath: cardState.photoPath,
      photoBytes: cardState.photoBytes,
      balance: walletState.balance,
      hideBalance: walletState.hideBalance,
      txCounterLabel: cardState.txCounterLabel,
      gpaText: studyState.formattedGpa4,
      creditsText: '· ${studyState.formattedCredits} tín chỉ',
      nextClassTime:
          nextClass?.timeRange ??
          (ApiConfig.useMockApi ? DashboardStrings.nextClassTime : '--:--'),
      nextClassTitle:
          nextClass?.subjectName ??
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
      nextExamTitle:
          nextExam?.subjectName ??
          (ApiConfig.useMockApi
              ? DashboardStrings.nextExamTitle
              : 'Chưa có lịch thi sắp tới'),
      nextExamMeta: nextExam != null
          ? '${nextExam.room} · ${nextExam.extraInfo}'
          : (ApiConfig.useMockApi
                ? DashboardStrings.nextExamMeta
                : 'Lịch thi mới sẽ hiển thị tại đây'),
      campusLinks: _campusLinks,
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
          ..add(_authCubit.stream.listen(emitSnapshot))
          ..add(_localRefreshSignal.stream.listen(emitSnapshot));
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
      _loadCampusLinks(),
    ]);
  }

  Future<void> _loadCampusLinks() async {
    if (ApiConfig.useMockApi || _apiClient == null || _endpoints == null) {
      return;
    }
    try {
      final raw = await _apiClient.getList(_endpoints.campusLinks);
      final parsed = raw
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (e) => CampusLinkEntity.fromJson(Map<String, dynamic>.from(e)),
          )
          .where((link) => link.title.isNotEmpty && link.url.isNotEmpty)
          .toList();
      if (parsed.isNotEmpty) {
        _campusLinks = parsed;
        if (!_localRefreshSignal.isClosed) {
          _localRefreshSignal.add(null);
        }
      }
    } on Object catch (_) {}
  }

  @override
  void logout() => _authCubit.logout();
}
