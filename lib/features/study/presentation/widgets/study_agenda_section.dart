import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/data/study_agenda_data.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/agenda_slot_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class StudyAgendaSection extends StatelessWidget {
  const StudyAgendaSection({required this.day, super.key});

  final int day;

  @override
  Widget build(BuildContext context) {
    final agenda = StudyAgendaData.byDay[day];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                agenda?.title ??
                    'Ngày ${day.toString().padLeft(2, '0')}/12/2026',
                style: AppTextStyles.labelLg,
              ),
            ),
            Text(
              agenda?.count ?? StudyStrings.emptyCount,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        if (agenda == null)
          AppCard(
            child: Text(
              StudyStrings.emptyAgenda,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final item in agenda.items)
            Padding(
              padding: const EdgeInsets.only(
                bottom: AppDimensions.spacingSm,
              ),
              child: AgendaSlotCard(
                start: item.start,
                end: item.end,
                title: item.title,
                meta: item.meta,
                highlight: item.highlight,
              ),
            ),
      ],
    );
  }
}
