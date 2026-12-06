class PinVerifyOutcome {
  const PinVerifyOutcome({
    required this.verified,
    this.remainingAttempts,
    this.lockMinutes,
    this.mustChangePin = false,
    this.errorCode,
    this.errorMessage,
  });

  final bool verified;
  final int? remainingAttempts;
  final int? lockMinutes;
  final bool mustChangePin;
  final String? errorCode;
  final String? errorMessage;
}
