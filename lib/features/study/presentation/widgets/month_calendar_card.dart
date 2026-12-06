import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/data/study_agenda_data.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class MonthCalendarCard extends StatelessWidget {
  const MonthCalendarCard({
    required this.selectedDay,
    required this.onDaySelected,
    super.key,
  });

  final int selectedDay;
  final ValueChanged<int> onDaySelected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  StudyStrings.calendarMonthTitle,
                  style: AppTextStyles.titleLg,
                ),
              ),
              _MonthNavButton(
                icon: Icons.chevron_left,
                tooltip: StudyStrings.prevMonthTooltip,
                onPressed: () {},
              ),
              const SizedBox(width: AppDimensions.spacingXs),
              _MonthNavButton(
                icon: Icons.chevron_right,
                tooltip: StudyStrings.nextMonthTooltip,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              for (final label in StudyStrings.weekdayLabels)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spacingXs,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          _buildWeeks(),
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

  Widget _buildWeeks() {
    const totalCells =
        StudyAgendaData.leadingOffset + StudyAgendaData.monthDays;
    final weeks = <Widget>[];
    for (var start = 0; start < totalCells; start += 7) {
      final cells = <Widget>[];
      for (var offset = 0; offset < 7; offset++) {
        final cell = start + offset;
        if (cell >= totalCells) {
          cells.add(const Expanded(child: SizedBox.shrink()));
          continue;
        }
        if (cell < StudyAgendaData.leadingOffset) {
          cells.add(const Expanded(child: SizedBox.shrink()));
          continue;
        }
        final day = cell - StudyAgendaData.leadingOffset + 1;
        cells.add(
          Expanded(
            child: _CalendarDayCell(
              day: day,
              selected: day == selectedDay,
              dotColor: _dotColorFor(day),
              onTap: () => onDaySelected(day),
            ),
          ),
        );
      }
      weeks.add(
        Row(
          children: cells,
        ),
      );
    }
    return Column(children: weeks);
  }

  Color? _dotColorFor(int day) {
    if (StudyAgendaData.examDays.contains(day)) {
      return AppColors.warning;
    }
    if (StudyAgendaData.classDays.contains(day)) {
      return AppColors.primary;
    }
    return Colors.transparent;
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.day,
    required this.selected,
    required this.dotColor,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final Color? dotColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Column(
        children: <Widget>[
          Container(
            width: AppDimensions.calendarDaySize,
            height: AppDimensions.calendarDaySize,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$day',
                style: AppTextStyles.monoMd.copyWith(
                  color: selected ? AppColors.onPrimary : AppColors.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          Container(
            width: AppDimensions.badgeDotSize,
            height: AppDimensions.badgeDotSize,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: icon,
      tooltip: tooltip,
      onPressed: onPressed,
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
