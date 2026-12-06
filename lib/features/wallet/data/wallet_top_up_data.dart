typedef TopUpPreset = ({int value, String label});

abstract final class WalletTopUpData {
  static const int currentBalance = 475000;

  static const List<TopUpPreset> presets = <TopUpPreset>[
    (value: 100000, label: '100k'),
    (value: 200000, label: '200k'),
    (value: 500000, label: '500k'),
    (value: 1000000, label: '1.000k'),
  ];

  static const int initialPresetIndex = 1;
  static const int initialMethodIndex = 0;

  static String formatVnd(int amount) {
    return amount
        .toString()
        .replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        );
  }
}
