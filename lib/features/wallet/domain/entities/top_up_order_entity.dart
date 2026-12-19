import 'package:equatable/equatable.dart';
import 'package:student_card_mobile/core/utils/json_value_parser.dart';

class TopUpOrderEntity extends Equatable {
  const TopUpOrderEntity({
    required this.txCode,
    required this.amount,
    required this.status,
    required this.expiresInSeconds,
    required this.qrPayload,
    required this.bankName,
    required this.bankBin,
    required this.accountNumber,
    required this.accountHolder,
    required this.transferContent,
    this.method = 'vietqr',
    this.cardSerial = '',
    this.studentCode = '',
    this.holderName = '',
    this.depositCode = '',
    this.actualAmount,
  });

  factory TopUpOrderEntity.fromJson(Map<String, dynamic> json) {
    final bankRaw = json['bank_transfer'];
    final bank = bankRaw is Map
        ? Map<String, dynamic>.from(bankRaw)
        : const <String, dynamic>{};

    final qrPayload = JsonValueParser.asString(json['qr_payload']);
    final parts = qrPayload.split('|');
    final pipeBin = parts.length >= 2 && parts[0] == 'VIETQR' ? parts[1] : '';
    final pipeAcc = parts.length >= 3 && parts[0] == 'VIETQR' ? parts[2] : '';
    final pipeAmt = parts.length >= 4 && parts[0] == 'VIETQR'
        ? int.tryParse(parts[3])
        : null;
    final pipeContent = parts.length >= 5 && parts[0] == 'VIETQR'
        ? parts[4]
        : '';

    return TopUpOrderEntity(
      txCode: JsonValueParser.asString(json['tx_code']),
      amount: JsonValueParser.asInt(json['amount']) ?? pipeAmt ?? 0,
      status: JsonValueParser.asString(
        json['status'],
        defaultValue: 'PENDING',
      ),
      expiresInSeconds:
          JsonValueParser.asInt(json['expires_in_seconds']) ?? 899,
      qrPayload: qrPayload,
      bankName: JsonValueParser.asString(bank['bank_name']),
      bankBin: JsonValueParser.asString(
        bank['bank_bin'],
        defaultValue: pipeBin,
      ),
      accountNumber: JsonValueParser.asString(
        bank['account_number'],
        defaultValue: pipeAcc,
      ),
      accountHolder: JsonValueParser.asString(bank['account_holder']),
      transferContent: JsonValueParser.asString(
        bank['transfer_content'],
        defaultValue: pipeContent,
      ),
      method: JsonValueParser.asString(
        json['method'],
        defaultValue: qrPayload.startsWith('SC_TOPUP|') ? 'counter' : 'vietqr',
      ),
      cardSerial: JsonValueParser.asString(json['card_serial']),
      studentCode: JsonValueParser.asString(json['student_code']),
      holderName: JsonValueParser.asString(json['holder_name']),
      depositCode: JsonValueParser.asString(json['deposit_code']),
      actualAmount: JsonValueParser.asInt(json['actual_amount']),
    );
  }

  final String txCode;
  final int amount;
  final String status;
  final int expiresInSeconds;
  final String qrPayload;
  final String bankName;
  final String bankBin;
  final String accountNumber;
  final String accountHolder;
  final String transferContent;
  final String method;
  final String cardSerial;
  final String studentCode;
  final String holderName;
  final String depositCode;
  final int? actualAmount;

  TopUpOrderEntity copyWith({
    String? txCode,
    int? amount,
    String? status,
    int? expiresInSeconds,
    String? qrPayload,
    String? bankName,
    String? bankBin,
    String? accountNumber,
    String? accountHolder,
    String? transferContent,
    String? method,
    String? cardSerial,
    String? studentCode,
    String? holderName,
    String? depositCode,
    int? actualAmount,
  }) {
    return TopUpOrderEntity(
      txCode: txCode ?? this.txCode,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      expiresInSeconds: expiresInSeconds ?? this.expiresInSeconds,
      qrPayload: qrPayload ?? this.qrPayload,
      bankName: bankName ?? this.bankName,
      bankBin: bankBin ?? this.bankBin,
      accountNumber: accountNumber ?? this.accountNumber,
      accountHolder: accountHolder ?? this.accountHolder,
      transferContent: transferContent ?? this.transferContent,
      method: method ?? this.method,
      cardSerial: cardSerial ?? this.cardSerial,
      studentCode: studentCode ?? this.studentCode,
      holderName: holderName ?? this.holderName,
      depositCode: depositCode ?? this.depositCode,
      actualAmount: actualAmount ?? this.actualAmount,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    txCode,
    amount,
    status,
    expiresInSeconds,
    qrPayload,
    bankName,
    bankBin,
    accountNumber,
    accountHolder,
    transferContent,
    method,
    cardSerial,
    studentCode,
    holderName,
    depositCode,
    actualAmount,
  ];
}
