import 'package:equatable/equatable.dart';

class GpaRuleItem extends Equatable {
  const GpaRuleItem({
    required this.minScore,
    required this.letter,
    required this.scale4,
    required this.pass,
  });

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
