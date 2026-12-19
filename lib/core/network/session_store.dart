import 'package:flutter/foundation.dart';

class SessionStore extends ChangeNotifier {
  static const Duration defaultCardPinSessionTtl = Duration(minutes: 5);

  String? studentId;
  String? cardId;
  String? walletId;
  String? accessToken;
  String? refreshToken;
  bool mustChangePin = false;

  String? _pinSessionCardId;
  String? _pinSessionPin;
  DateTime? _pinSessionExpiresAt;

  bool get hasSession =>
      (studentId?.isNotEmpty ?? false) && (accessToken?.isNotEmpty ?? false);

  void saveCardPinSession({
    required String cardId,
    required String pin,
    Duration ttl = defaultCardPinSessionTtl,
    DateTime? now,
  }) {
    final cleanCardId = cardId.trim();
    final cleanPin = pin.trim();
    if (cleanCardId.isEmpty || cleanPin.isEmpty) return;
    _pinSessionCardId = cleanCardId;
    _pinSessionPin = cleanPin;
    _pinSessionExpiresAt = (now ?? DateTime.now()).add(ttl);
    notifyListeners();
  }

  String? getValidCardPinSession(String cardId, {DateTime? now}) {
    final cleanCardId = cardId.trim();
    if (cleanCardId.isEmpty ||
        _pinSessionCardId != cleanCardId ||
        _pinSessionPin == null ||
        _pinSessionExpiresAt == null) {
      return null;
    }
    final current = now ?? DateTime.now();
    if (!current.isBefore(_pinSessionExpiresAt!)) {
      clearCardPinSession();
      return null;
    }
    return _pinSessionPin;
  }

  Duration? getCardPinSessionRemaining(String cardId, {DateTime? now}) {
    if (getValidCardPinSession(cardId, now: now) == null ||
        _pinSessionExpiresAt == null) {
      return null;
    }
    final remaining = _pinSessionExpiresAt!.difference(now ?? DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void clearCardPinSession() {
    if (_pinSessionCardId == null &&
        _pinSessionPin == null &&
        _pinSessionExpiresAt == null) {
      return;
    }
    _pinSessionCardId = null;
    _pinSessionPin = null;
    _pinSessionExpiresAt = null;
    notifyListeners();
  }

  void saveFromLogin({
    required String studentId,
    required String cardId,
    required String walletId,
    String? accessToken,
    String? refreshToken,
    bool mustChangePin = false,
  }) {
    this.studentId = studentId;
    this.cardId = cardId;
    this.walletId = walletId;
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    this.mustChangePin = mustChangePin;
    notifyListeners();
  }

  void setMustChangePin({required bool value}) {
    if (mustChangePin == value) return;
    mustChangePin = value;
    notifyListeners();
  }

  void updateTokens({
    required String accessToken,
    String? refreshToken,
  }) {
    this.accessToken = accessToken;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      this.refreshToken = refreshToken;
    }
    notifyListeners();
  }

  void clear() {
    studentId = null;
    cardId = null;
    walletId = null;
    accessToken = null;
    refreshToken = null;
    mustChangePin = false;
    _pinSessionCardId = null;
    _pinSessionPin = null;
    _pinSessionExpiresAt = null;
    notifyListeners();
  }
}
