import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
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
  List<AiImportPreviewRecord>? _dynamicRows;
  List<Map<String, dynamic>> _rawRows = const <Map<String, dynamic>>[];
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
      final picked = files.first;
      setState(() {
        _fileName = picked.name;
        _isAnalyzing = true;
      });
      if (!ApiConfig.useMockApi && picked.path != null && picked.path!.isNotEmpty) {
        final preview = await context
            .read<StudyCubit>()
            .previewScheduleImport(picked.path!);
        if (!mounted) return;
        setState(() => _isAnalyzing = false);
        if (!preview.isSuccess || preview.data == null) {
          showAppSnackBar(
            context,
            preview.errorMessage ?? StudyStrings.aiImportUploadError,
            isError: true,
          );
          return;
        }
        final entity = preview.data!;
        if (entity.displayRows.isEmpty) {
          showAppSnackBar(context, StudyStrings.aiImportEmptyRows, isError: true);
          return;
        }
        setState(() {
          _dynamicRows = entity.displayRows;
          _rawRows = entity.rawRows;
          _selectedRows
            ..clear()
            ..addAll(List<int>.generate(entity.displayRows.length, (i) => i));
        });
        showAppSnackBar(
          context,
          'Đã trích xuất ${entity.displayRows.length} môn (${entity.parserUsed}) từ ${picked.name}',
          isSuccess: true,
        );
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      showAppSnackBar(
        context,
        'AI đã trích xuất ${StudyAiImportData.rows.length} môn từ ${picked.name}',
        isSuccess: true,
      );
    } on Object {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        showAppSnackBar(
          context,
          StudyStrings.aiImportPickerError,
          isError: true,
        );
      }
    }
  }

  void _onCancel() => context.pop();

  Future<void> _onConfirm() async {
    if (_selectedRows.isEmpty) return;
    if (!ApiConfig.useMockApi && _rawRows.isNotEmpty) {
      final selectedRaw = <Map<String, dynamic>>[
        for (final idx in _selectedRows)
          if (idx >= 0 && idx < _rawRows.length) _rawRows[idx],
      ];
      final semParts = _semester.split('·').map((e) => e.trim()).toList();
      final semCode = semParts.isNotEmpty ? semParts.first : _semester;
      final academicYear = semParts.length > 1 ? semParts[1] : '2025-2026';
      final res = await context.read<StudyCubit>().commitScheduleImport(
        semester: semCode,
        academicYear: academicYear,
        replaceExisting: _mode == StudyAiImportData.modeValue,
        rows: selectedRaw,
      );
      if (!mounted) return;
      if (!res.isSuccess) {
        showAppSnackBar(
          context,
          res.errorMessage ?? StudyStrings.aiImportCommitError,
          isError: true,
        );
        return;
      }
      showAppSnackBar(
        context,
        'Đã lưu ${res.data ?? selectedRaw.length} môn vào thời khóa biểu',
        isSuccess: true,
      );
      context.pop();
      return;
    }

    final importedCount = context.read<StudyCubit>().importAiRows(
      _selectedRows,
      replaceExistingClasses: _mode == StudyAiImportData.modeValue,
    );
    showAppSnackBar(
      context,
      'Đã lưu $importedCount môn vào thời khóa biểu',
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
    final totalRows = _dynamicRows?.length ?? StudyAiImportData.rows.length;
    final count = _selectedRows.length;
    final confirmLabel = _dynamicRows == null && count == totalRows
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
                      rows: _dynamicRows,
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
                onPressedAsync: count > 0 && !_isAnalyzing ? _onConfirm : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
