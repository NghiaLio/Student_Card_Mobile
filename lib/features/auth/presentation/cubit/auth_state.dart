import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/core/config/api_config.dart';

class AuthState extends Equatable {
  const AuthState({
    this.studentId = 'sv20260001@school.edu.vn',
    this.resolvedStudentId,
    this.studentName,
    this.cardId,
    this.walletId,
    this.accessToken,
    this.refreshToken,
    this.mustChangePin = false,
    this.rememberDevice = true,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
  });

  factory AuthState.initial() => ApiConfig.useMockApi
      ? const AuthState()
      : const AuthState(studentId: '');

  final String studentId;
  final String? resolvedStudentId;
  final String? studentName;
  final String? cardId;
  final String? walletId;
  final String? accessToken;
  final String? refreshToken;
  final bool mustChangePin;
  final bool rememberDevice;
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;

  AuthState copyWith({
    String? studentId,
    String? resolvedStudentId,
    String? studentName,
    String? cardId,
    String? walletId,
    String? accessToken,
    String? refreshToken,
    bool? mustChangePin,
    bool? rememberDevice,
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    bool clearError = false,
    bool clearSession = false,
  }) {
    return AuthState(
      studentId: studentId ?? this.studentId,
      resolvedStudentId: clearSession
          ? null
          : (resolvedStudentId ?? this.resolvedStudentId),
      studentName: clearSession ? null : (studentName ?? this.studentName),
      cardId: clearSession ? null : (cardId ?? this.cardId),
      walletId: clearSession ? null : (walletId ?? this.walletId),
      accessToken: clearSession ? null : (accessToken ?? this.accessToken),
      refreshToken: clearSession ? null : (refreshToken ?? this.refreshToken),
      mustChangePin: !clearSession && (mustChangePin ?? this.mustChangePin),
      rememberDevice: rememberDevice ?? this.rememberDevice,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    studentId,
    resolvedStudentId,
    studentName,
    cardId,
    walletId,
    accessToken,
    refreshToken,
    mustChangePin,
    rememberDevice,
    isLoading,
    isAuthenticated,
    errorMessage,
  ];
}
