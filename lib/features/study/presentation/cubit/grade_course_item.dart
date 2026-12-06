import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/features/study/data/study_grade_detail_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';

class GradeCourseItem extends Equatable {
  const GradeCourseItem({
    required this.id,
    required this.code,
    required this.name,
    required this.credits,
    required this.score10,
    required this.score4,
    required this.letter,
    required this.includeInGpa,
    required this.components,
    this.source = StudyGradeDetailData.sourceValue,
  });

  factory GradeCourseItem.fromJson(Map<String, dynamic> json) {
    final rawComponents = json['components'];
    final components = rawComponents is List
        ? rawComponents
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (item) => GradeComponentItem.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : const <GradeComponentItem>[];
    final rawScore10 = json['score'] ?? json['score_10'];
    final rawScore4 = json['gpa'] ?? json['score_4'];
    final includeInGpa = json.containsKey('exclude_from_gpa')
        ? json['exclude_from_gpa'] != true
        : json['include_in_gpa'] != false;
    return GradeCourseItem(
      id: (json['id'] ?? '').toString(),
      code: (json['course_code'] ?? json['code'] ?? '').toString(),
      name: (json['course_name'] ?? json['name'] ?? '').toString(),
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      score10: (rawScore10 as num?)?.toDouble() ?? 0,
      score4: (rawScore4 as num?)?.toDouble() ?? 0,
      letter: (json['letter_grade'] ?? json['letter'] ?? '').toString(),
      includeInGpa: includeInGpa,
      components: components,
      source: (json['source'] ?? StudyGradeDetailData.sourceValue).toString(),
    );
  }

  final String id;
  final String code;
  final String name;
  final int credits;
  final double score10;
  final double score4;
  final String letter;
  final bool includeInGpa;
  final List<GradeComponentItem> components;
  final String source;

  bool get pass => letter != 'F';
  String get metaLine => '$credits tín chỉ · Hệ 10: ${score10.toStringAsFixed(1)}';
  String get codeLine => '$code · $credits tín chỉ';
  String get badgeLabel => '$letter · ${pass ? 'Đạt' : 'Rớt'}';
  String get score10Label => score10.toStringAsFixed(1);
  String get score4Label => score4.toStringAsFixed(1);

  GradeCourseItem copyWith({
    String? id,
    String? code,
    String? name,
    int? credits,
    double? score10,
    double? score4,
    String? letter,
    bool? includeInGpa,
    List<GradeComponentItem>? components,
    String? source,
  }) {
    return GradeCourseItem(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      credits: credits ?? this.credits,
      score10: score10 ?? this.score10,
      score4: score4 ?? this.score4,
      letter: letter ?? this.letter,
      includeInGpa: includeInGpa ?? this.includeInGpa,
      components: components ?? this.components,
      source: source ?? this.source,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    code,
    name,
    credits,
    score10,
    score4,
    letter,
    includeInGpa,
    components,
    source,
  ];
}
