import 'package:equatable/equatable.dart';

class GradeComponentItem extends Equatable {
  const GradeComponentItem({
    required this.name,
    required this.weightPercent,
    required this.score,
  });

  final String name;
  final int weightPercent;
  final double score;

  String get weightLabel => 'Trọng số: $weightPercent%';
  String get scoreLabel => score.toStringAsFixed(1);

  GradeComponentItem copyWith({
    String? name,
    int? weightPercent,
    double? score,
  }) {
    return GradeComponentItem(
      name: name ?? this.name,
      weightPercent: weightPercent ?? this.weightPercent,
      score: score ?? this.score,
    );
  }

  @override
  List<Object?> get props => <Object?>[name, weightPercent, score];
}
