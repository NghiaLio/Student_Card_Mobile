import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';
import 'package:table_calendar/table_calendar.dart';

class MonthCalendarCard extends StatelessWidget {
  const MonthCalendarCard({
    required this.focusedDay,
    required this.selectedDay,
    required this.eventLoader,
    required this.onDaySelected,
    required this.onPageChanged,
    super.key,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final List<ScheduleItem> Function(DateTime day) eventLoader;
  final void Function(DateTime selectedDay, DateTime focusedDay) onDaySelected;
  final ValueChanged<DateTime> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Tháng ${focusedDay.month}, ${focusedDay.year}',
                  style: AppTextStyles.titleLg,
                ),
              ),
              AppIconButton(
                icon: Icons.chevron_left,
                tooltip: StudyStrings.prevMonthTooltip,
                onPressed: () {
                  final prev = DateTime(
                    focusedDay.year,
                    focusedDay.month - 1,
                  );
                  onPageChanged(prev);
                },
              ),
              const SizedBox(width: AppDimensions.spacingXs),
              AppIconButton(
                icon: Icons.chevron_right,
                tooltip: StudyStrings.nextMonthTooltip,
                onPressed: () {
                  final next = DateTime(
                    focusedDay.year,
                    focusedDay.month + 1,
                  );
                  onPageChanged(next);
                },
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          TableCalendar<ScheduleItem>(
            firstDay: DateTime(2024),
            lastDay: DateTime(2028, 12, 31),
            focusedDay: focusedDay,
            selectedDayPredicate: (day) => isSameDay(day, selectedDay),
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerVisible: false,
            availableGestures: AvailableGestures.horizontalSwipe,
            eventLoader: eventLoader,
            onDaySelected: onDaySelected,
            onPageChanged: onPageChanged,
            daysOfWeekHeight: 28,
            rowHeight: 44,
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              todayDecoration: BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary),
              ),
              todayTextStyle: AppTextStyles.monoMd.copyWith(
                color: AppColors.onPrimaryContainer,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: AppTextStyles.monoMd.copyWith(
                color: AppColors.onPrimary,
              ),
              defaultTextStyle: AppTextStyles.monoMd,
              weekendTextStyle: AppTextStyles.monoMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            calendarBuilders: CalendarBuilders<ScheduleItem>(
              dowBuilder: (context, day) {
                final label = StudyStrings.weekdayLabels[day.weekday - 1];
                return Center(
                  child: Text(
                    label,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                );
              },
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return const SizedBox.shrink();
                final hasClass = events.any((e) => !e.isExam);
                final hasExam = events.any((e) => e.isExam);
                return Positioned(
                  bottom: AppDimensions.calendarMarkerOffset,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (hasClass) const _LegendDot(color: AppColors.primary),
                      if (hasClass && hasExam)
                        const SizedBox(width: AppDimensions.spacingXs),
                      if (hasExam) const _LegendDot(color: AppColors.warning),
                    ],
                  ),
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: AppDimensions.spacingSm),
            child: Divider(color: AppColors.outlineVariant),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Row(
            children: <Widget>[
              const _LegendDot(color: AppColors.primary),
              const SizedBox(width: AppDimensions.spacingXs),
              Text(
                StudyStrings.legendClass,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingLg),
              const _LegendDot(color: AppColors.warning),
              const SizedBox(width: AppDimensions.spacingXs),
              Text(
                StudyStrings.legendExam,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.badgeDotSize,
      height: AppDimensions.badgeDotSize,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
