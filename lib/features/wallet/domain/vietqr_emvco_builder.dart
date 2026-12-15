import 'dart:convert';

import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';

/// Builds NAPAS 247 / VietQR EMVCo QRR payloads with CRC16-CCITT checksum.
abstract final class VietQrEmvCoBuilder {
  static String buildFromOrder(TopUpOrderEntity order) {
    if (order.bankBin.trim().isEmpty || order.accountNumber.trim().isEmpty) {
      return order.qrPayload;
    }
    return build(
      bankBin: order.bankBin.trim(),
      accountNumber: order.accountNumber.trim(),
      amount: order.amount,
      transferContent: order.transferContent.trim(),
    );
  }

  static String build({
    required String bankBin,
    required String accountNumber,
    required int amount,
    required String transferContent,
  }) {
    final beneficiary = _tlv('00', bankBin) + _tlv('01', accountNumber);
    final napasAccountInfo =
        _tlv('00', 'A000000727') +
        _tlv('01', beneficiary) +
        _tlv('02', 'QRIBFTTA');

    final buffer = StringBuffer()
      ..write(_tlv('00', '01'))
      ..write(_tlv('01', amount > 0 ? '12' : '11'))
      ..write(_tlv('38', napasAccountInfo))
      ..write(_tlv('52', '0000'))
      ..write(_tlv('53', '704'));

    if (amount > 0) {
      buffer.write(_tlv('54', amount.toString()));
    }

    buffer.write(_tlv('58', 'VN'));

    if (transferContent.isNotEmpty) {
      buffer.write(_tlv('62', _tlv('08', transferContent)));
    }

    final payloadWithoutCrc = '${buffer}6304';
    final crc = crc16Ccitt(payloadWithoutCrc);
    return '$payloadWithoutCrc$crc';
  }

  static String _tlv(String tag, String value) {
    final byteLen = utf8.encode(value).length;
    final len = byteLen.toString().padLeft(2, '0');
    return '$tag$len$value';
  }

  /// Computes CRC16-CCITT (False): poly 0x1021, init 0xFFFF, no final XOR.
  static String crc16Ccitt(String input) {
    final bytes = utf8.encode(input);
    var crc = 0xFFFF;
    for (final byte in bytes) {
      crc ^= (byte & 0xFF) << 8;
      for (var bit = 0; bit < 8; bit++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
