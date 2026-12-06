import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/features/card/domain/prepared_card_photo.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

void main() {
  test('BR-CARD-001 · prepares photo payload outside widgets', () {
    final bytes = Uint8List.fromList(<int>[1, 2, 3]);
    final photo = PreparedCardPhoto.fromBytes(path: 'photo.jpg', bytes: bytes);

    expect(photo.path, 'photo.jpg');
    expect(photo.bytes, bytes);
    expect(photo.base64, 'AQID');
    expect(photo.sizeKb, 1);
  });

  test(
    'BR-CARD-002 · CardState clears decoded bytes with the photo payload',
    () {
      final state = const CardState().copyWith(photoBase64: 'aGVsbG8=');
      expect(state.photoBytes, Uint8List.fromList('hello'.codeUnits));

      final cleared = state.copyWith(clearPhotoBase64: true);
      expect(cleared.photoBytes, isNull);
    },
  );
}
