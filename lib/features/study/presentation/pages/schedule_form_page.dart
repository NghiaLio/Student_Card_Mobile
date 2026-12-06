import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/schedule_form_ai_banner.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/schedule_form_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/schedule_form_type_switcher.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class ScheduleFormPage extends StatelessWidget {
  const ScheduleFormPage({this.initialItem, super.key});

  final ScheduleItem? initialItem;

  @override
  Widget build(BuildContext context) {
    return BlocScope<StudyCubit>(
      child: _ScheduleFormView(initialItem: initialItem),
    );
  }
}

class _ScheduleFormView extends StatefulWidget {
  const _ScheduleFormView({required this.initialItem});

  final ScheduleItem? initialItem;

  @override
  State<_ScheduleFormView> createState() => _ScheduleFormViewState();
}

class _ScheduleFormViewState extends State<_ScheduleFormView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late int _typeIndex;
  late bool _repeatWeekly;
  late DateTime _selectedDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  bool _extraEdited = false;

  late final TextEditingController _subjectController;
  late final TextEditingController _codeController;
  late final TextEditingController _groupController;
  late final TextEditingController _dateController;
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  late final TextEditingController _roomController;
  late final TextEditingController _extraController;

  bool get _isExam => _typeIndex == 1;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _typeIndex = (item?.isExam ?? false) ? 1 : 0;
    _repeatWeekly = item?.repeatWeekly ?? true;
    _selectedDate = item?.date ?? DateTime(2026, 12, 5);
    _startTime = _parseTime(
      item?.startTime ?? StudyStrings.scheduleFormStartValue,
      const TimeOfDay(hour: 9, minute: 30),
    );
    _endTime = _parseTime(
      item?.endTime ?? StudyStrings.scheduleFormEndValue,
      const TimeOfDay(hour: 11, minute: 30),
    );

    _subjectController = TextEditingController(
      text: item?.subjectName ?? StudyStrings.scheduleFormSubjectValue,
    );
    _codeController = TextEditingController(
      text: item?.courseCode ?? StudyStrings.scheduleFormCodeValue,
    );
    _groupController = TextEditingController(
      text: item?.classGroup ?? StudyStrings.scheduleFormGroupValue,
    );
    _dateController = TextEditingController(
      text: item != null
          ? _formatIsoDate(item.date)
          : StudyStrings.scheduleFormDateValue,
    );
    _startController = TextEditingController(
      text: item?.startTime ?? StudyStrings.scheduleFormStartValue,
    );
    _endController = TextEditingController(
      text: item?.endTime ?? StudyStrings.scheduleFormEndValue,
    );
    _roomController = TextEditingController(
      text: item?.room ?? StudyStrings.scheduleFormRoomValue,
    );
    _extraController = TextEditingController(
      text: item?.extraInfo ?? StudyStrings.scheduleFormLecturerValue,
    );
    if (item != null) {
      _extraEdited = true;
    }
  }

  TimeOfDay _parseTime(String raw, TimeOfDay fallback) {
    final parts = raw.split(':');
    if (parts.length != 2) return fallback;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return fallback;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatIsoDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _codeController.dispose();
    _groupController.dispose();
    _dateController.dispose();
    _startController.dispose();
    _endController.dispose();
    _roomController.dispose();
    _extraController.dispose();
    super.dispose();
  }

  void _onTypeChanged(int index) {
    setState(() {
      _typeIndex = index;
      if (!_extraEdited) {
        _extraController.text = index == 1
            ? StudyStrings.scheduleFormSeatValue
            : StudyStrings.scheduleFormLecturerValue;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2028, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _dateController.text = _formatIsoDate(picked);
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
        _startController.text = AppFormatters.formatTimeVi(picked);
      } else {
        _endTime = picked;
        _endController.text = AppFormatters.formatTimeVi(picked);
      }
    });
  }

  void _onCancel() => context.pop();

  void _onSave() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    if (endMinutes <= startMinutes) {
      showAppSnackBar(
        context,
        'Giờ kết thúc phải sau giờ bắt đầu.',
        isError: true,
      );
      return;
    }

    final cubit = context.read<StudyCubit>();
    final existing = widget.initialItem;
    final item = ScheduleItem(
      id: existing?.id ?? 'sch-${DateTime.now().millisecondsSinceEpoch}',
      date: _selectedDate,
      startTime: _startController.text.trim(),
      endTime: _endController.text.trim(),
      subjectName: _subjectController.text.trim(),
      courseCode: _codeController.text.trim(),
      classGroup: _groupController.text.trim(),
      room: _roomController.text.trim(),
      extraInfo: _extraController.text.trim(),
      isExam: _isExam,
      repeatWeekly: !_isExam && _repeatWeekly,
      highlight: existing?.highlight ?? true,
      periodBadge: _isExam
          ? 'Lịch thi'
          : (_startTime.hour < 12 ? 'Sáng' : 'Chiều'),
    );

    if (existing != null) {
      cubit.updateSchedule(item);
      showAppSnackBar(context, 'Đã cập nhật lịch học', isSuccess: true);
    } else {
      cubit.addSchedule(item);
      showAppSnackBar(context, 'Đã thêm lịch mới', isSuccess: true);
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialItem != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: <Widget>[
            AppScreenHeader(
              key: const ValueKey<String>(StudyKeys.scheduleFormScreen),
              title: isEditing
                  ? StudyStrings.scheduleFormEditTitle
                  : StudyStrings.scheduleFormTitle,
              subtitle: StudyStrings.headerSubtitle,
              onBack: _onCancel,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.spacingLg,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ScheduleFormAiBanner(
                        onTap: () => context.push(AppRoutes.aiImport),
                      ),
                      const SizedBox(height: AppDimensions.spacingLg),
                      ScheduleFormTypeSwitcher(
                        selectedIndex: _typeIndex,
                        onChanged: _onTypeChanged,
                      ),
                      const SizedBox(height: AppDimensions.spacingLg),
                      ScheduleFormCard(
                        isExam: _isExam,
                        repeatWeekly: _repeatWeekly,
                        onRepeatChanged: (value) =>
                            setState(() => _repeatWeekly = value),
                        subjectController: _subjectController,
                        codeController: _codeController,
                        groupController: _groupController,
                        dateController: _dateController,
                        startController: _startController,
                        endController: _endController,
                        roomController: _roomController,
                        extraController: _extraController,
                        onPickDate: _pickDate,
                        onPickStart: () => _pickTime(isStart: true),
                        onPickEnd: () => _pickTime(isStart: false),
                        onExtraChanged: (_) => _extraEdited = true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                key: const ValueKey<String>(
                  StudyKeys.scheduleFormCancelButton,
                ),
                label: StudyStrings.scheduleFormCancel,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: _onCancel,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(
                  StudyKeys.scheduleFormSaveButton,
                ),
                label: StudyStrings.scheduleFormSave,
                icon: Icons.check,
                expanded: true,
                onPressed: _onSave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
