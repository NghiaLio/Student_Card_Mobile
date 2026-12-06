import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_agenda_data.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/month_calendar_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_agenda_section.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_header.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_import_bar.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/study_slot_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class StudyPage extends StatefulWidget {
  const StudyPage({super.key});

  @override
  State<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends State<StudyPage> {
  int _viewIndex = 0;
  int _tabIndex = 0;
  int _selectedDay = StudyAgendaData.defaultSelectedDay;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          StudyHeader(
            onAddSchedule: () => context.push(AppRoutes.scheduleForm),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildViewSwitchRow(),
                  const SizedBox(height: AppDimensions.spacingLg),
                  if (_viewIndex == 0) ..._listContent else ..._calendarContent,
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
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
      ),
    );
  }

  Widget _buildViewSwitchRow() {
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
        if (_viewIndex == 1) ...<Widget>[
          const SizedBox(width: AppDimensions.spacingSm),
          AppButton(
            key: const ValueKey<String>(StudyKeys.aiImportButton),
            label: StudyStrings.aiImport,
            compact: true,
            onPressed: () => context.push(AppRoutes.aiImport),
          ),
        ],
      ],
    );
  }

  List<Widget> get _listContent => <Widget>[
    StudyImportBar(onAiImport: () => context.push(AppRoutes.aiImport)),
    const SizedBox(height: AppDimensions.spacingLg),
    AppSegmentedTab<String>(
      items: const <AppSegmentedTabItem<String>>[
        AppSegmentedTabItem<String>(label: StudyStrings.tabSchedules),
        AppSegmentedTabItem<String>(label: StudyStrings.tabExams),
      ],
      selectedIndex: _tabIndex,
      onChanged: (index) => setState(() => _tabIndex = index),
    ),
    const SizedBox(height: AppDimensions.spacingLg),
    if (_tabIndex == 0) ..._scheduleGroups else ..._examCards,
  ];

  List<Widget> get _calendarContent => <Widget>[
    MonthCalendarCard(
      selectedDay: _selectedDay,
      onDaySelected: (day) => setState(() => _selectedDay = day),
    ),
    const SizedBox(height: AppDimensions.spacingLg),
    StudyAgendaSection(day: _selectedDay),
  ];

  List<Widget> get _scheduleGroups => <Widget>[
    const _DayGroupSection(
      title: StudyStrings.day1Title,
      count: StudyStrings.day1Count,
      slots: <Widget>[
        StudySlotCard(
          time: StudyStrings.slot1Time,
          badgeLabel: StudyStrings.slot1Badge,
          title: StudyStrings.slot1Title,
          meta: StudyStrings.slot1Meta,
        ),
        StudySlotCard(
          time: StudyStrings.slot2Time,
          timeColor: AppColors.onSurfaceVariant,
          trailingLabel: StudyStrings.slot2Trailing,
          title: StudyStrings.slot2Title,
          meta: StudyStrings.slot2Meta,
        ),
      ],
    ),
    const SizedBox(height: AppDimensions.spacingLg),
    const _DayGroupSection(
      title: StudyStrings.day2Title,
      count: StudyStrings.day2Count,
      slots: <Widget>[
        StudySlotCard(
          time: StudyStrings.slot3Time,
          timeColor: AppColors.onSurfaceVariant,
          trailingLabel: StudyStrings.slot3Trailing,
          title: StudyStrings.slot3Title,
          meta: StudyStrings.slot3Meta,
        ),
      ],
    ),
  ];

  List<Widget> get _examCards => <Widget>[
    const StudySlotCard(
      time: StudyStrings.exam1Time,
      timeColor: AppColors.warning,
      badgeLabel: StudyStrings.exam1Badge,
      badgeTone: AppBadgeTone.warning,
      title: StudyStrings.exam1Title,
      meta: StudyStrings.exam1Meta,
    ),
    const SizedBox(height: AppDimensions.spacingMd),
    const StudySlotCard(
      time: StudyStrings.exam2Time,
      timeColor: AppColors.onSurfaceVariant,
      trailingLabel: StudyStrings.exam2Trailing,
      title: StudyStrings.exam2Title,
      meta: StudyStrings.exam2Meta,
    ),
  ];
}

class _DayGroupSection extends StatelessWidget {
  const _DayGroupSection({
    required this.title,
    required this.count,
    required this.slots,
  });

  final String title;
  final String count;
  final List<Widget> slots;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(title, style: AppTextStyles.labelLg)),
            Text(
              count,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        for (final slot in slots)
          Padding(
            padding: const EdgeInsets.only(
              bottom: AppDimensions.spacingSm,
            ),
            child: slot,
          ),
      ],
    );
  }
}
