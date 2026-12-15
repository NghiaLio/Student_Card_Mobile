import 'package:flutter_test/flutter_test.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/dashboard/domain/entities/campus_link_entity.dart';
import 'package:student_card_mobile/features/study/domain/entities/ai_import_preview_entity.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_tx_dto.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

void main() {
  group('Phase 3 DTO & Entity Contracts', () {
    test('WalletTxDto parses PG entry_type CREDIT and DEBIT accurately', () {
      final credit = WalletTxDto.fromJson(<String, dynamic>{
        'id': 'pg-entry-10',
        'ledger_transaction_id': 'pg-tx-5',
        'entry_type': 'CREDIT',
        'amount': 150000,
        'created_at': '2026-12-10T21:31:24+07:00',
      });
      expect(credit.isCredit, isTrue);
      expect(credit.amount, 150000);
      expect(credit.title, WalletStrings.txDefaultCreditTitle);
      expect(credit.orderId, 'pg-tx-5');

      final debit = WalletTxDto.fromJson(<String, dynamic>{
        'id': 'pg-entry-11',
        'ledger_transaction_id': 'pg-tx-6',
        'entry_type': 'DEBIT',
        'amount': 25000,
        'created_at': '2026-12-10T21:35:00+07:00',
      });
      expect(debit.isCredit, isFalse);
      expect(debit.amount, 25000);
      expect(debit.title, WalletStrings.txDefaultDebitTitle);
    });

    test('CardDto extracts nested profile.card_serial (tag 0x08)', () {
      final dto = CardDto.fromJson(<String, dynamic>{
        'id': 'card-1',
        'profile': <String, dynamic>{
          'student_code': 'SV20260001',
          'full_name': 'Nguyễn Văn An',
          'card_serial': '2612054981920001',
        },
      });
      expect(dto.serial, '2612054981920001');
    });

    test('AiImportPreviewEntity maps schedule preview rows', () {
      final preview = AiImportPreviewEntity.fromSchedulePreviewJson(
        const <String, dynamic>{
          'parser_used': 'AI',
          'rows': <Map<String, dynamic>>[
            <String, dynamic>{
              'course_code': 'IT4500',
              'course_name': 'Trí tuệ nhân tạo',
              'day_of_week': 5,
              'start_time': '09:30',
              'end_time': '11:30',
              'room': 'B304',
            },
          ],
        },
      );
      expect(preview.parserUsed, 'AI');
      expect(preview.displayRows, hasLength(1));
      expect(preview.displayRows.first.name, 'IT4500 · Trí tuệ nhân tạo');
      expect(preview.displayRows.first.meta, 'Thứ 5 · 09:30 – 11:30 · B304');
    });

    test('CampusLinkEntity parses backend campus link payload', () {
      final link = CampusLinkEntity.fromJson(const <String, dynamic>{
        'id': 'link-1',
        'title': 'LMS Trường',
        'subtitle': 'Học trực tuyến',
        'category': 'ACADEMIC',
        'url': 'https://lms.school.edu.vn',
      });
      expect(link.title, 'LMS Trường');
      expect(link.url, 'https://lms.school.edu.vn');
      expect(link.category, 'ACADEMIC');
    });
  });
}
