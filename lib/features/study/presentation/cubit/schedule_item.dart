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
    this.endDate,
    this.credits = 3,
    this.repeatWeekly = false,
    this.highlight = false,
    this.periodBadge,
  });

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    final startTime = (json['start_time'] ?? '').toString();
    final rawEndTime = (json['end_time'] ?? '').toString();
    final durationMin = (json['duration_min'] as num?)?.toInt();
    final endTime = rawEndTime.isNotEmpty
        ? rawEndTime
        : _deriveEndTime(startTime, durationMin);
    final rawDate =
        (json['exam_date'] ?? json['date'] ?? json['start_date'] ?? '')
            .toString();
    final rawEndDate = (json['end_date'] ?? '').toString().trim();
    final parsedEndDate =
        rawEndDate.isNotEmpty ? DateTime.tryParse(rawEndDate) : null;
    final seat = (json['seat_number'] ?? '').toString().trim();
    final examType = (json['exam_type'] ?? '').toString().trim();
    final extra =
        (json['extra_info'] ??
                json['lecturer'] ??
                (seat.isNotEmpty
                    ? (examType.isEmpty ? 'SBD $seat' : 'SBD $seat · $examType')
                    : json['note']) ??
                '')
            .toString();
    return ScheduleItem(
      id: (json['id'] ?? '').toString(),
      date: DateTime.tryParse(rawDate) ?? DateTime.now(),
      endDate: parsedEndDate,
      startTime: startTime,
      endTime: endTime,
      subjectName: (json['course_name'] ?? json['subject_name'] ?? '')
          .toString(),
      courseCode: (json['course_code'] ?? '').toString(),
      classGroup: (json['class_group'] ?? json['semester'] ?? '').toString(),
      room: (json['room'] ?? '').toString(),
      extraInfo: extra,
      isExam: json['is_exam'] == true || json['exam_date'] != null,
      credits: (json['credits'] as num?)?.toInt() ?? 3,
      repeatWeekly: json['repeat_weekly'] == true || json['day_of_week'] != null,
      highlight: json['highlight'] == true,
      periodBadge: json['period_badge']?.toString(),
    );
  }

  static String _deriveEndTime(String startTime, int? durationMin) {
    if (durationMin == null || durationMin <= 0) return '';
    final parts = startTime.split(':');
    if (parts.length != 2) return '';
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return '';
    final total = h * 60 + m + durationMin;
    final endH = ((total ~/ 60) % 24).toString().padLeft(2, '0');
    final endM = (total % 60).toString().padLeft(2, '0');
    return '$endH:$endM';
  }

  final String id;
  final DateTime date;
  final DateTime? endDate;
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

  bool occursOn(DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    final start = DateTime(date.year, date.month, date.day);
    if (isExam || !repeatWeekly || endDate == null) {
      return target == start;
    }
    final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
    if (target.isBefore(start) || target.isAfter(end)) {
      return false;
    }
    return target.weekday == start.weekday;
  }

  String get metaLine => isExam
      ? '$room · $extraInfo'
      : '$room · $extraInfo · $credits tín chỉ';

  ScheduleItem copyWith({
    String? id,
    DateTime? date,
    DateTime? endDate,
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
      endDate: endDate ?? this.endDate,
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
    endDate,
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
