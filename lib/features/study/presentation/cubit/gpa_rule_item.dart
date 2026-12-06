import 'package:equatable/equatable.dart';

class GpaRuleItem extends Equatable {
  const GpaRuleItem({
    required this.minScore,
    required this.letter,
    required this.scale4,
    required this.pass,
  });

  factory GpaRuleItem.fromJson(Map<String, dynamic> json) {
    return GpaRuleItem(
      minScore: (json['min_score'] as num?)?.toDouble() ?? 0,
      letter: (json['letter'] ?? '').toString(),
      scale4: ((json['gpa_point'] ?? json['scale_4']) as num?)?.toDouble() ?? 0,
      pass: (json['is_passing'] ?? json['pass']) == true,
    );
  }

  final double minScore;
  final String letter;
  final double scale4;
  final bool pass;

  String get fromLabel => minScore.toStringAsFixed(1);
  String get scale4Label => scale4.toStringAsFixed(1);
  String get resultLabel => pass ? 'Đạt' : 'Rớt';

  @override
  List<Object?> get props => <Object?>[minScore, letter, scale4, pass];
}
