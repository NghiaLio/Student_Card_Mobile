import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

void main() {
  test('BR-WALLET-001 · validates top-up limits outside the page', () {
    expect(
      WalletCubit.validateTopUpAmount(9999),
      WalletStrings.topUpMinAmountError,
    );
    expect(WalletCubit.validateTopUpAmount(10000), isNull);
    expect(WalletCubit.validateTopUpAmount(5000000), isNull);
    expect(
      WalletCubit.validateTopUpAmount(5000001),
      WalletStrings.topUpMaxAmountError,
    );
  });
}
