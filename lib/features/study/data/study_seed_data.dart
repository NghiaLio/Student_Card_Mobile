import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';

abstract final class StudySeedData {
  static List<ScheduleItem> initialSchedules() => <ScheduleItem>[
    ScheduleItem(
      id: 'sch-1',
      date: DateTime(2026, 12, 5),
      startTime: StudyStrings.slot1Start,
      endTime: StudyStrings.slot1End,
      subjectName: StudyStrings.slot1Title,
      courseCode: 'IT4420',
      classGroup: 'KTPM2026-01',
      room: 'Phòng B304',
      extraInfo: 'GV Trần Minh',
      isExam: false,
      highlight: true,
      periodBadge: StudyStrings.slot1Badge,
    ),
    ScheduleItem(
      id: 'sch-2',
      date: DateTime(2026, 12, 5),
      startTime: StudyStrings.slot2Start,
      endTime: StudyStrings.slot2End,
      subjectName: StudyStrings.slot2Title,
      courseCode: 'IT4310',
      classGroup: 'KTPM2026-01',
      room: 'Phòng C102',
      extraInfo: 'GV Lê Hoàng',
      isExam: false,
      periodBadge: StudyStrings.slot2Trailing,
    ),
    ScheduleItem(
      id: 'sch-3',
      date: DateTime(2026, 12, 6),
      startTime: StudyStrings.slot3Start,
      endTime: StudyStrings.slot3End,
      subjectName: StudyStrings.slot3Title,
      courseCode: 'IT4120',
      classGroup: 'KTPM2026-01',
      room: 'Phòng A201',
      extraInfo: 'GV Phạm Lan',
      isExam: false,
      periodBadge: StudyStrings.slot3Trailing,
    ),
    ScheduleItem(
      id: 'sch-4',
      date: DateTime(2026, 12, 9),
      startTime: '09:30',
      endTime: '11:30',
      subjectName: 'Kiến trúc phần mềm',
      courseCode: 'IT4450',
      classGroup: 'KTPM2026-01',
      room: 'Phòng B205',
      extraInfo: 'GV Nguyễn Hải',
      isExam: false,
      periodBadge: 'Sáng',
    ),
    ScheduleItem(
      id: 'exam-1',
      date: DateTime(2026, 12, 12),
      startTime: StudyStrings.exam1Start,
      endTime: StudyStrings.exam1End,
      subjectName: StudyStrings.exam1Title,
      courseCode: 'IT4120',
      classGroup: 'KTPM2026-01',
      room: 'Phòng A201',
      extraInfo: 'Số báo danh: 18 · Thời lượng: 90 phút',
      isExam: true,
      highlight: true,
      periodBadge: StudyStrings.exam1Badge,
    ),
    ScheduleItem(
      id: 'exam-2',
      date: DateTime(2026, 12, 16),
      startTime: StudyStrings.exam2Start,
      endTime: StudyStrings.exam2End,
      subjectName: StudyStrings.exam2Title,
      courseCode: 'IT4420',
      classGroup: 'KTPM2026-01',
      room: 'Phòng Lab B102',
      extraInfo: 'Hình thức: Thực hành',
      isExam: true,
      highlight: true,
      periodBadge: StudyStrings.exam2Trailing,
    ),
  ];

  static const List<GradeCourseItem> initialCourses = <GradeCourseItem>[
    GradeCourseItem(
      id: 'course-1',
      code: 'IT4420',
      name: 'Phát triển ứng dụng di động',
      credits: 3,
      score10: 9.2,
      score4: 4,
      letter: 'A+',
      includeInGpa: true,
      components: <GradeComponentItem>[
        GradeComponentItem(
          name: 'Chuyên cần & Bài tập',
          weightPercent: 10,
          score: 10,
        ),
        GradeComponentItem(
          name: 'Giữa kỳ & Thực hành',
          weightPercent: 30,
          score: 9,
        ),
        GradeComponentItem(
          name: 'Thi cuối kỳ',
          weightPercent: 60,
          score: 9.2,
        ),
      ],
    ),
    GradeCourseItem(
      id: 'course-2',
      code: 'IT4120',
      name: 'Cơ sở dữ liệu phân tán',
      credits: 3,
      score10: 8.6,
      score4: 3.7,
      letter: 'A',
      includeInGpa: true,
      components: <GradeComponentItem>[
        GradeComponentItem(
          name: 'Chuyên cần & Bài tập',
          weightPercent: 10,
          score: 9,
        ),
        GradeComponentItem(
          name: 'Giữa kỳ & Thực hành',
          weightPercent: 30,
          score: 8.5,
        ),
        GradeComponentItem(
          name: 'Thi cuối kỳ',
          weightPercent: 60,
          score: 8.6,
        ),
      ],
    ),
    GradeCourseItem(
      id: 'course-3',
      code: 'PE1020',
      name: 'Giáo dục thể chất 2',
      credits: 1,
      score10: 7.5,
      score4: 3,
      letter: 'B',
      includeInGpa: false,
      components: <GradeComponentItem>[
        GradeComponentItem(
          name: 'Chuyên cần',
          weightPercent: 30,
          score: 8,
        ),
        GradeComponentItem(
          name: 'Thực hành',
          weightPercent: 70,
          score: 7.3,
        ),
      ],
    ),
  ];

  static const List<GpaRuleItem> defaultRules = <GpaRuleItem>[
    GpaRuleItem(minScore: 9, letter: 'A+', scale4: 4, pass: true),
    GpaRuleItem(minScore: 8.5, letter: 'A', scale4: 3.7, pass: true),
    GpaRuleItem(minScore: 4, letter: 'D', scale4: 1, pass: true),
    GpaRuleItem(minScore: 0, letter: 'F', scale4: 0, pass: false),
  ];

  static const List<GpaRuleItem> moetRules = <GpaRuleItem>[
    GpaRuleItem(minScore: 8.5, letter: 'A', scale4: 4, pass: true),
    GpaRuleItem(minScore: 7, letter: 'B', scale4: 3, pass: true),
    GpaRuleItem(minScore: 5.5, letter: 'C', scale4: 2, pass: true),
    GpaRuleItem(minScore: 4, letter: 'D', scale4: 1, pass: true),
    GpaRuleItem(minScore: 0, letter: 'F', scale4: 0, pass: false),
  ];
}
