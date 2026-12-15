import 'package:flutter_test/flutter_test.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';
import 'package:student_card_mobile/features/wallet/domain/vietqr_emvco_builder.dart';

void main() {
  group('VietQrEmvCoBuilder & TopUpOrderEntity', () {
    test('computes standard CRC16-CCITT (123456789 -> 29B1)', () {
      expect(VietQrEmvCoBuilder.crc16Ccitt('123456789'), '29B1');
    });

    test('builds valid NAPAS VietQR EMVCo string with NAPVI content', () {
      final qr = VietQrEmvCoBuilder.build(
        bankBin: '970422',
        accountNumber: '001122334455',
        amount: 150000,
        transferContent: 'NAPVI TXFSJJHX8F',
      );
      expect(qr, startsWith('00020101021238'));
      expect(qr, contains('A000000727'));
      expect(qr, contains('970422'));
      expect(qr, contains('001122334455'));
      expect(qr, contains('5303704'));
      expect(qr, contains('5406150000'));
      expect(qr, contains('5802VN'));
      expect(qr, contains('NAPVI TXFSJJHX8F'));
      final payloadWithoutCrc = qr.substring(0, qr.length - 4);
      final crc = qr.substring(qr.length - 4);
      expect(crc, VietQrEmvCoBuilder.crc16Ccitt(payloadWithoutCrc));
    });

    test('parses TopUpOrderEntity from bank_transfer map and pipe fallback', () {
      final fromMap = TopUpOrderEntity.fromJson(const <String, dynamic>{
        'tx_code': 'TOPUP-261210-20FF4D',
        'amount': 150000,
        'status': 'PENDING',
        'expires_in_seconds': 899,
        'qr_payload': 'VIETQR|970422|001122334455|150000|NAPVI TXFSJJHX8F|V1',
        'bank_transfer': <String, dynamic>{
          'bank_name': 'MBBank',
          'bank_bin': '970422',
          'account_number': '001122334455',
          'account_holder': 'TRUONG DH CONG NGHE',
          'transfer_content': 'NAPVI TXFSJJHX8F',
        },
      });
      expect(fromMap.txCode, 'TOPUP-261210-20FF4D');
      expect(fromMap.bankBin, '970422');
      expect(fromMap.transferContent, 'NAPVI TXFSJJHX8F');
      expect(
        VietQrEmvCoBuilder.buildFromOrder(fromMap),
        contains('NAPVI TXFSJJHX8F'),
      );

      final fromPipeFallback = TopUpOrderEntity.fromJson(const <String, dynamic>{
        'tx_code': 'TOPUP-FALLBACK',
        'qr_payload': 'VIETQR|970422|001122334455|50000|NAPVI TXABCD1234|V1',
      });
      expect(fromPipeFallback.amount, 50000);
      expect(fromPipeFallback.bankBin, '970422');
      expect(fromPipeFallback.accountNumber, '001122334455');
      expect(fromPipeFallback.transferContent, 'NAPVI TXABCD1234');
    });
  });
}
