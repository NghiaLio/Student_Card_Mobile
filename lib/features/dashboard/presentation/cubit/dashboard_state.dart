import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/dashboard/domain/entities/campus_link_entity.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';

class DashboardState extends Equatable {
  const DashboardState({
    this.studentName = DashboardStrings.headerName,
    this.studentId = 'SV20260001',
    this.className = 'KTPM2026',
    this.email = 'a@school.edu.vn',
    this.hasPhoto = true,
    this.photoPath,
    this.photoBytes,
    this.balance = 475000,
    this.hideBalance = false,
    this.txCounterLabel = DashboardStrings.chipCounterValue,
    this.gpaText = DashboardStrings.gpaValue,
    this.creditsText = DashboardStrings.creditsValue,
    this.nextClassTime = DashboardStrings.nextClassTime,
    this.nextClassTitle = DashboardStrings.nextClassTitle,
    this.nextClassMeta = DashboardStrings.nextClassMeta,
    this.nextExamTime = DashboardStrings.nextExamTime,
    this.nextExamTitle = DashboardStrings.nextExamTitle,
    this.nextExamMeta = DashboardStrings.nextExamMeta,
    this.campusLinks = CampusLinkEntity.defaults,
  });

  const DashboardState.empty()
    : studentName = '',
      studentId = '',
      className = '',
      email = '',
      hasPhoto = false,
      photoPath = null,
      photoBytes = null,
      balance = 0,
      hideBalance = false,
      txCounterLabel = '—',
      gpaText = '—',
      creditsText = '—',
      nextClassTime = '',
      nextClassTitle = '',
      nextClassMeta = '',
      nextExamTime = '',
      nextExamTitle = '',
      nextExamMeta = '',
      campusLinks = CampusLinkEntity.defaults;

  factory DashboardState.initial() => ApiConfig.useMockApi
      ? const DashboardState()
      : const DashboardState.empty();

  final String studentName;
  final String studentId;
  final String className;
  final String email;
  final bool hasPhoto;
  final String? photoPath;
  final Uint8List? photoBytes;
  final int balance;
  final bool hideBalance;
  final String txCounterLabel;
  final String gpaText;
  final String creditsText;
  final String nextClassTime;
  final String nextClassTitle;
  final String nextClassMeta;
  final String nextExamTime;
  final String nextExamTitle;
  final String nextExamMeta;
  final List<CampusLinkEntity> campusLinks;

  String get studentIdLine => '$studentId · $className';
  String get profileSubtitle => '$studentId · $className · $email';
  String get formattedBalance => hideBalance
      ? DashboardStrings.hiddenBalanceMask
      : AppFormatters.formatVnd(balance);

  @override
  List<Object?> get props => <Object?>[
    studentName,
    studentId,
    className,
    email,
    hasPhoto,
    photoPath,
    photoBytes,
    balance,
    hideBalance,
    txCounterLabel,
    gpaText,
    creditsText,
    nextClassTime,
    nextClassTitle,
    nextClassMeta,
    nextExamTime,
    nextExamTitle,
    nextExamMeta,
    campusLinks,
  ];
}
