import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/ai_import_preview_section.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/ai_import_summary_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class AiImportPage extends StatelessWidget {
  const AiImportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<StudyCubit>(
      child: _AiImportView(),
    );
  }
}

class _AiImportView extends StatefulWidget {
  const _AiImportView();

  @override
  State<_AiImportView> createState() => _AiImportViewState();
}

class _AiImportViewState extends State<_AiImportView> {
  static const List<String> _semesterOptions = <String>[
    StudyAiImportData.semesterValue,
    'HK1 · 2026–2027',
    'HK Hè · 2026',
  ];
  static const List<String> _modeOptions = <String>[
    StudyAiImportData.modeValue,
    'Gộp thêm mới',
  ];

  late final Set<int> _selectedRows = <int>{
    for (int i = 0; i < StudyAiImportData.rows.length; i++) i,
  };
  String _fileName = StudyAiImportData.fileName;
  String _semester = StudyAiImportData.semesterValue;
  String _mode = StudyAiImportData.modeValue;
  bool _isAnalyzing = false;

  Future<void> _onChangeFile() async {
    if (isFlutterTestEnv) return;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>[
          'pdf',
          'xlsx',
          'xls',
          'csv',
          'ics',
          'png',
          'jpg',
          'jpeg',
        ],
      );
      if (files.isEmpty || !mounted) return;
      final pickedName = files.first.name;
      setState(() {
        _fileName = pickedName;
        _isAnalyzing = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      showAppSnackBar(
        context,
        'AI đã trích xuất ${StudyAiImportData.rows.length} môn từ $pickedName',
        isSuccess: true,
      );
    } on Object {
      if (mounted) {
        showAppSnackBar(
          context,
          'Không thể mở trình chọn file trên thiết bị này.',
          isError: true,
        );
      }
    }
  }

  void _onCancel() => context.pop();

  void _onConfirm() {
    if (_selectedRows.isEmpty) return;
    final imported = <ScheduleItem>[
      for (final index in _selectedRows)
        ScheduleItem(
          id: 'ai-$index-${DateTime.now().millisecondsSinceEpoch}',
          date: index == 2 ? DateTime(2026, 12, 6) : DateTime(2026, 12, 5),
          startTime: index == 0
              ? '09:30'
              : (index == 1 ? '13:30' : '07:30'),
          endTime: index == 0
              ? '11:30'
              : (index == 1 ? '15:30' : '09:30'),
          subjectName: StudyAiImportData.rows[index].name,
          courseCode: 'IT4${400 + index * 10}',
          classGroup: 'KTPM2026',
          room: index == 0
              ? 'Phòng B304'
              : (index == 1 ? 'Phòng C102' : 'Phòng A201'),
          extraInfo: 'Nhập từ AI Import',
          isExam: false,
          highlight: index == 0,
          periodBadge: index == 0 ? StudyStrings.slot1Badge : 'AI',
        ),
    ];

    context.read<StudyCubit>().importSchedules(
      imported,
      replaceExistingClasses: _mode == StudyAiImportData.modeValue,
    );
    showAppSnackBar(
      context,
      'Đã lưu ${imported.length} môn vào thời khóa biểu',
      isSuccess: true,
    );
    context.pop();
  }

  Future<void> _pickOption(
    List<String> options,
    String current,
    ValueChanged<String> onSelected,
  ) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final option in options)
              ListTile(
                title: Text(option),
                trailing: option == current
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(option),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) onSelected(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final count = _selectedRows.length;
    final confirmLabel = count == StudyAiImportData.rows.length
        ? StudyStrings.aiImportConfirm
        : 'Xác nhận lưu $count môn';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(StudyKeys.aiImportScreen),
            title: StudyStrings.aiImportTitle,
            subtitle: StudyStrings.aiImportSubtitle,
            onBack: _onCancel,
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
                  AiImportSummaryCard(
                    fileName: _fileName,
                    semester: _semester,
                    mode: _mode,
                    onChangeFile: _onChangeFile,
                    onTapSemester: () => _pickOption(
                      _semesterOptions,
                      _semester,
                      (v) => setState(() => _semester = v),
                    ),
                    onTapMode: () => _pickOption(
                      _modeOptions,
                      _mode,
                      (v) => setState(() => _mode = v),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  if (_isAnalyzing) ...<Widget>[
                    const LinearProgressIndicator(color: AppColors.primary),
                    const SizedBox(height: AppDimensions.spacingMd),
                    const AppShimmerBox(height: AppDimensions.shimmerCardHeight),
                    const SizedBox(height: AppDimensions.spacingSm),
                    const AppShimmerBox(height: AppDimensions.shimmerCardHeight),
                  ] else
                    AiImportPreviewSection(
                      selectedRows: _selectedRows,
                      onToggle: (index) => setState(() {
                        if (_selectedRows.contains(index)) {
                          _selectedRows.remove(index);
                        } else {
                          _selectedRows.add(index);
                        }
                      }),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomBar(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                key: const ValueKey<String>(StudyKeys.aiImportCancelButton),
                label: StudyStrings.aiImportCancel,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: _onCancel,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(StudyKeys.aiImportConfirmButton),
                label: confirmLabel,
                expanded: true,
                onPressed: count > 0 && !_isAnalyzing ? _onConfirm : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
