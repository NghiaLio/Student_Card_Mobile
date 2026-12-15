import 'package:student_card_mobile/shared/strings/app_strings.dart';

abstract final class StudyStrings {
  static const String headerTitle = 'Lịch học & Lịch thi';
  static const String headerSubtitle = 'Học kỳ 2 · Năm học 2025–2026';
  static const String addScheduleTooltip = 'Thêm lịch học thủ công';

  static const String importTitle = 'Nhập lịch từ file hoặc ảnh';
  static const String importSubtitle = 'Hỗ trợ CSV, XLSX, ICS, PDF và ảnh chụp';
  static const String aiImport = 'AI Import';

  static const String tabSchedules = 'Thời khóa biểu';
  static const String tabExams = 'Lịch thi (2)';

  static const String viewList = 'Danh sách';
  static const String viewCalendar = 'Dạng lịch';
  static const String calendarMonthTitle = 'Tháng 12, 2026';
  static const String prevMonthTooltip = 'Tháng trước';
  static const String nextMonthTooltip = 'Tháng sau';
  static const List<String> weekdayLabels = <String>[
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN',
  ];
  static const String legendClass = 'Lịch học';
  static const String legendExam = 'Lịch thi';
  static const String emptyAgenda =
      'Không có lịch học hoặc lịch thi trong ngày này.';
  static const String emptyCount = 'Trống lịch';

  static const String slot1Start = '09:30';
  static const String slot1End = '11:30';
  static const String slot2Start = '13:30';
  static const String slot2End = '15:30';
  static const String slot3Start = '07:30';
  static const String slot3End = '09:30';
  static const String exam1Start = '07:30';
  static const String exam1End = '09:00';
  static const String exam2Start = '13:30';
  static const String exam2End = '15:00';

  static const String day5Title = 'Thứ Bảy, 05/12/2026 · Hôm nay';
  static const String day5Count = '2 môn học';
  static const String day6Title = 'Chủ Nhật, 06/12/2026';
  static const String day6Count = '1 môn học';
  static const String day6Meta = 'Phòng A201 · GV Phạm Lan';
  static const String day12Title = 'Thứ Bảy, 12/12/2026 · Lịch thi';
  static const String examCount = '1 môn thi';
  static const String day12ExamTitle = 'Thi: Cơ sở dữ liệu phân tán';
  static const String day12ExamMeta = 'Phòng A201 · Số báo danh: 18';
  static const String day16Title = 'Thứ Tư, 16/12/2026 · Lịch thi';
  static const String day16ExamTitle = 'Thi: Phát triển ứng dụng di động';
  static const String day16ExamMeta = 'Phòng Lab B102 · Thực hành';

  static const String day1Title = 'Thứ Năm · Hôm nay';
  static const String day1Count = '2 môn học';
  static const String slot1Time = '09:30 – 11:30';
  static const String slot1Badge = 'Sắp tới';
  static const String slot1Title = 'Phát triển ứng dụng di động';
  static const String slot1Meta = 'Phòng B304 · GV Trần Minh · 3 tín chỉ';
  static const String slot2Time = '13:30 – 15:30';
  static const String slot2Trailing = 'Chiều';
  static const String slot2Title = 'An toàn và Bảo mật thông tin';
  static const String slot2Meta = 'Phòng C102 · GV Lê Hoàng · 3 tín chỉ';

  static const String day2Title = 'Thứ Sáu · Ngày mai';
  static const String day2Count = '1 môn học';
  static const String slot3Time = '07:30 – 09:30';
  static const String slot3Trailing = 'Sáng';
  static const String slot3Title = 'Cơ sở dữ liệu phân tán';
  static const String slot3Meta = 'Phòng A201 · GV Phạm Lan · 3 tín chỉ';

  static const String exam1Time = '12/12/2026 · 07:30';
  static const String exam1Badge = 'Còn 7 ngày';
  static const String exam1Title = 'Cơ sở dữ liệu phân tán';
  static const String exam1Meta =
      'Phòng A201 · Số báo danh: 18 · Thời lượng: 90 phút';
  static const String exam2Time = '16/12/2026 · 13:30';
  static const String exam2Trailing = 'Cuối kỳ';
  static const String exam2Title = 'Phát triển ứng dụng di động';
  static const String exam2Meta = 'Phòng Lab B102 · Hình thức: Thực hành';

  static const String gpaTitle = 'Bảng điểm & GPA';
  static const String gpaSubtitle = 'Hệ quy chuẩn: Tùy chỉnh (4.0)';
  static const String gpaConfigAction = 'Công thức';
  static const String gpaConfigTooltip = 'Cấu hình công thức GPA';
  static const String gpaImportAction = 'Nhập bảng điểm';
  static const String gpaAddSubjectAction = 'Thêm môn';
  static const String gpaIncludeLabel = 'Tính vào GPA tích lũy';
  static const String gpaExcludeLabel = 'Không tính vào GPA';
  static const String gpaIncludeCheckboxSemanticLabel =
      'Tính môn {name} vào GPA';
  static const String gpaSemanticTitle = 'Tổng hợp điểm GPA';
  static const String gradesSemanticTitle = 'Danh sách môn học';

  static const String gpaConfigTitle = 'Cấu hình công thức GPA';
  static const String gpaConfigSubtitle =
      'Lưu thay đổi sẽ tự động tính lại toàn bộ GPA';
  static const String gpaConfigGeneralTitle = 'Quy chuẩn chung';
  static const String gpaConfigScalePresetLabel = 'Mẫu quy chuẩn';
  static const String gpaConfigScaleLabel = 'Thang điểm GPA';
  static const String gpaConfigWeightLabel = 'Trọng số tính điểm';
  static const String gpaConfigRetakeLabel = 'Môn học lại';
  static const String gpaConfigRoundingLabel = 'Làm tròn';
  static const String gpaConfigIncludeFailed =
      'Tính cả môn chưa đạt (F) vào GPA';
  static const String gpaConfigRulesTitle = 'Bảng quy đổi điểm chữ';
  static const String gpaConfigAddLevel = '+ Thêm mức';
  static const String gpaConfigColFrom = 'Từ điểm';
  static const String gpaConfigColLetter = 'Chữ';
  static const String gpaConfigColScale4 = 'Hệ 4';
  static const String gpaConfigColResult = 'Kết quả';
  static const String gpaConfigSave = 'Lưu & Tính lại GPA';

  static const String aiImportTitle = 'Nhập lịch bằng AI';
  static const String aiImportSubtitle = 'Bước 2/2: Kiểm tra trước khi lưu';
  static const String aiImportChangeFile = 'Đổi file';
  static const String aiImportPreviewSemanticLabel = 'Dữ liệu nhận diện';
  static const String aiImportCancel = 'Hủy';
  static const String aiImportConfirm = 'Xác nhận lưu 3 môn';
  static const String aiImportPickerError =
      'Không thể mở trình chọn file trên thiết bị này.';
  static const String aiImportUploadError =
      'Không thể phân tích file đã chọn. Vui lòng thử lại.';
  static const String aiImportCommitError =
      'Không thể lưu thời khóa biểu đã trích xuất.';
  static const String aiImportEmptyRows =
      'Không tìm thấy lịch học hợp lệ trong file.';

  static const String scheduleFormTitle = 'Thêm lịch mới';
  static const String scheduleFormEditTitle = 'Chỉnh sửa lịch';
  static const String scheduleSlotDeleteAction = 'Xóa lịch';
  static const String scheduleSlotDeleteTitle = 'Xóa khỏi lịch?';
  static const String scheduleSlotDeleteMessage =
      'Bạn có chắc muốn xóa mục này khỏi lịch học / lịch thi?';
  static const String scheduleSlotEditAction = 'Chỉnh sửa';
  static const String scheduleEmptyClass =
      'Chưa có lịch học nào. Nhấn + hoặc AI Import để thêm lịch.';
  static const String scheduleEmptyExam = 'Chưa có lịch thi nào trong học kỳ.';
  static const String gpaTrendTitle = 'Xu hướng GPA theo học kỳ';
  static const String gpaTrendUnit = 'Hệ 4.0';
  static const String gpaTrendEmpty = 'Chưa có dữ liệu xu hướng GPA.';
  static const String gradesEmpty = 'Chưa có môn học nào trong bảng điểm.';
  static const String gpaTrendSem1 = 'HK1-24';
  static const String gpaTrendSem2 = 'HK2-24';
  static const String gpaTrendSem3 = 'HK1-25';
  static const String gpaTrendSem4 = 'HK2-25';
  static const String addCourseSheetTitle = 'Thêm môn học mới';
  static const String addCourseCodeLabel = 'Mã môn học';
  static const String addCourseCodeHint = 'IT4500';
  static const String addCourseCodeError = 'Nhập mã môn';
  static const String addCourseNameLabel = 'Tên môn học';
  static const String addCourseNameHint = 'Trí tuệ nhân tạo';
  static const String addCourseNameError = 'Nhập tên môn';
  static const String addCourseCreditsLabel = 'Số tín chỉ';
  static const String addCourseCreditsError = 'Nhập số tín chỉ từ 1 đến 10';
  static const String addCourseScoreLabel = 'Điểm hệ 10';
  static const String addCourseScoreError = 'Nhập điểm từ 0.0 đến 10.0';
  static const String addCourseSubmit = 'Thêm vào bảng điểm';
  static const String componentScoreInputLabel = 'Điểm thành phần (0.0 – 10.0)';
  static const String componentScoreUpdate = 'Cập nhật';
  static const String gpaRuleAddTitle = 'Thêm mức quy đổi điểm';
  static const String gpaRuleFromLabel = 'Từ điểm (Hệ 10)';
  static const String gpaRuleLetterLabel = 'Điểm chữ';
  static const String gpaRuleScoreError = 'Nhập điểm từ 0.0 đến 10.0';
  static const String gpaRuleScale4Label = 'Điểm hệ 4';
  static const String gpaRuleScaleError = 'Nhập điểm từ 0.0 đến 4.0';
  static const String gpaRuleLetterError = 'Nhập điểm chữ';
  static const String gpaRulePassLabel = 'Đạt môn';
  static const String gpaRuleAddButton = 'Thêm';
  static const String cancelAction = 'Hủy';
  static const String scheduleFormAiBannerTitle = 'Nhập nhanh bằng AI Import';
  static const String scheduleFormAiBannerSubtitle =
      'Tải ảnh hoặc PDF thời khóa biểu để tự điền';
  static const String scheduleFormTypeClass = 'Lịch học';
  static const String scheduleFormTypeExam = 'Lịch thi';
  static const String scheduleFormTypeSemanticLabel = 'Chọn loại lịch';
  static const String scheduleFormSubjectLabel = 'Tên môn học';
  static const String scheduleFormSubjectValue = 'Lập trình Web nâng cao';
  static const String scheduleFormSubjectHint = 'Nhập tên môn học';
  static const String scheduleFormCodeLabel = 'Mã học phần';
  static const String scheduleFormCodeValue = 'IT3040';
  static const String scheduleFormGroupLabel = 'Nhóm lớp';
  static const String scheduleFormGroupValue = 'KTPM2026-01';
  static const String scheduleFormDateClassLabel = 'Ngày học';
  static const String scheduleFormDateExamLabel = 'Ngày thi';
  static const String scheduleFormDateValue = '2026-12-05';
  static const String scheduleFormStartLabel = 'Giờ bắt đầu';
  static const String scheduleFormStartValue = '09:30';
  static const String scheduleFormEndLabel = 'Giờ kết thúc';
  static const String scheduleFormEndValue = '11:30';
  static const String scheduleFormRoomClassLabel = 'Phòng học';
  static const String scheduleFormRoomExamLabel = 'Phòng thi';
  static const String scheduleFormRoomValue = 'Phòng B304';
  static const String scheduleFormLecturerLabel = 'Giảng viên';
  static const String scheduleFormLecturerValue = 'GV Trần Minh';
  static const String scheduleFormSeatLabel = 'Số báo danh';
  static const String scheduleFormSeatValue = 'SBD 18 · Tự luận';
  static const String scheduleFormRepeatTitle = 'Lặp lại hàng tuần';
  static const String scheduleFormRepeatSubtitle = 'Áp dụng cho cả Học kỳ 2';
  static const String scheduleFormRepeatSemanticLabel = 'Lặp lại hàng tuần';
  static const String scheduleFormCancel = 'Hủy';
  static const String scheduleFormSave = 'Lưu vào lịch';
  static const String scheduleTimeOrderError =
      'Giờ kết thúc phải sau giờ bắt đầu.';

  static const String gradeDetailTitle = 'Chi tiết điểm môn học';
  static const String gradeDetailDelete = 'Xóa môn';
  static const String gradeDetailSave = 'Lưu thay đổi';

  static const String navHome = AppStrings.navHome;
  static const String navCard = AppStrings.navCard;
  static const String navStudy = AppStrings.navStudy;
  static const String navWallet = AppStrings.navWallet;
}
