import 'package:student_card_mobile/features/study/strings/study_strings.dart';

typedef AgendaItemRecord = ({
  String start,
  String end,
  String title,
  String meta,
  bool highlight,
});

typedef AgendaDayRecord = ({
  String title,
  String count,
  List<AgendaItemRecord> items,
});

abstract final class StudyAgendaData {
  static const int monthDays = 31;
  static const int leadingOffset = 1;
  static const int defaultSelectedDay = 5;
  static const Set<int> classDays = <int>{2, 3, 5, 6, 7, 9, 10};
  static const Set<int> examDays = <int>{12, 16};

  static const Map<int, AgendaDayRecord> byDay = <int, AgendaDayRecord>{
    5: (
      title: StudyStrings.day5Title,
      count: StudyStrings.day5Count,
      items: <AgendaItemRecord>[
        (
          start: StudyStrings.slot1Start,
          end: StudyStrings.slot1End,
          title: StudyStrings.slot1Title,
          meta: StudyStrings.slot1Meta,
          highlight: true,
        ),
        (
          start: StudyStrings.slot2Start,
          end: StudyStrings.slot2End,
          title: StudyStrings.slot2Title,
          meta: StudyStrings.slot2Meta,
          highlight: false,
        ),
      ],
    ),
    6: (
      title: StudyStrings.day6Title,
      count: StudyStrings.day6Count,
      items: <AgendaItemRecord>[
        (
          start: StudyStrings.slot3Start,
          end: StudyStrings.slot3End,
          title: StudyStrings.slot3Title,
          meta: StudyStrings.day6Meta,
          highlight: false,
        ),
      ],
    ),
    12: (
      title: StudyStrings.day12Title,
      count: StudyStrings.examCount,
      items: <AgendaItemRecord>[
        (
          start: StudyStrings.exam1Start,
          end: StudyStrings.exam1End,
          title: StudyStrings.day12ExamTitle,
          meta: StudyStrings.day12ExamMeta,
          highlight: true,
        ),
      ],
    ),
    16: (
      title: StudyStrings.day16Title,
      count: StudyStrings.examCount,
      items: <AgendaItemRecord>[
        (
          start: StudyStrings.exam2Start,
          end: StudyStrings.exam2End,
          title: StudyStrings.day16ExamTitle,
          meta: StudyStrings.day16ExamMeta,
          highlight: true,
        ),
      ],
    ),
  };
}
