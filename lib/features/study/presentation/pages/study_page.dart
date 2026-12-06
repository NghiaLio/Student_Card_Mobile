import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/month_calendar_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_agenda_section.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_day_group_section.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_header.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_import_bar.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_slot_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_slot_detail_sheet.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class StudyPage extends StatelessWidget {
  const StudyPage({this.showBottomNav = true, super.key});

  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return BlocScope<StudyCubit>(
      child: _StudyView(showBottomNav: showBottomNav),
    );
  }
}

class _StudyView extends StatefulWidget {
  const _StudyView({required this.showBottomNav});

  final bool showBottomNav;

  @override
  State<_StudyView> createState() => _StudyViewState();
}

class _StudyViewState extends State<_StudyView> {
  int _viewIndex = 0;
  int _tabIndex = 0;
  DateTime _focusedDay = DateTime(2026, 12, 5);
  DateTime _selectedDay = DateTime(2026, 12, 5);

  String _daySectionTitle(DateTime day) {
    if (day.year == 2026 && day.month == 12 && day.day == 5) {
      return StudyStrings.day1Title;
    }
    if (day.year == 2026 && day.month == 12 && day.day == 6) {
      return StudyStrings.day2Title;
    }
    return AppFormatters.formatWeekdayDateVi(day);
  }

  @override
  Widget build(BuildContext context) {
    final studyState = context.watch<StudyCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          StudyHeader(
            onAddSchedule: () => context.push(AppRoutes.scheduleForm),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<StudyCubit>().refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.spacingLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildViewSwitchRow(studyState),
                    const SizedBox(height: AppDimensions.spacingLg),
                    if (_viewIndex == 0)
                      ..._buildListContent(studyState)
                    else
                      ..._buildCalendarContent(studyState),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.showBottomNav
          ? AppBottomNav(
              currentIndex: 2,
              items: const <AppBottomNavItem>[
                AppBottomNavItem(label: StudyStrings.navHome, icon: Icons.home),
                AppBottomNavItem(
                  label: StudyStrings.navCard,
                  icon: Icons.credit_card,
                ),
                AppBottomNavItem(
                  label: StudyStrings.navStudy,
                  icon: Icons.calendar_today,
                ),
                AppBottomNavItem(
                  label: StudyStrings.navWallet,
                  icon: Icons.account_balance_wallet,
                ),
              ],
              onDestinationSelected: (index) {
                switch (index) {
                  case 0:
                    context.go(AppRoutes.dashboard);
                  case 1:
                    context.go(AppRoutes.card);
                  case 3:
                    context.go(AppRoutes.wallet);
                  default:
                    break;
                }
              },
            )
          : null,
    );
  }

  Widget _buildViewSwitchRow(StudyState studyState) {
    return Row(
      children: <Widget>[
        Expanded(
          child: AppSegmentedTab<int>(
            items: const <AppSegmentedTabItem<int>>[
              AppSegmentedTabItem<int>(
                label: StudyStrings.viewList,
                icon: Icons.view_agenda_outlined,
              ),
              AppSegmentedTabItem<int>(
                label: StudyStrings.viewCalendar,
                icon: Icons.calendar_month_outlined,
              ),
            ],
            selectedIndex: _viewIndex,
            labelTextStyle: AppTextStyles.labelSm,
            onChanged: (index) => setState(() => _viewIndex = index),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        if (_viewIndex == 1)
          AppButton(
            key: const ValueKey<String>(StudyKeys.aiImportButton),
            label: StudyStrings.aiImport,
            compact: true,
            onPressed: () => context.push(AppRoutes.aiImport),
          )
        else
          AppButton(
            label: 'GPA ${studyState.formattedGpa4}',
            icon: Icons.school_outlined,
            compact: true,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.push(AppRoutes.grades),
          ),
      ],
    );
  }

  List<Widget> _buildListContent(StudyState studyState) {
    final exams = studyState.examSchedules;
    final classes = studyState.classSchedules;

    return <Widget>[
      StudyImportBar(onAiImport: () => context.push(AppRoutes.aiImport)),
      const SizedBox(height: AppDimensions.spacingLg),
      AppSegmentedTab<String>(
        items: <AppSegmentedTabItem<String>>[
          const AppSegmentedTabItem<String>(label: StudyStrings.tabSchedules),
          AppSegmentedTabItem<String>(label: 'Lịch thi (${exams.length})'),
        ],
        selectedIndex: _tabIndex,
        onChanged: (index) => setState(() => _tabIndex = index),
      ),
      const SizedBox(height: AppDimensions.spacingLg),
      if (studyState.isRefreshing)
        const Column(
          children: <Widget>[
            AppShimmerBox(height: AppDimensions.shimmerSlotHeight),
            SizedBox(height: AppDimensions.spacingSm),
            AppShimmerBox(height: AppDimensions.shimmerSlotHeight),
          ],
        )
      else if (_tabIndex == 0)
        ..._buildScheduleGroups(classes)
      else
        ..._buildExamCards(exams),
    ];
  }

  List<Widget> _buildCalendarContent(StudyState studyState) {
    final dayEvents = studyState.eventsForDay(_selectedDay);
    return <Widget>[
      MonthCalendarCard(
        focusedDay: _focusedDay,
        selectedDay: _selectedDay,
        eventLoader: studyState.eventsForDay,
        onDaySelected: (selected, focused) {
          setState(() {
            _selectedDay = selected;
            _focusedDay = focused;
          });
        },
        onPageChanged: (focused) => setState(() => _focusedDay = focused),
      ),
      const SizedBox(height: AppDimensions.spacingLg),
      StudyAgendaSection(
        selectedDay: _selectedDay,
        items: dayEvents,
        onItemTap: (item) => StudySlotDetailSheet.show(context, item),
      ),
    ];
  }

  List<Widget> _buildScheduleGroups(List<ScheduleItem> classes) {
    if (classes.isEmpty) {
      return const <Widget>[
        AppCard(
          child: Text(
            StudyStrings.scheduleEmptyClass,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm,
          ),
        ),
      ];
    }
    final grouped = <DateTime, List<ScheduleItem>>{};
    for (final item in classes) {
      final key = DateTime(item.date.year, item.date.month, item.date.day);
      grouped.putIfAbsent(key, () => <ScheduleItem>[]).add(item);
    }
    final sortedDays = grouped.keys.toList()..sort();

    return <Widget>[
      for (final (int idx, day) in sortedDays.indexed) ...<Widget>[
        StudyDayGroupSection(
          title: _daySectionTitle(day),
          count: '${grouped[day]!.length} môn học',
          slots: <Widget>[
            for (final item in grouped[day]!)
              StudySlotCard(
                time: item.timeRange,
                timeColor: item.highlight ? null : AppColors.onSurfaceVariant,
                badgeLabel: item.highlight ? item.periodBadge : null,
                trailingLabel: item.highlight ? null : item.periodBadge,
                title: item.subjectName,
                meta: item.metaLine,
                onTap: () => StudySlotDetailSheet.show(context, item),
              ),
          ],
        ),
        if (idx < sortedDays.length - 1)
          const SizedBox(height: AppDimensions.spacingLg),
      ],
    ];
  }

  List<Widget> _buildExamCards(List<ScheduleItem> exams) {
    if (exams.isEmpty) {
      return const <Widget>[
        AppCard(
          child: Text(
            StudyStrings.scheduleEmptyExam,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm,
          ),
        ),
      ];
    }
    return <Widget>[
      for (final (int idx, exam) in exams.indexed) ...<Widget>[
        StudySlotCard(
          time: '${AppFormatters.formatDateVi(exam.date)} · ${exam.startTime}',
          timeColor: exam.id == 'exam-1' ? null : AppColors.onSurfaceVariant,
          badgeLabel: exam.id == 'exam-1' ? exam.periodBadge : null,
          badgeTone: AppBadgeTone.warning,
          trailingLabel: exam.id == 'exam-1' ? null : exam.periodBadge,
          title: exam.subjectName,
          meta: exam.metaLine,
          onTap: () => StudySlotDetailSheet.show(context, exam),
        ),
        if (idx < exams.length - 1)
          const SizedBox(height: AppDimensions.spacingMd),
      ],
    ];
  }
}
