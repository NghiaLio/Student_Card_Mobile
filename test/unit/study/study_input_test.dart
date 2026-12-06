import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/features/study/data/datasources/local/study_local_datasource.dart';
import 'package:student_card_mobile/features/study/data/repositories/study_repository_impl.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';

StudyCubit _createStudyCubit() => StudyCubit(
  repository: StudyRepositoryImpl(
    localDataSource: StudyLocalDataSource(
      cacheStorage: InMemoryAppCacheStorage(),
    ),
  ),
);

void main() {
  test('BR-STUDY-001 · rejects invalid schedule time order without saving', () {
    final cubit = _createStudyCubit();
    addTearDown(cubit.close);
    final previousSchedules = cubit.state.schedules;

    final saved = cubit.saveSchedule(
      existing: null,
      date: DateTime(2026, 12, 6),
      startTime: '12:00',
      endTime: '12:00',
      subjectName: 'Mobile Apps',
      courseCode: 'IT4500',
      classGroup: 'KTPM2026',
      room: 'B304',
      extraInfo: 'Lecturer',
      isExam: false,
      repeatWeekly: true,
    );

    expect(saved, isFalse);
    expect(cubit.state.schedules, previousSchedules);
  });

  test('BR-STUDY-002 · validates course credits and score centrally', () {
    expect(
      StudyCubit.validateCreditsInput('0'),
      StudyStrings.addCourseCreditsError,
    );
    expect(StudyCubit.validateCreditsInput('10'), isNull);
    expect(
      StudyCubit.validateScoreInput('10,1'),
      StudyStrings.addCourseScoreError,
    );
    expect(StudyCubit.validateScoreInput('8,5'), isNull);
  });

  test(
    'BR-STUDY-003 · rejects invalid GPA rule input without adding a rule',
    () {
      final cubit = _createStudyCubit();
      addTearDown(cubit.close);
      final previousRules = cubit.state.gpaRules;

      final error = cubit.addGpaRuleFromInput(
        minScore: '11',
        letter: 'A',
        scale4: '4',
        pass: true,
      );

      expect(error, StudyStrings.gpaRuleScoreError);
      expect(cubit.state.gpaRules, previousRules);
    },
  );
}
