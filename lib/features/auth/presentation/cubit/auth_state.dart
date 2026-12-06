import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  const AuthState({
    this.studentId = 'sv20260001@school.edu.vn',
    this.rememberDevice = true,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
  });

  final String studentId;
  final bool rememberDevice;
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;

  AuthState copyWith({
    String? studentId,
    bool? rememberDevice,
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      studentId: studentId ?? this.studentId,
      rememberDevice: rememberDevice ?? this.rememberDevice,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    studentId,
    rememberDevice,
    isLoading,
    isAuthenticated,
    errorMessage,
  ];
}
