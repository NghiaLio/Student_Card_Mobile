# Tài liệu Đặc tả Yêu cầu API cho Backend (Mobile API Contract)

> **Mục đích tài liệu**: Tổng hợp toàn bộ yêu cầu API từ phía ứng dụng **Student Card Mobile (Flutter)** dựa trên hiện trạng code UI/State/Cubit và dữ liệu mock hiện có, phục vụ việc **đối chiếu (reconciliation) với tài liệu Backend sẵn có** để thống nhất hợp đồng dữ liệu giữa FE và BE.

---

## 1. Tổng quan & Cách sử dụng tài liệu để đối chiếu BE

### 1.1. Nguồn trích xuất từ Mobile Codebase
Tài liệu này được trích xuất trực tiếp từ các thành phần đang chạy trong repo `student_card_mobile`:
- **Phân hệ Xác thực (`auth`)**: `AuthCubit`, `AuthState`, `LoginForm`, `LoginAuthSheets` (`/login`).
- **Phân hệ Trang chủ (`dashboard`)**: `DashboardCubit`, `DashboardState`, `DashboardGatewayImpl`, `CampusLinksCard` (`/dashboard`).
- **Phân hệ Thẻ sinh viên (`card`)**: `CardCubit`, `CardState`, `CardStrings`, `CardCodeDialog`, `PinVerifyPage`, `PinChangePage`, `CardProfilePage`, `CardPhotoPage` (`/card/*`).
- **Phân hệ Ví & Thanh toán (`wallet`)**: `WalletCubit`, `WalletState`, `WalletTxItem`, `PendingPayment`, `PaymentReceipt`, `WalletTopUpData`, `WalletStrings`, `WalletPage`, `WalletTopUpPage`, `WalletVietQrPage`, `QrScanPage`, `PaymentConfirmPage`, `PaymentSuccessPage`, `PaymentFailurePage` (`/wallet/*`).
- **Phân hệ Học tập & Bảng điểm (`study`)**: `StudyCubit`, `StudyState`, `ScheduleItem`, `GradeCourseItem`, `GradeComponentItem`, `GpaRuleItem`, `SemesterGpaPoint`, `StudySeedData`, `StudyAiImportData`, `StudyGradingConfigData`, `StudyPage`, `ScheduleFormPage`, `AiImportPage`, `GradesPage`, `GradeDetailPage`, `GpaConfigPage` (`/study/*`).

### 1.2. Hạ tầng Network hiện có trên Mobile
Trong `pubspec.yaml` đã khai báo sẵn `dio: ^5.8.0` và `uuid: ^4.5.1`. Các thư mục hạ tầng chờ tích hợp adapter BE gồm:
- `lib/core/config/` (Base URL, timeout, environment config)
- `lib/core/network/` (Dio client, auth/refresh/idempotency interceptors, DTO)
- `lib/core/error/` (Mapping mã lỗi BE sang thông báo người dùng)
- `lib/core/result/` (Result/Failure wrapper cho repository layer)

### 1.3. Quy tắc đối chiếu với tài liệu BE hiện có
1. Các đường dẫn REST dạng `/api/v1/...` trong tài liệu này là **đề xuất chuẩn hóa** để dễ phân nhóm.
2. Khi đối chiếu với tài liệu BE sẵn có, **không bắt buộc khớp 100% tên path**, mà ưu tiên kiểm tra theo thứ tự:
   - **Input fields & Validation rules** (FE hiện đang thu thập và validate những gì).
   - **Output fields & Kiểu dữ liệu** (FE hiện đang render những trường nào lên UI).
   - **Business rules & State transitions** (ví dụ: đếm ngược 60s, khóa PIN 3/9 lần, Idempotency trừ ví, chế độ REPLACE/MERGE khi import).
   - **Error codes** (để FE map đúng màn hình/snackbar lỗi).
3. Sử dụng **Bảng tổng hợp ở Mục 3** để điền trực tiếp tên API thực tế của BE và đánh dấu trạng thái (`Khớp` / `Lệch cần chỉnh` / `BE thiếu` / `FE bỏ bớt`).

---

## 2. Quy ước chung (Global Conventions)

### 2.1. Base URL & Content-Type
- **Base URL đề xuất**: `https://<host>/api/v1`
- **Request/Response mặc định**: `application/json; charset=utf-8`
- **Upload file (Ảnh thẻ & AI Import)**: `multipart/form-data`

### 2.2. Headers chuẩn
| Header | Bắt buộc | Mô tả |
|---|---|---|
| `Authorization` | Có (trừ public Auth) | `Bearer <accessToken>` (JWT) |
| `Accept-Language` | Khuyến nghị | `vi-VN` |
| `X-Request-Id` | Khuyến nghị | UUID v4 sinh ở client (dùng `uuid`) để trace log FE–BE |
| `X-Idempotency-Key` | Có (với giao dịch tiền) | Bắt buộc cho `POST /wallet/top-ups`, `POST /payments/execute` (VD: `orderId` hoặc UUID v4) để chống trừ tiền/tạo đơn trùng khi retry mạng |

### 2.3. Response Envelope đề xuất

**Thành công (200 / 201):**
```json
{
  "success": true,
  "data": {},
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 42
  }
}
```
> *Ghi chú*: Trường `meta` chỉ cần trả về ở các API danh sách có phân trang (`GET /wallet/transactions`, `GET /wallet/card-payments`, v.v.).

**Lỗi (4xx / 5xx):**
```json
{
  "success": false,
  "error": {
    "code": "INSUFFICIENT_BALANCE",
    "message": "Số dư ví không đủ để thực hiện giao dịch. Vui lòng nạp thêm tiền vào ví.",
    "details": {
      "currentBalance": 15000,
      "requiredAmount": 25000
    }
  }
}
```

### 2.4. Kiểu dữ liệu & Định dạng chuẩn
- **Tiền tệ (VND)**: Số nguyên `integer` (VD: `475000`, `25000`). **Không** trả về string có dấu chấm hay đơn vị `"475.000 đ"` từ API; FE tự format hiển thị bằng `AppFormatters.formatVnd`.
- **Ngày (`date`)**: `YYYY-MM-DD` (VD: `"2026-12-05"`).
- **Giờ (`startTime`, `endTime`)**: `HH:mm` theo múi giờ 24h (VD: `"09:30"`, `"13:30"`).
- **Timestamp**: `ISO-8601` kèm offset `+07:00` (VD: `"2026-12-05T14:20:00+07:00"`).
- **Điểm số & GPA**: Số thực `number` (VD: `9.2`, `3.68`, `4.0`).

### 2.5. Bảng mã lỗi chuẩn (Error Codes) cần hỗ trợ
Các mã lỗi dưới đây được rút ra trực tiếp từ các kịch bản kiểm tra và thông báo lỗi đang có trên UI Mobile:

| Error Code | HTTP Status | Phân hệ | Ngữ cảnh hiển thị trên UI Mobile |
|---|---:|---|---|
| `VALIDATION_ERROR` | 400 | Chung | Dữ liệu đầu vào sai định dạng (thiếu trường, email sai, điểm ngoài `0.0..10.0`) |
| `INVALID_CREDENTIALS` | 401 | Auth | Sai MSSV/Email hoặc mật khẩu |
| `UNAUTHORIZED` | 401 | Chung | Thiếu hoặc token không hợp lệ |
| `TOKEN_EXPIRED` | 401 | Auth | Access token hết hạn (trigger gọi `/auth/refresh`) |
| `FORBIDDEN` | 403 | Chung | Không có quyền truy cập tài nguyên |
| `NOT_FOUND` | 404 | Chung | Không tìm thấy lịch, môn học, giao dịch hoặc thẻ |
| `INVALID_PIN` | 400 / 403 | Card / Pay | Sai PIN 6 số; cần trả `details.remainingPinAttempts` để UI hiển thị `"Mã PIN không đúng, còn X lần thử"` |
| `PIN_TEMP_LOCKED` | 423 | Card / Pay | Sai PIN 3 lần liên tiếp; tạm khóa **5 phút**, cần trả `details.lockedUntil` |
| `CARD_HARD_LOCKED` | 423 | Card / Pay | Sai PIN đủ 9 lần (3 đợt); thẻ bị khóa cứng, cần liên hệ mở khóa |
| `PIN_SAME_AS_OLD` | 400 | Card | Đổi PIN mới trùng PIN hiện tại |
| `PIN_WEAK_NOT_ALLOWED` | 400 | Card | PIN nằm trong danh sách yếu (`000000`–`999999`, `123456`, `654321`) |
| `CARD_INACTIVE` | 403 | Card / Pay | Thẻ không ở trạng thái `ACTIVE` |
| `PHOTO_TOO_LARGE` | 413 | Card | Ảnh vượt quá giới hạn **15 KB** hoặc kích thước vượt **180×240 px** |
| `INSUFFICIENT_BALANCE` | 409 / 422 | Wallet / Pay | Số dư ví nhỏ hơn số tiền thanh toán; điều hướng sang `PaymentFailurePage` |
| `DUPLICATE_ORDER` | 409 | Wallet / Pay | Trùng `orderId` / `X-Idempotency-Key` đã xử lý trước đó |
| `POS_NOT_FOUND` | 404 | Wallet / Pay | Mã quầy POS hoặc QR thanh toán không tồn tại |
| `PAYMENT_QR_EXPIRED` | 410 | Card / Pay | Mã QR động 60s hoặc đơn thanh toán chờ đã hết hạn |
| `TOPUP_AMOUNT_OUT_OF_RANGE` | 400 | Wallet | Số tiền nạp ngoài khoảng `10.000` – `5.000.000 đ` |
| `TOPUP_EXPIRED` | 410 | Wallet | Giao dịch VietQR nạp tiền đã quá hạn đếm ngược |
| `SERVICE_UNAVAILABLE` | 503 | Wallet / Pay | Lỗi tạm thời/timeout thanh toán; UI nhắc người dùng `"Kiểm tra lịch sử thanh toán trước khi quẹt lại"` |
| `AI_QUOTA_EXCEEDED` | 429 | Study | Hết lượt phân tích AI trong ngày (mặc định `10 lượt/ngày`) |
| `UNSUPPORTED_FILE_TYPE` | 415 | Study / Card | Định dạng file không được hỗ trợ |

---

## 3. Bảng tổng hợp đối chiếu nhanh FE ↔ BE (Reconciliation Matrix)

> **Hướng dẫn**: Khi đọc tài liệu BE, điền tên endpoint thực tế vào cột **"API BE tương ứng"** và đánh dấu trạng thái ở cột cuối.

| # | Module | Màn hình / Route FE | Cubit / Hành động | API đề xuất | Ưu tiên | API BE tương ứng | Trạng thái (`Khớp` / `Lệch` / `Thiếu`) |
|---:|---|---|---|---|---|---|---|
| 1 | Auth | `/login` | `AuthCubit.login` | `POST /api/v1/auth/login` | P0 | `[ ]` | `[ ]` |
| 2 | Auth | Interceptor tự động | Tự làm mới JWT | `POST /api/v1/auth/refresh` | P0 | `[ ]` | `[ ]` |
| 3 | Auth | `/login` (NFC/Bio Sheet) | `AuthCubit.loginWithBiometricOrNfc` | `POST /api/v1/auth/nfc-biometric` | P1 | `[ ]` | `[ ]` |
| 4 | Auth | `/login` (Quên mật khẩu) | `LoginAuthSheets.showForgotPassword` | `POST /api/v1/auth/forgot-password` | P1 | `[ ]` | `[ ]` |
| 5 | Auth | `/dashboard` (Đăng xuất) | `AuthCubit.logout` | `POST /api/v1/auth/logout` | P0 | `[ ]` | `[ ]` |
| 6 | Dashboard | `/dashboard` | `DashboardGatewayImpl.readSnapshot` / `refresh` | `GET /api/v1/dashboard/summary` | P1 | `[ ]` | `[ ]` |
| 7 | Dashboard | `/dashboard` (`CampusLinksCard`) | Mở cổng trường | `GET /api/v1/config/campus-links` | P2 | `[ ]` | `[ ]` |
| 8 | Card | `/card` | Tải thông tin thẻ & chip | `GET /api/v1/cards/me` | P0 | `[ ]` | `[ ]` |
| 9 | Card | `CardCodeDialog` | Sinh QR thanh toán 60s & Barcode | `POST /api/v1/cards/me/payment-qr` | P0 | `[ ]` | `[ ]` |
| 10 | Card | `/card/pin-verify` | `CardCubit.verifyPin` | `POST /api/v1/cards/me/pin/verify` | P0 | `[ ]` | `[ ]` |
| 11 | Card | `/card/pin-change` | `CardCubit.changePin` | `PUT /api/v1/cards/me/pin` | P0 | `[ ]` | `[ ]` |
| 12 | Card | `/card/profile` | `CardCubit.updateProfile` | `PATCH /api/v1/cards/me/profile` | P1 | `[ ]` | `[ ]` |
| 13 | Card | `/card/photo` | `CardCubit.updatePhoto` | `PUT /api/v1/cards/me/photo` | P1 | `[ ]` | `[ ]` |
| 14 | Card | `/card/photo` | `CardCubit.deletePhoto` | `DELETE /api/v1/cards/me/photo` | P1 | `[ ]` | `[ ]` |
| 15 | Wallet | `/wallet` | Tải số dư & cấu hình ví | `GET /api/v1/wallet` | P0 | `[ ]` | `[ ]` |
| 16 | Wallet | `/wallet` (Tab Giao dịch ví) | Tải lịch sử giao dịch ví | `GET /api/v1/wallet/transactions` | P0 | `[ ]` | `[ ]` |
| 17 | Wallet | `/wallet` (Tab Thanh toán thẻ) | Tải lịch sử thanh toán chip/ECDSA | `GET /api/v1/wallet/card-payments` | P0 | `[ ]` | `[ ]` |
| 18 | Wallet | `/wallet/top-up` | Tạo yêu cầu nạp tiền | `POST /api/v1/wallet/top-ups` | P0 | `[ ]` | `[ ]` |
| 19 | Wallet | `/wallet/vietqr` | Kiểm tra trạng thái giao dịch nạp | `GET /api/v1/wallet/top-ups/{txCode}/status` | P0 | `[ ]` | `[ ]` |
| 20 | Wallet | `/wallet/vietqr` | Tạo lại mã VietQR khi hết hạn | `POST /api/v1/wallet/top-ups/{txCode}/regenerate` | P1 | `[ ]` | `[ ]` |
| 21 | Wallet | `/wallet/qr-scan` | `WalletCubit.preparePaymentFromCode` | `POST /api/v1/payments/resolve` | P0 | `[ ]` | `[ ]` |
| 22 | Wallet | `/wallet/pay-confirm` -> `success`/`failure` | `WalletCubit.executePayment` | `POST /api/v1/payments/execute` | P0 | `[ ]` | `[ ]` |
| 23 | Study | `/study` | Tải lịch học & lịch thi | `GET /api/v1/study/schedules` | P0 | `[ ]` | `[ ]` |
| 24 | Study | `/study/schedule-form` | `StudyCubit.addSchedule` | `POST /api/v1/study/schedules` | P1 | `[ ]` | `[ ]` |
| 25 | Study | `/study/schedule-form` | `StudyCubit.updateSchedule` | `PUT /api/v1/study/schedules/{id}` | P1 | `[ ]` | `[ ]` |
| 26 | Study | `/study` (`StudySlotDetailSheet`) | `StudyCubit.deleteSchedule` | `DELETE /api/v1/study/schedules/{id}` | P1 | `[ ]` | `[ ]` |
| 27 | Study | `/study/ai-import` | Tải file & phân tích AI | `POST /api/v1/study/ai-import/parse` | P1 | `[ ]` | `[ ]` |
| 28 | Study | `/study/ai-import` | `StudyCubit.importSchedules` | `POST /api/v1/study/ai-import/commit` | P1 | `[ ]` | `[ ]` |
| 29 | Study | `/study/grades` | Tải tổng hợp GPA & danh sách môn | `GET /api/v1/study/grades` | P0 | `[ ]` | `[ ]` |
| 30 | Study | `/study/grades` (`AddCourseSheet`) | `StudyCubit.addCourse` | `POST /api/v1/study/grades/courses` | P1 | `[ ]` | `[ ]` |
| 31 | Study | `/study/grades` & `/study/grades/detail` | `toggleCourseInGpa` / `updateCourseDetail` | `PATCH /api/v1/study/grades/courses/{courseId}` | P1 | `[ ]` | `[ ]` |
| 32 | Study | `/study/grades/detail` | `StudyCubit.deleteCourse` | `DELETE /api/v1/study/grades/courses/{courseId}` | P1 | `[ ]` | `[ ]` |
| 33 | Study | `/study/gpa-config` | Tải công thức & bảng quy đổi GPA | `GET /api/v1/study/gpa-config` | P1 | `[ ]` | `[ ]` |
| 34 | Study | `/study/gpa-config` | `updateGpaConfig` / `addGpaRule` / `removeGpaRule` | `PUT /api/v1/study/gpa-config` | P1 | `[ ]` | `[ ]` |

---

## 4. Đặc tả chi tiết từng phân hệ

### Phân hệ 1: Xác thực (`Auth`)

#### 1.1. Đăng nhập tài khoản sinh viên
- **Nguồn FE**: `LoginPage` / `LoginForm` → `AuthCubit.login(studentId, password)` (`lib/features/auth/presentation/cubit/auth_cubit.dart`)
- **Method & Path**: `POST /api/v1/auth/login`
- **Auth**: Public (không cần Bearer token)
- **Request Body**:
  ```json
  {
    "identifier": "sv20260001@school.edu.vn",
    "password": "******",
    "rememberDevice": true,
    "deviceInfo": {
      "deviceId": "android-pixel-8-001",
      "platform": "android",
      "appVersion": "1.0.0+1"
    }
  }
  ```
- **Validation Rules từ FE**:
  - `identifier`: bắt buộc, không rỗng sau `trim()` (hỗ trợ cả Email trường `sv20260001@school.edu.vn` lẫn MSSV `SV20260001`).
  - `password`: bắt buộc, tối thiểu **6 ký tự**.
  - `rememberDevice`: boolean (`true` mặc định).
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "accessToken": "eyJhbGciOiJSUzI1NiIs...",
      "refreshToken": "rt_9f8e7d6c5b4a...",
      "tokenType": "Bearer",
      "expiresIn": 3600,
      "mustChangeDefaultPin": false,
      "user": {
        "studentId": "SV20260001",
        "studentName": "Nguyễn Văn An",
        "email": "a@school.edu.vn",
        "loginEmail": "sv20260001@school.edu.vn",
        "className": "KTPM2026",
        "major": "Kỹ thuật phần mềm",
        "cohort": "Khóa 2026–2030"
      }
    }
  }
  ```
- **Error Cases**: `VALIDATION_ERROR` (400), `INVALID_CREDENTIALS` (401).

#### 1.2. Làm mới Access Token
- **Nguồn FE**: Dio `AuthInterceptor` khi gặp `401 TOKEN_EXPIRED`.
- **Method & Path**: `POST /api/v1/auth/refresh`
- **Auth**: Public
- **Request Body**:
  ```json
  {
    "refreshToken": "rt_9f8e7d6c5b4a..."
  }
  ```
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "accessToken": "eyJhbGciOiJSUzI1NiIs...",
      "refreshToken": "rt_new_1a2b3c...",
      "expiresIn": 3600
    }
  }
  ```
- **Error Cases**: `TOKEN_EXPIRED` / `UNAUTHORIZED` (401 — ép logout về `/login`).

#### 1.3. Đăng nhập nhanh bằng NFC / Sinh trắc học
- **Nguồn FE**: `LoginAuthSheets.showNfcBiometric` → `AuthCubit.loginWithBiometricOrNfc()`
- **Method & Path**: `POST /api/v1/auth/nfc-biometric`
- **Auth**: Public (kèm `refreshToken` đã gắn thiết bị hoặc chữ ký challenge NFC)
- **Request Body** (đề xuất hỗ trợ 1 trong 2 mode):
  ```json
  {
    "mode": "BIOMETRIC",
    "deviceId": "android-pixel-8-001",
    "refreshToken": "rt_9f8e7d6c5b4a...",
    "nfcCardSerial": null,
    "nfcChallengeSignature": null
  }
  ```
- **Response `200 OK`**: Giống cấu trúc `data` của `1.1 POST /api/v1/auth/login`.
- **Error Cases**: `UNAUTHORIZED` (401), `CARD_INACTIVE` (403), `CARD_HARD_LOCKED` (423).

#### 1.4. Quên mật khẩu / Gửi email khôi phục
- **Nguồn FE**: `LoginAuthSheets.showForgotPassword` (`lib/features/auth/presentation/widgets/login_auth_sheets.dart`)
- **Method & Path**: `POST /api/v1/auth/forgot-password`
- **Auth**: Public
- **Request Body**:
  ```json
  {
    "email": "sv20260001@school.edu.vn"
  }
  ```
- **Validation Rules**: `email` không rỗng, đúng định dạng email.
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "message": "Đã gửi hướng dẫn khôi phục tới sv20260001@school.edu.vn",
      "maskedEmail": "sv***01@school.edu.vn"
    }
  }
  ```
- **Error Cases**: `VALIDATION_ERROR` (400). (Khuyến nghị BE vẫn trả 200 hoặc message trung tính để tránh lộ email nếu cần bảo mật).

#### 1.5. Đăng xuất
- **Nguồn FE**: `DashboardGatewayImpl.logout()` → `AuthCubit.logout()`
- **Method & Path**: `POST /api/v1/auth/logout`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "refreshToken": "rt_9f8e7d6c5b4a...",
    "deviceId": "android-pixel-8-001"
  }
  ```
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "revoked": true
    }
  }
  ```

---

### Phân hệ 2: Trang chủ (`Dashboard`)

#### 2.1. Tổng hợp dữ liệu màn hình Trang chủ (BFF Summary)
- **Nguồn FE**: `DashboardState` & `DashboardGatewayImpl.readSnapshot()` (`lib/di/dashboard_gateway_impl.dart`)
- **Method & Path**: `GET /api/v1/dashboard/summary`
- **Auth**: Bearer Token
- **Ghi chú kiến trúc**: Nếu BE **không** cung cấp endpoint BFF tổng hợp này, FE có thể gọi song song 3 API: `GET /cards/me`, `GET /wallet`, và `GET /study/schedules` + `GET /study/grades` như cách `DashboardGatewayImpl` đang ghép state từ `CardCubit`, `WalletCubit`, `StudyCubit`.
- **Response `200 OK`** (khớp dữ liệu mock hiện tại):
  ```json
  {
    "success": true,
    "data": {
      "student": {
        "studentName": "Nguyễn Văn An",
        "studentId": "SV20260001",
        "className": "KTPM2026",
        "email": "a@school.edu.vn",
        "hasPhoto": true,
        "photoUrl": "https://cdn.school.edu.vn/cards/SV20260001.jpg"
      },
      "card": {
        "status": "ACTIVE",
        "txCounter": 5
      },
      "wallet": {
        "balance": 475000,
        "currency": "VND",
        "status": "ACTIVE"
      },
      "study": {
        "gpa4": 3.68,
        "earnedCredits": 96,
        "totalProgramCredits": 132,
        "nextClass": {
          "id": "sch-1",
          "date": "2026-12-05",
          "startTime": "09:30",
          "endTime": "11:30",
          "subjectName": "Phát triển ứng dụng di động",
          "room": "Phòng B304",
          "lecturer": "GV Trần Minh"
        },
        "nextExam": {
          "id": "exam-1",
          "date": "2026-12-12",
          "startTime": "07:30",
          "endTime": "09:00",
          "subjectName": "Cơ sở dữ liệu phân tán",
          "room": "Phòng A201",
          "extraInfo": "Số báo danh: 18 · Thời lượng: 90 phút"
        }
      }
    }
  }
  ```

#### 2.2. Danh sách liên kết cổng thông tin trường (Optional)
- **Nguồn FE**: `CampusLinksCard` (`lib/features/dashboard/presentation/widgets/campus_links_card.dart`) — hiện đang hardcode 3 URL.
- **Method & Path**: `GET /api/v1/config/campus-links`
- **Auth**: Bearer Token (hoặc Public)
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": [
      {
        "code": "ACADEMIC_PORTAL",
        "title": "Cổng thông tin đào tạo",
        "subtitle": "Đăng ký tín chỉ, xem lịch thi chính thức",
        "url": "https://portal.school.edu.vn"
      },
      {
        "code": "LIBRARY",
        "title": "Thư viện số",
        "subtitle": "Tra cứu giáo trình và mượn sách",
        "url": "https://library.school.edu.vn"
      },
      {
        "code": "STUDENT_AFFAIRS",
        "title": "Công tác sinh viên",
        "subtitle": "Học bổng, rèn luyện và giấy xác nhận",
        "url": "https://ctsv.school.edu.vn"
      }
    ]
  }
  ```

---

### Phân hệ 3: Thẻ sinh viên & Chip (`Card`)

#### 3.1. Lấy thông tin thẻ sinh viên & trạng thái chip
- **Nguồn FE**: `CardState`, `CardStrings`, `CardPage` (`lib/features/card/presentation/cubit/card_state.dart`)
- **Method & Path**: `GET /api/v1/cards/me`
- **Auth**: Bearer Token
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "studentName": "Nguyễn Văn An",
      "studentId": "SV20260001",
      "faculty": "CNTT",
      "major": "Kỹ thuật phần mềm",
      "className": "KTPM2026",
      "cohort": "Khóa 2026–2030",
      "email": "a@school.edu.vn",
      "serial": "SN 261205-7CCF6E",
      "chipType": "JAVA CARD · ECDSA",
      "status": "ACTIVE",
      "hasPhoto": true,
      "photoUrl": "https://cdn.school.edu.vn/cards/SV20260001.jpg",
      "photoSizeKb": 8.4,
      "photoMaxSizeKb": 15.0,
      "photoDimensions": "180x240",
      "remainingPinAttempts": 9,
      "maxPinAttempts": 9,
      "pinAttemptsPerBatch": 3,
      "pinLockedUntil": null,
      "txCounter": 5,
      "ecdsaKeyStatus": "INITIALIZED",
      "mustChangeDefaultPin": false
    }
  }
  ```

#### 3.2. Sinh mã QR thanh toán động (TTL 60s) & Barcode thẻ
- **Nguồn FE**: `CardCodeDialog` (`lib/features/card/presentation/widgets/card_code_dialog.dart`)
- **Method & Path**: `POST /api/v1/cards/me/payment-qr`
- **Auth**: Bearer Token
- **Ghi chú**: UI hiện hiển thị QR làm mới mỗi **60 giây** (màn mở ban đầu đếm từ `58s`, bấm làm mới thủ công reset `60s`) và tab Barcode Code128 chứa `studentId` (`SV20260001`) để check-in thư viện/phòng thi.
- **Request Body**: `{}` (hoặc optional `{ "forceRefresh": true }`)
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "qrPayload": "PAY-SV20260001",
      "tokenVersion": 1,
      "ttlSeconds": 60,
      "expiresAt": "2026-12-05T14:21:00+07:00",
      "barcodePayload": "SV20260001",
      "barcodeFormat": "CODE128"
    }
  }
  ```
- **Error Cases**: `CARD_INACTIVE` (403), `CARD_HARD_LOCKED` (423).

#### 3.3. Xác thực mã PIN 6 số
- **Nguồn FE**: `PinVerifyPage` → `CardCubit.verifyPin(pin)` (`lib/features/card/presentation/cubit/card_cubit.dart`)
- **Method & Path**: `POST /api/v1/cards/me/pin/verify`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "pin": "246810",
    "purpose": "CARD_MANAGE"
  }
  ```
  - `purpose`: `"PAYMENT" | "CARD_MANAGE"` (optional).
- **Validation Rules**: `pin` đúng **6 chữ số** (`^\d{6}$`). **Không lưu PIN dưới bất kỳ hình thức nào trên thiết bị.**
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "verified": true,
      "remainingPinAttempts": 9,
      "verificationToken": "pv_tok_abc123",
      "expiresIn": 300
    }
  }
  ```
- **Error Cases**:
  - `INVALID_PIN` (400/403): `{ "code": "INVALID_PIN", "message": "Mã PIN không đúng, còn 8 lần thử", "details": { "remainingPinAttempts": 8 } }`
  - `PIN_TEMP_LOCKED` (423): Sai 3 lần trong 1 đợt → khóa **5 phút**, kèm `details.lockedUntil`.
  - `CARD_HARD_LOCKED` (423): Sai đủ **9 lần** → khóa cứng thẻ.

#### 3.4. Đổi mã PIN 6 số
- **Nguồn FE**: `PinChangePage` → `CardCubit.changePin(...)`
- **Method & Path**: `PUT /api/v1/cards/me/pin`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "currentPin": "246810",
    "newPin": "357913",
    "confirmPin": "357913"
  }
  ```
- **Validation Rules từ FE**:
  - Cả 3 trường đều phải đúng 6 chữ số (`^\d{6}$`).
  - `newPin != currentPin` (`PIN_SAME_AS_OLD`).
  - `newPin` không nằm trong danh sách PIN yếu: `000000`, `111111`, `222222`, `333333`, `444444`, `555555`, `666666`, `777777`, `888888`, `999999`, `123456`, `654321` (`PIN_WEAK_NOT_ALLOWED`).
  - `newPin == confirmPin`.
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "updated": true,
      "remainingPinAttempts": 9,
      "mustChangeDefaultPin": false
    }
  }
  ```
- **Error Cases**: `INVALID_PIN`, `PIN_SAME_AS_OLD`, `PIN_WEAK_NOT_ALLOWED`, `PIN_TEMP_LOCKED`, `CARD_HARD_LOCKED`.

#### 3.5. Cập nhật hồ sơ thẻ trên chip
- **Nguồn FE**: `CardProfilePage` → `CardCubit.updateProfile(...)`
- **Method & Path**: `PATCH /api/v1/cards/me/profile`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "email": "a@school.edu.vn",
    "className": "KTPM2026",
    "major": "Kỹ thuật phần mềm",
    "pin": "246810"
  }
  ```
- **Validation Rules**:
  - `email`: hợp lệ theo regex `^[^@\s]+@[^@\s]+\.[^@\s]+$`.
  - `className`, `major`: không rỗng; các trường cố định (`studentId`, `faculty`, `cohort`) BE tự giữ nguyên.
  - `pin`: 6 chữ số xác thực trước khi ghi lên chip.
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "studentId": "SV20260001",
      "faculty": "CNTT",
      "email": "a@school.edu.vn",
      "className": "KTPM2026",
      "major": "Kỹ thuật phần mềm",
      "updatedAt": "2026-12-05T14:25:00+07:00"
    }
  }
  ```
- **Error Cases**: `VALIDATION_ERROR` (400), `INVALID_PIN`, `PIN_TEMP_LOCKED`, `CARD_HARD_LOCKED`.

#### 3.6. Cập nhật ảnh thẻ sinh viên
- **Nguồn FE**: `CardPhotoPage` → `CardCubit.updatePhoto(...)`
- **Method & Path**: `PUT /api/v1/cards/me/photo`
- **Auth**: Bearer Token
- **Content-Type**: `multipart/form-data`
- **Form Fields**:
  - `file`: Binary ảnh (`image/jpeg` hoặc `image/png`; yêu cầu đích khi lưu lên chip: **180×240 px**, định dạng **JPEG ≤ 15 KB**).
  - `pin`: String 6 chữ số (`"246810"`).
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "hasPhoto": true,
      "photoUrl": "https://cdn.school.edu.vn/cards/SV20260001.jpg?v=2",
      "photoSizeKb": 8.4,
      "dimensions": "180x240"
    }
  }
  ```
- **Error Cases**: `PHOTO_TOO_LARGE` (413), `UNSUPPORTED_FILE_TYPE` (415), `INVALID_PIN`.

#### 3.7. Xóa ảnh thẻ sinh viên
- **Nguồn FE**: `CardPhotoPage` → `CardCubit.deletePhoto(pin: ...)`
- **Method & Path**: `DELETE /api/v1/cards/me/photo`
- **Auth**: Bearer Token
- **Request Body** (hoặc Header xác thực PIN):
  ```json
  {
    "pin": "246810"
  }
  ```
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "hasPhoto": false,
      "photoUrl": null,
      "photoSizeKb": 0
    }
  }
  ```
- **Error Cases**: `INVALID_PIN`, `PIN_TEMP_LOCKED`, `CARD_HARD_LOCKED`.

---

### Phân hệ 4: Ví sinh viên & Thanh toán (`Wallet`)

#### 4.1. Lấy thông tin tổng quan Ví & Cấu hình nạp tiền
- **Nguồn FE**: `WalletState`, `WalletTopUpData`, `WalletPage`
- **Method & Path**: `GET /api/v1/wallet`
- **Auth**: Bearer Token
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "balance": 475000,
      "currency": "VND",
      "status": "ACTIVE",
      "nextTxCounter": 6,
      "topUpConfig": {
        "minAmount": 10000,
        "maxAmount": 5000000,
        "presets": [100000, 200000, 500000, 1000000],
        "fee": 0,
        "methods": [
          { "code": "vietqr", "label": "Chuyển khoản VietQR 24/7", "enabled": true },
          { "code": "ewallet", "label": "Ví MoMo / ZaloPay", "enabled": true },
          { "code": "counter", "label": "Quầy tài chính trường", "enabled": true }
        ]
      }
    }
  }
  ```

#### 4.2. Lịch sử giao dịch ví (Tab "Giao dịch ví")
- **Nguồn FE**: `WalletState.walletTransactions` (`WalletTxItem`, `WalletStrings`)
- **Method & Path**: `GET /api/v1/wallet/transactions`
- **Auth**: Bearer Token
- **Query Params**:
  - `page` (int, default `1`)
  - `limit` (int, default `20`)
  - `type` (`ALL | CREDIT | DEBIT`, optional)
- **Response `200 OK`** (đúng 3 bản ghi mock hiện tại):
  ```json
  {
    "success": true,
    "data": [
      {
        "id": "tx-1",
        "title": "Cơm trưa căn tin",
        "posCode": "CANTEEN-01",
        "amount": 25000,
        "isCredit": false,
        "orderId": "pos-20261205-0001",
        "status": "COMPLETED",
        "methodLabel": "Ví sinh viên",
        "createdAt": "2026-12-05T14:20:00+07:00"
      },
      {
        "id": "tx-2",
        "title": "Nạp tiền vào ví",
        "posCode": null,
        "amount": 500000,
        "isCredit": true,
        "orderId": "TOPUP-261203",
        "status": "COMPLETED",
        "methodLabel": "Chuyển khoản",
        "createdAt": "2026-12-03T09:15:00+07:00"
      },
      {
        "id": "tx-3",
        "title": "In tài liệu thư viện",
        "posCode": "LIBRARY-POS",
        "amount": 12000,
        "isCredit": false,
        "orderId": "pos-20261201-0042",
        "status": "COMPLETED",
        "methodLabel": "Ví sinh viên",
        "createdAt": "2026-12-01T16:05:00+07:00"
      }
    ],
    "meta": {
      "page": 1,
      "limit": 20,
      "total": 3
    }
  }
  ```

#### 4.3. Lịch sử thanh toán thẻ chip / ECDSA (Tab "Thanh toán thẻ")
- **Nguồn FE**: `WalletState.cardPayments`
- **Method & Path**: `GET /api/v1/wallet/card-payments`
- **Auth**: Bearer Token
- **Query Params**: `page` (default `1`), `limit` (default `20`)
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": [
      {
        "id": "pay-1",
        "posCode": "CANTEEN-01",
        "merchantName": "Cơm trưa căn tin",
        "txNumber": 6,
        "orderId": "pos-order-20261205-0001",
        "amount": 25000,
        "status": "COMPLETED",
        "signatureVerified": true,
        "createdAt": "2026-12-05T14:20:00+07:00"
      }
    ],
    "meta": {
      "page": 1,
      "limit": 20,
      "total": 1
    }
  }
  ```

#### 4.4. Khởi tạo giao dịch nạp tiền vào ví
- **Nguồn FE**: `WalletTopUpPage` → `WalletCubit.setTopUpDraft(...)` & chuyển `WalletVietQrPage` hoặc xác nhận nạp
- **Method & Path**: `POST /api/v1/wallet/top-ups`
- **Auth**: Bearer Token
- **Headers**: `X-Idempotency-Key: <uuid-v4>`
- **Request Body**:
  ```json
  {
    "amount": 200000,
    "method": "vietqr"
  }
  ```
- **Validation Rules**:
  - `amount`: integer, từ `10000` đến `5000000` (`TOPUP_AMOUNT_OUT_OF_RANGE`).
  - `method`: `"vietqr" | "ewallet" | "counter"`.
- **Response `201 Created`** (trường hợp `method = "vietqr"`):
  ```json
  {
    "success": true,
    "data": {
      "txCode": "TOPUP-261205",
      "method": "vietqr",
      "amount": 200000,
      "fee": 0,
      "status": "PENDING",
      "expiresInSeconds": 892,
      "expiresAt": "2026-12-05T14:35:00+07:00",
      "qrPayload": "VIETQR|BIDV|21510008899012|200000|NAPVI SV20260001|V1",
      "bankTransfer": {
        "bankName": "BIDV · CN Đại học",
        "bankBin": "970418",
        "accountNumber": "21510008899012",
        "accountHolder": "TRUONG DH CONG NGHE",
        "transferContent": "NAPVI SV20260001"
      },
      "ewalletRedirectUrl": null,
      "counterReceiptCode": null
    }
  }
  ```
  > *Ghi chú*: Với `method = "ewallet"`, BE có thể trả thêm `ewalletRedirectUrl` (deep link MoMo/ZaloPay). Với `method = "counter"`, trả `counterReceiptCode` để sinh viên đưa thu ngân quầy tài chính.

#### 4.5. Kiểm tra trạng thái giao dịch nạp tiền (Polling / Xác nhận)
- **Nguồn FE**: `WalletVietQrPage` (nút `"Tôi đã chuyển khoản"` / polling tự động)
- **Method & Path**: `GET /api/v1/wallet/top-ups/{txCode}/status`
- **Auth**: Bearer Token
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "txCode": "TOPUP-261205",
      "status": "COMPLETED",
      "amount": 200000,
      "balanceAfter": 675000,
      "completedAt": "2026-12-05T14:24:10+07:00"
    }
  }
  ```
  - `status`: `"PENDING" | "COMPLETED" | "EXPIRED" | "FAILED"`.

#### 4.6. Tạo lại mã VietQR mới khi hết hạn
- **Nguồn FE**: `WalletVietQrPage._regenerateQr()` (nút `"Tạo mã mới"` khi đếm ngược về `00:00`)
- **Method & Path**: `POST /api/v1/wallet/top-ups/{txCode}/regenerate`
- **Auth**: Bearer Token
- **Response `200 OK`**: Trả về payload tương tự `4.4 POST /api/v1/wallet/top-ups` với `txCode` (hoặc version mới), `qrPayload`, `expiresInSeconds`, `expiresAt` được làm mới.

#### 4.7. Tra cứu thông tin đơn hàng từ mã QR / mã quầy POS
- **Nguồn FE**: `QrScanPage` → `WalletCubit.preparePaymentFromCode(rawCode)` (`lib/features/wallet/presentation/cubit/wallet_cubit.dart`)
- **Method & Path**: `POST /api/v1/payments/resolve`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "rawCode": "CANTEEN-01"
  }
  ```
  > *Dữ liệu test POS hiện có trong mock*: `CANTEEN-01` (25.000 đ — Cơm trưa căn tin), `LIBRARY-POS` (12.000 đ — In & photo tài liệu), `CAFE-CAMPUS` (35.000 đ — Cà phê sân trường), `PARKING-A1` (60.000 đ — Vé gửi xe tháng).
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "orderId": "pos-20261205-0001",
      "posCode": "CANTEEN-01",
      "merchantName": "Cơm trưa căn tin",
      "amount": 25000,
      "currency": "VND",
      "challenge": "a3f9c02d8e4b1977f01a2234567890abcdef1234567890abcdef1234567890ab",
      "nextTxCounter": 6,
      "expiresAt": "2026-12-05T14:25:00+07:00"
    }
  }
  ```
- **Error Cases**: `POS_NOT_FOUND` (404), `PAYMENT_QR_EXPIRED` (410).

#### 4.8. Xác nhận & Thực hiện thanh toán Atomic (PIN / ECDSA P-256)
- **Nguồn FE**: `PaymentConfirmPage` + `PinVerifyPage` → `WalletCubit.executePayment` → `PaymentSuccessPage` / `PaymentFailurePage`
- **Method & Path**: `POST /api/v1/payments/execute`
- **Auth**: Bearer Token
- **Headers**: `X-Idempotency-Key: pos-20261205-0001` (trùng `orderId`)
- **Request Body**:
  ```json
  {
    "orderId": "pos-20261205-0001",
    "posCode": "CANTEEN-01",
    "amount": 25000,
    "pin": "246810",
    "txCounter": 6,
    "challenge": "a3f9c02d8e4b1977f01a2234567890abcdef1234567890abcdef1234567890ab",
    "ecdsaSignature": null
  }
  ```
  > *Ghi chú*: Trường `ecdsaSignature` để nullable tùy thuộc BE xác thực PIN trên server hay yêu cầu chữ ký ECDSA P-256 trực tiếp từ chip qua NFC (xem Mục 5 - Câu hỏi 1).
- **Response `200 OK`** (trùng cấu trúc `PaymentReceipt`):
  ```json
  {
    "success": true,
    "data": {
      "orderId": "pos-20261205-0001",
      "posCode": "CANTEEN-01",
      "merchantName": "Cơm trưa căn tin",
      "merchantLine": "CANTEEN-01 · Cơm trưa căn tin",
      "amount": 25000,
      "balanceAfter": 450000,
      "txCounter": 6,
      "signatureVerified": true,
      "status": "COMPLETED",
      "paidAt": "2026-12-05T14:20:00+07:00"
    }
  }
  ```
- **Error Cases**:
  - `INSUFFICIENT_BALANCE` (409/422) → FE điều hướng sang `/wallet/pay-failure`.
  - `INVALID_PIN` (400/403), `PIN_TEMP_LOCKED` (423), `CARD_HARD_LOCKED` (423).
  - `DUPLICATE_ORDER` (409): Đơn `orderId` đã được thanh toán.
  - `SERVICE_UNAVAILABLE` (503): FE hiển thị hướng dẫn kiểm tra lịch sử trước khi thử lại.

---

### Phân hệ 5: Học tập, AI Import & Bảng điểm (`Study`)

#### 5.1. Lấy danh sách Thời khóa biểu & Lịch thi
- **Nguồn FE**: `StudyState.schedules` (`ScheduleItem`, `StudySeedData`)
- **Method & Path**: `GET /api/v1/study/schedules`
- **Auth**: Bearer Token
- **Query Params**:
  - `semester` (optional, VD `"HK2 · 2025–2026"`)
  - `fromDate` (`YYYY-MM-DD`, optional)
  - `toDate` (`YYYY-MM-DD`, optional)
  - `type` (`ALL | CLASS | EXAM`, default `ALL`)
- **Response `200 OK`** (theo seed data `sch-1`..`sch-4` và `exam-1`..`exam-2`):
  ```json
  {
    "success": true,
    "data": {
      "semester": "Học kỳ 2 · Năm học 2025–2026",
      "items": [
        {
          "id": "sch-1",
          "date": "2026-12-05",
          "startTime": "09:30",
          "endTime": "11:30",
          "subjectName": "Phát triển ứng dụng di động",
          "courseCode": "IT4420",
          "classGroup": "KTPM2026-01",
          "room": "Phòng B304",
          "extraInfo": "GV Trần Minh",
          "isExam": false,
          "credits": 3,
          "repeatWeekly": false,
          "highlight": true,
          "periodBadge": "Sắp tới"
        },
        {
          "id": "exam-1",
          "date": "2026-12-12",
          "startTime": "07:30",
          "endTime": "09:00",
          "subjectName": "Cơ sở dữ liệu phân tán",
          "courseCode": "IT4120",
          "classGroup": "KTPM2026-01",
          "room": "Phòng A201",
          "extraInfo": "Số báo danh: 18 · Thời lượng: 90 phút",
          "isExam": true,
          "credits": 3,
          "repeatWeekly": false,
          "highlight": true,
          "periodBadge": "Còn 7 ngày"
        }
      ]
    }
  }
  ```

#### 5.2. Tạo mới lịch học / lịch thi
- **Nguồn FE**: `ScheduleFormPage` → `StudyCubit.addSchedule`
- **Method & Path**: `POST /api/v1/study/schedules`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "date": "2026-12-05",
    "startTime": "09:30",
    "endTime": "11:30",
    "subjectName": "Lập trình Web nâng cao",
    "courseCode": "IT3040",
    "classGroup": "KTPM2026-01",
    "room": "Phòng B304",
    "extraInfo": "GV Trần Minh",
    "isExam": false,
    "credits": 3,
    "repeatWeekly": false
  }
  ```
- **Response `201 Created`**: Trả về object `ScheduleItem` đã tạo kèm `id`.

#### 5.3. Cập nhật lịch học / lịch thi
- **Nguồn FE**: `ScheduleFormPage` (edit mode) → `StudyCubit.updateSchedule`
- **Method & Path**: `PUT /api/v1/study/schedules/{id}`
- **Auth**: Bearer Token
- **Request Body**: Giống `5.2 POST /api/v1/study/schedules`.
- **Response `200 OK`**: Trả về object `ScheduleItem` sau cập nhật.

#### 5.4. Xóa lịch học / lịch thi
- **Nguồn FE**: `StudySlotDetailSheet` → `StudyCubit.deleteSchedule(id)`
- **Method & Path**: `DELETE /api/v1/study/schedules/{id}`
- **Auth**: Bearer Token
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "deletedId": "sch-1"
    }
  }
  ```

#### 5.5. Upload file & Phân tích bằng AI (Bước 1/2)
- **Nguồn FE**: `AiImportPage._onChangeFile()` (`lib/features/study/presentation/pages/ai_import_page.dart`)
- **Method & Path**: `POST /api/v1/study/ai-import/parse`
- **Auth**: Bearer Token
- **Content-Type**: `multipart/form-data`
- **Form Fields**:
  - `file`: Hỗ trợ định dạng `pdf`, `xlsx`, `xls`, `csv`, `ics`, `png`, `jpg`, `jpeg`.
  - `target`: `"SCHEDULE"` hoặc `"TRANSCRIPT"` (nút `"Nhập bảng điểm"` ở màn `GradesPage`).
  - `semester`: `"HK2 · 2025–2026"` (optional).
- **Response `200 OK`** (theo mock `StudyAiImportData`):
  ```json
  {
    "success": true,
    "data": {
      "importSessionId": "imp_20261205_9876",
      "fileName": "TKB_HK2_2026.png",
      "provider": "Gemini AI",
      "quota": {
        "remaining": 9,
        "limit": 10
      },
      "items": [
        {
          "tempIndex": 0,
          "valid": true,
          "isNew": true,
          "displayMeta": "Thứ 5 · 09:30 – 11:30 · B304",
          "date": "2026-12-05",
          "startTime": "09:30",
          "endTime": "11:30",
          "subjectName": "Phát triển ứng dụng di động",
          "courseCode": "IT4400",
          "classGroup": "KTPM2026",
          "room": "Phòng B304",
          "isExam": false
        },
        {
          "tempIndex": 1,
          "valid": true,
          "isNew": true,
          "displayMeta": "Thứ 5 · 13:30 – 15:30 · C102",
          "date": "2026-12-05",
          "startTime": "13:30",
          "endTime": "15:30",
          "subjectName": "An toàn và Bảo mật thông tin",
          "courseCode": "IT4410",
          "classGroup": "KTPM2026",
          "room": "Phòng C102",
          "isExam": false
        },
        {
          "tempIndex": 2,
          "valid": true,
          "isNew": true,
          "displayMeta": "Thứ 6 · 07:30 – 09:30 · A201",
          "date": "2026-12-06",
          "startTime": "07:30",
          "endTime": "09:30",
          "subjectName": "Cơ sở dữ liệu phân tán",
          "courseCode": "IT4420",
          "classGroup": "KTPM2026",
          "room": "Phòng A201",
          "isExam": false
        }
      ]
    }
  }
  ```
- **Error Cases**: `UNSUPPORTED_FILE_TYPE` (415), `AI_QUOTA_EXCEEDED` (429).

#### 5.6. Xác nhận lưu dữ liệu AI Import (Bước 2/2)
- **Nguồn FE**: `AiImportPage._onConfirm()` → `StudyCubit.importSchedules(...)`
- **Method & Path**: `POST /api/v1/study/ai-import/commit`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "importSessionId": "imp_20261205_9876",
    "semester": "HK2 · 2025–2026",
    "mode": "REPLACE",
    "selectedIndexes": [0, 1, 2]
  }
  ```
  - `semester`: `"HK2 · 2025–2026" | "HK1 · 2026–2027" | "HK Hè · 2026"`.
  - `mode`: `"REPLACE"` (`Thay thế cũ` — xóa các lịch học thường kỳ cũ của học kỳ, giữ lại lịch thi `isExam = true`) hoặc `"MERGE"` (`Gộp thêm mới`).
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "savedCount": 3,
      "replacedCount": 4,
      "schedules": []
    }
  }
  ```

#### 5.7. Lấy Bảng điểm, Tổng hợp GPA & Biểu đồ xu hướng
- **Nguồn FE**: `GradesPage`, `StudyState`, `StudyGradesData`, `StudySeedData`
- **Method & Path**: `GET /api/v1/study/grades`
- **Auth**: Bearer Token
- **Query Params**: `semester` (optional, VD `"HK2 · 2025–2026"`)
- **Response `200 OK`** (khớp toàn bộ dữ liệu mock của `GradesPage` & `GpaTrendChartCard`):
  ```json
  {
    "success": true,
    "data": {
      "semesterTitle": "Học kỳ 2 · 2025–2026",
      "summary": {
        "cumulativeGpa4": 3.68,
        "cumulativeGpa10": 8.52,
        "semesterGpa4": 3.75,
        "earnedCredits": 96,
        "totalProgramCredits": 132,
        "priorCredits": 90,
        "scaleLabel": "Tùy chỉnh (4.0)"
      },
      "semesterTrendPoints": [
        { "label": "HK1-24", "gpa": 3.42 },
        { "label": "HK2-24", "gpa": 3.55 },
        { "label": "HK1-25", "gpa": 3.61 },
        { "label": "HK2-25", "gpa": 3.75 }
      ],
      "courses": [
        {
          "id": "course-1",
          "code": "IT4420",
          "name": "Phát triển ứng dụng di động",
          "credits": 3,
          "score10": 9.2,
          "score4": 4.0,
          "letter": "A+",
          "pass": true,
          "includeInGpa": true,
          "source": "Nhập từ bảng điểm PDF (AI)",
          "components": [
            { "name": "Chuyên cần & Bài tập", "weightPercent": 10, "score": 10.0 },
            { "name": "Giữa kỳ & Thực hành", "weightPercent": 30, "score": 9.0 },
            { "name": "Thi cuối kỳ", "weightPercent": 60, "score": 9.2 }
          ]
        },
        {
          "id": "course-2",
          "code": "IT4120",
          "name": "Cơ sở dữ liệu phân tán",
          "credits": 3,
          "score10": 8.6,
          "score4": 3.7,
          "letter": "A",
          "pass": true,
          "includeInGpa": true,
          "source": "Nhập từ bảng điểm PDF (AI)",
          "components": [
            { "name": "Chuyên cần & Bài tập", "weightPercent": 10, "score": 9.0 },
            { "name": "Giữa kỳ & Thực hành", "weightPercent": 30, "score": 8.5 },
            { "name": "Thi cuối kỳ", "weightPercent": 60, "score": 8.6 }
          ]
        },
        {
          "id": "course-3",
          "code": "PE1020",
          "name": "Giáo dục thể chất 2",
          "credits": 1,
          "score10": 7.5,
          "score4": 3.0,
          "letter": "B",
          "pass": true,
          "includeInGpa": false,
          "source": "Nhập từ bảng điểm PDF (AI)",
          "components": [
            { "name": "Chuyên cần", "weightPercent": 30, "score": 8.0 },
            { "name": "Thực hành", "weightPercent": 70, "score": 7.3 }
          ]
        }
      ]
    }
  }
  ```

#### 5.8. Thêm môn học thủ công vào bảng điểm
- **Nguồn FE**: `AddCourseSheet` → `StudyCubit.addCourse(...)`
- **Method & Path**: `POST /api/v1/study/grades/courses`
- **Auth**: Bearer Token
- **Request Body**:
  ```json
  {
    "code": "IT4500",
    "name": "Trí tuệ nhân tạo",
    "credits": 3,
    "score10": 8.8,
    "semester": "HK2 · 2025–2026",
    "includeInGpa": true
  }
  ```
- **Response `201 Created`**: Trả về `course` mới tạo (kèm `score4`, `letter`, `components` mặc định `10%/30%/60%`) và `summary` GPA đã tính lại.

#### 5.9. Cập nhật điểm thành phần hoặc cờ tính GPA của môn học
- **Nguồn FE**: `GradesPage` (`toggleCourseInGpa`) & `GradeDetailPage` (`updateCourseDetail`)
- **Method & Path**: `PATCH /api/v1/study/grades/courses/{courseId}`
- **Auth**: Bearer Token
- **Request Body** (gửi 1 hoặc cả 2 trường):
  ```json
  {
    "includeInGpa": true,
    "components": [
      { "name": "Chuyên cần & Bài tập", "weightPercent": 10, "score": 10.0 },
      { "name": "Giữa kỳ & Thực hành", "weightPercent": 30, "score": 9.0 },
      { "name": "Thi cuối kỳ", "weightPercent": 60, "score": 9.2 }
    ]
  }
  ```
- **Validation Rules**: `score` của mỗi thành phần nằm trong `0.0 .. 10.0`, tổng `weightPercent > 0` (khuyến nghị `= 100`).
- **Response `200 OK`**: Trả về `course` đã quy đổi lại (`score10`, `score4`, `letter`, `pass`) và `summary` GPA mới.

#### 5.10. Xóa môn học khỏi bảng điểm
- **Nguồn FE**: `GradeDetailPage` → `StudyCubit.deleteCourse(id)`
- **Method & Path**: `DELETE /api/v1/study/grades/courses/{courseId}`
- **Auth**: Bearer Token
- **Response `200 OK`**: Trả về `deletedId` và `summary` GPA mới.

#### 5.11. Lấy cấu hình công thức GPA & Bảng quy đổi điểm chữ
- **Nguồn FE**: `GpaConfigPage`, `StudyGradingConfigData`, `StudySeedData`
- **Method & Path**: `GET /api/v1/study/gpa-config`
- **Auth**: Bearer Token
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "scalePreset": "CUSTOM",
      "scale": "4.0",
      "weightMode": "WEIGHTED_BY_CREDITS",
      "retakePolicy": "HIGHEST",
      "roundingDecimals": 2,
      "includeFailed": true,
      "rules": [
        { "minScore": 9.0, "letter": "A+", "scale4": 4.0, "pass": true },
        { "minScore": 8.5, "letter": "A", "scale4": 3.7, "pass": true },
        { "minScore": 4.0, "letter": "D", "scale4": 1.0, "pass": true },
        { "minScore": 0.0, "letter": "F", "scale4": 0.0, "pass": false }
      ]
    }
  }
  ```
  > *Các giá trị enum hợp lệ trong UI hiện tại*:
  > - `scalePreset`: `"CUSTOM"` | `"MOET"` (UI hiển thị `"BỘ GD&ĐT"`).
  > - `scale`: `"4.0"` | `"10.0"`.
  > - `weightMode`: `"WEIGHTED_BY_CREDITS"` | `"SIMPLE_AVERAGE"`.
  > - `retakePolicy`: `"HIGHEST"` | `"LATEST"`.
  > - `roundingDecimals`: `2` (`0.00`) | `1` (`0.0`).

#### 5.12. Lưu cấu hình công thức GPA & Tính lại toàn bộ bảng điểm
- **Nguồn FE**: `GpaConfigPage` → `StudyCubit.updateGpaConfig` / `addGpaRule` / `removeGpaRule`
- **Method & Path**: `PUT /api/v1/study/gpa-config`
- **Auth**: Bearer Token
- **Request Body**: Giống cấu trúc `data` ở `5.11 GET /api/v1/study/gpa-config` (`rules` phải có tối thiểu 1 phần tử, sắp xếp giảm dần theo `minScore`).
- **Response `200 OK`**: Trả về `config` đã lưu kèm `summary` GPA mới sau khi tính lại.

---

## 5. Các điểm cần chốt & đối chiếu kiến trúc với BE (Open Questions)

Khi so sánh tài liệu này với tài liệu BE sẵn có, cần xác nhận rõ 8 điểm kỹ thuật sau:

1. **Kiến trúc ký số Java Card / ECDSA P-256 khi thanh toán & quản trị thẻ**:
   - Trong `CardStrings` và `WalletStrings`, hệ thống mô tả *"Ký số ECDSA P-256 & Trừ ví Atomic"*, *"challenge 32-byte"*, *"TX Counter"*, *"Không lưu PIN trên thiết bị"*.
   - **Cần chốt với BE**: Khi thanh toán qua Mobile (`POST /payments/execute`), app chỉ gửi `pin` lên server (server/HSM/virtual card thực hiện ký) **hay** Mobile phải giao tiếp NFC APDU trực tiếp với thẻ vật lý để ký `challenge` rồi gửi `ecdsaSignature` lên BE?
2. **Luồng thanh toán QR 2 chiều**:
   - Hiện app có 2 chiều: (a) Sinh viên mở `CardCodeDialog` xuất mã QR động 60s (`PAY-SV20260001`) cho máy POS quét; (b) Sinh viên mở `QrScanPage` quét mã quầy POS (`CANTEEN-01`).
   - **Cần chốt với BE**: Khi POS quét QR ở chiều (a), BE có bắn **Push Notification / WebSocket / Polling** để Mobile tự mở biên lai `PaymentSuccessPage` không, hay chỉ cập nhật lịch sử giao dịch?
3. **Nạp tiền VietQR, MoMo/ZaloPay & Quầy tài chính**:
   - **Cần chốt với BE**: BE trả chuỗi EMVCo QR (`qrPayload`) để FE tự render bằng `qr_flutter`, hay trả URL ảnh QR của đối tác ngân hàng? Cơ chế cập nhật trạng thái nạp tiền là Webhook → Push/WebSocket hay FE polling `GET /wallet/top-ups/{txCode}/status` mỗi X giây?
   - Hiện tại `ewallet` (MoMo/ZaloPay) và `counter` (Quầy tài chính) đang xác nhận giả lập; cần kiểm tra BE đã tích hợp cổng thanh toán nào ở giai đoạn hiện tại.
4. **Đăng nhập NFC / Biometric (`POST /auth/nfc-biometric`)**:
   - **Cần chốt với BE**: Sinh trắc học trên thiết bị sẽ dùng lại `refreshToken` lưu trong Secure Storage (không cần API riêng) hay BE có endpoint đăng nhập riêng bằng NFC UID / Challenge?
5. **Nơi tính toán GPA (`Source of Truth`)**:
   - Hiện tại `StudyState` đang tự tính `computedGpa4`, `computedGpa10`, `computedSemesterGpa4` trên client dựa vào `gpaRules`.
   - **Cần chốt với BE**: BE là nơi tính và trả về kết quả cuối cùng sau mỗi `PATCH /courses/{id}` hoặc `PUT /gpa-config`, hay FE tính preview và BE chỉ lưu raw scores + config?
6. **AI Import (`SCHEDULE` và `TRANSCRIPT`)**:
   - Hiện nút `"Nhập bảng điểm"` trên `GradesPage` đang trỏ chung sang `AiImportPage`.
   - **Cần chốt với BE**: API AI Import xử lý **đồng bộ** (upload → chờ 2–10s → trả JSON preview) hay **bất đồng bộ** (trả `jobId` rồi FE polling), và endpoint parse bảng điểm (`TRANSCRIPT`) có dùng chung API với parse thời khóa biểu (`SCHEDULE`) không?
7. **Nén & Resize ảnh thẻ (180×240 px, ≤ 15 KB)**:
   - UI hứa hẹn *"Hệ thống tự động thu gọn về 180×240 và nén dưới 15 KB trước khi lưu vào chip"*.
   - **Cần chốt với BE**: Việc nén/crop thực hiện trước trên Mobile bằng thư viện nén ảnh trước khi upload, hay Mobile upload ảnh gốc và BE xử lý resize/nén?
8. **Quy chuẩn Payload thực tế của BE (`camelCase` vs `snake_case`, Envelope & Pagination)**:
   - Kiểm tra tài liệu BE xem key JSON dùng `camelCase` hay `snake_case`, cấu trúc bọc `data`/`error` và field phân trang (`page`/`limit` hay `pageNumber`/`pageSize`) để triển khai tầng `lib/core/network/` đồng nhất.
