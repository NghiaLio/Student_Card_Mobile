import 'package:equatable/equatable.dart';

class ScheduleItem extends Equatable {
  const ScheduleItem({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.subjectName,
    required this.courseCode,
    required this.classGroup,
    required this.room,
    required this.extraInfo,
    required this.isExam,
    this.credits = 3,
    this.repeatWeekly = false,
    this.highlight = false,
    this.periodBadge,
  });

  final String id;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String subjectName;
  final String courseCode;
  final String classGroup;
  final String room;
  final String extraInfo;
  final bool isExam;
  final int credits;
  final bool repeatWeekly;
  final bool highlight;
  final String? periodBadge;

  String get timeRange => '$startTime – $endTime';

  String get metaLine => isExam
      ? '$room · $extraInfo'
      : '$room · $extraInfo · $credits tín chỉ';

  ScheduleItem copyWith({
    String? id,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? subjectName,
    String? courseCode,
    String? classGroup,
    String? room,
    String? extraInfo,
    bool? isExam,
    int? credits,
    bool? repeatWeekly,
    bool? highlight,
    String? periodBadge,
  }) {
    return ScheduleItem(
      id: id ?? this.id,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      subjectName: subjectName ?? this.subjectName,
      courseCode: courseCode ?? this.courseCode,
      classGroup: classGroup ?? this.classGroup,
      room: room ?? this.room,
      extraInfo: extraInfo ?? this.extraInfo,
      isExam: isExam ?? this.isExam,
      credits: credits ?? this.credits,
      repeatWeekly: repeatWeekly ?? this.repeatWeekly,
      highlight: highlight ?? this.highlight,
      periodBadge: periodBadge ?? this.periodBadge,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    date,
    startTime,
    endTime,
    subjectName,
    courseCode,
    classGroup,
    room,
    extraInfo,
    isExam,
    credits,
    repeatWeekly,
    highlight,
    periodBadge,
  ];
}
