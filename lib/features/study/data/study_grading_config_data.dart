typedef ScaleRuleRecord = ({
  String from,
  String letter,
  String scale4,
  String result,
  bool pass,
});

abstract final class StudyGradingConfigData {
  static const List<String> scalePresetOptions = <String>[
    'CUSTOM',
    'BỘ GD&ĐT',
  ];
  static const List<String> scaleOptions = <String>['4.0', '10.0'];
  static const List<String> weightOptions = <String>[
    'Tính theo số tín chỉ (WEIGHTED_BY_CREDITS)',
    'Trung bình cộng các môn',
  ];
  static const List<String> retakeOptions = <String>[
    'Điểm cao nhất',
    'Điểm lần cuối',
  ];
  static const List<String> roundingOptions = <String>[
    '2 chữ số (0.00)',
    '1 chữ số (0.0)',
  ];

  static const List<ScaleRuleRecord> scaleRules = <ScaleRuleRecord>[
    (from: '9.0', letter: 'A+', scale4: '4.0', result: 'Đạt', pass: true),
    (from: '8.5', letter: 'A', scale4: '3.7', result: 'Đạt', pass: true),
    (from: '4.0', letter: 'D', scale4: '1.0', result: 'Đạt', pass: true),
    (from: '0.0', letter: 'F', scale4: '0.0', result: 'Rớt', pass: false),
  ];
}
