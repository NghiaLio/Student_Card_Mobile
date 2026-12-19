import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/network/stomp_ws_client.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/active_top_up_entity.dart';
import 'package:student_card_mobile/features/wallet/domain/repositories/wallet_repository.dart';

/// Coordinates persistent STOMP subscriptions and active top-up recovery
/// across wallet & top-up screens.
class WalletRealtimeController {
  WalletRealtimeController({
    required StompWsClient stompClient,
    required SessionStore sessionStore,
    required WalletRepository repository,
  }) : _stomp = stompClient,
       _sessionStore = sessionStore,
       _repository = repository;

  final StompWsClient _stomp;
  final SessionStore _sessionStore;
  final WalletRepository _repository;
  String? _lastNotifiedTxCode;
  String? _subscribedWalletId;

  bool markNotified(String txCode) {
    final clean = txCode.trim().toUpperCase();
    if (clean.isEmpty) return true;
    if (_lastNotifiedTxCode == clean) return false;
    _lastNotifiedTxCode = clean;
    return true;
  }

  bool _isTopUpCompletionEvent(Map<String, dynamic> payload) {
    final event = (payload['event'] ?? '').toString().toUpperCase();
    if (event == 'TOPUP_COMPLETED') return true;
    final type = (payload['type'] ?? '').toString().toUpperCase();
    final amount = (payload['amount'] as num?)?.toInt() ?? 0;
    return (type == 'DEPOSIT_BANK' || type == 'DEPOSIT_CASH') && amount > 0;
  }

  Future<void> ensureConnected({
    required VoidCallback onWalletUpdated,
    void Function(Map<String, dynamic> payload)? onTopUpCompleted,
  }) async {
    if (ApiConfig.useMockApi) return;
    final walletId = _sessionStore.walletId?.trim() ?? '';
    if (walletId.isEmpty) return;

    final dest = '/topic/wallet/$walletId';
    if (_subscribedWalletId != null && _subscribedWalletId != walletId) {
      _stomp.unsubscribe('/topic/wallet/$_subscribedWalletId');
    }
    _subscribedWalletId = walletId;

    await _stomp.subscribe(
      destination: dest,
      onMessage: (payload) {
        onWalletUpdated();
        if (_isTopUpCompletionEvent(payload)) {
          onTopUpCompleted?.call(payload);
        }
      },
    );
  }

  /// Subscribes [client] to both `/topic/sepay/{txCode}` and `/topic/wallet/{walletId}`
  /// so top-up completion events trigger [onMatched] reliably.
  Future<void> watchTopUpOrder(
    StompWsClient client, {
    required String txCode,
    required VoidCallback onMatched,
  }) async {
    final topic = '/topic/sepay/${txCode.trim().toUpperCase()}';
    await client.subscribe(
      destination: topic,
      onMessage: (payload) {
        final paid = payload['paid'] == true;
        final status = (payload['status'] ?? '').toString().toUpperCase();
        if (paid || status == 'MATCHED' || status == 'COMPLETED') {
          onMatched();
        }
      },
    );
    final walletId = _sessionStore.walletId?.trim() ?? '';
    if (walletId.isNotEmpty) {
      await client.subscribe(
        destination: '/topic/wallet/$walletId',
        onMessage: (payload) {
          if (_isTopUpCompletionEvent(payload)) {
            onMatched();
          }
        },
      );
    }
  }

  Future<void> reconnectIfNeeded() async {
    if (ApiConfig.useMockApi) return;
    await _stomp.reconnectIfNeeded();
  }

  Future<ActiveTopUpEntity?> fetchActiveTopUp() async {
    if (ApiConfig.useMockApi) return null;
    final walletId = _sessionStore.walletId?.trim() ?? '';
    if (walletId.isEmpty) return null;
    final res = await _repository.getActiveTopUp();
    if (!res.isSuccess || res.data == null) return null;
    return ActiveTopUpEntity.fromJson(res.data!);
  }

  void dispose() {
    unawaited(_stomp.disconnect());
  }
}
