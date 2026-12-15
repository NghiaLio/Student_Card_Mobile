# Smart Card Backend — Tài liệu API Đầy đủ cho Mobile (Sinh viên & POS/Reader)

**Phiên bản:** `v2.1 (Unified Mobile Integration)`  
**Base URL (Android Emulator):** `http://10.0.2.2:9090`  
**Base URL (iOS Simulator / Local):** `http://localhost:9090`  
**Base URL (Ngrok cho thiết bị thật):** `<ngrok_url>` *(kèm header `ngrok-skip-browser-warning: true`)*  
**Content-Type mặc định:** `application/json; charset=utf-8` *(riêng các API import file dùng `multipart/form-data`, field `file`)*

> **Quy ước chung:**
> - Toàn bộ key JSON sử dụng `snake_case`, trả về trực tiếp object/array (không bọc wrapper `{"success": true, "data": ...}`).
> - Tiền tệ (`VND`) là số nguyên `int64` (VD: `475000`, `25000`).
> - Mọi lỗi HTTP `4xx`/`5xx` trả về JSON `{"error": "<thông báo>"}`. Riêng `POST /api/cards/{cardId}/verify-pin` khi sai PIN trả HTTP `401` kèm JSON cấu trúc chi tiết (`attempts_left`, `blocked`, `temp_locked`, `pin_locked_until`, `retry_after_sec`, `status_word`, `message`).

---

## 1. Xác thực (`Auth`)

### 1.1. Đăng nhập (`POST /api/auth/login`)
Hỗ trợ đăng nhập bằng `email` hoặc `identifier` (Email trường hoặc Mã sinh viên như `SV20260001`).

```json
// Request
{
  "identifier": "SV20260001",
  "password": "password123"
}

// Response 200 OK
{
  "user": {
    "id": "u-uuid",
    "email": "sv01@school.edu.vn",
    "full_name": "Nguyễn Văn A",
    "status": "ACTIVE"
  },
  "student": {
    "id": "st-uuid",
    "student_code": "SV20260001",
    "faculty": "CNTT",
    "major": "Kỹ thuật phần mềm",
    "class_name": "KTPM2026",
    "academic_year": "2026-2030",
    "status": "ACTIVE",
    "primary_card_id": "card-uuid"
  },
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "refresh_token": "rt-uuid",
  "token_type": "Bearer",
  "expires_in": 3600
}
```

### 1.2. Làm mới Token (`POST /api/auth/refresh`)
```json
// Request
{ "refresh_token": "rt-uuid" }

// Response 200 OK — trả về cấu trúc giống /api/auth/login (cấp access_token & refresh_token mới)
```

### 1.3. Đăng nhập nhanh NFC / Sinh trắc học (`POST /api/auth/nfc-biometric`)
```json
// Request (Biometric dùng refresh_token đã lưu, hoặc NFC dùng serial thẻ)
{
  "mode": "BIOMETRIC",
  "refresh_token": "rt-uuid",
  "nfc_card_serial": "261205..."
}

// Response 200 OK — trả về cấu trúc giống /api/auth/login
```

### 1.4. Quên mật khẩu (`POST /api/auth/forgot-password`)
```json
// Request
{ "email": "sv01@school.edu.vn" }

// Response 200 OK
{
  "message": "Đã gửi hướng dẫn khôi phục tới sv01@school.edu.vn",
  "masked_email": "sv***@school.edu.vn"
}
```

### 1.5. Đăng xuất (`POST /api/auth/logout`)
- **Request:** `{ "refresh_token": "rt-uuid" }`
- **Response:** `204 No Content`

---

## 2. Lấy Danh sách Thẻ, Ví & Lịch sử Cơ bản

- **Danh sách thẻ của sinh viên:** `GET /api/card-lifecycle?student_id={studentId}`
- **Thông tin ví sinh viên:** `GET /api/wallets?student_id={studentId}`
  ```json
  // Response 200 OK
  {
    "id": "wallet-uuid",
    "student_id": "st-uuid",
    "currency": "VND",
    "status": "ACTIVE",
    "balance": 475000,
    "created_at": "2026-12-01T08:00:00Z",
    "updated_at": "2026-12-06T14:20:00Z"
  }
  ```
- **Lịch sử giao dịch ví (Sổ cái):** `GET /api/wallets/{walletId}/transactions?limit=30`
- **Lịch sử thanh toán bằng thẻ:** `GET /api/payments/student/{studentId}?limit=30`

---

## 3. Luồng Quẹt thẻ KHÔNG cần PIN (Tap Card & QR Thẻ)

### 3.1. Đọc dữ liệu công khai trên thẻ
- `POST /api/cards/{cardId}/read` *(hoặc `GET /api/card-lifecycle/{cardId}/card-data`)*
- **Response `200 OK`:**
```json
{
  "card_id": "7ccf6e11-0a41-42b9-9a23-123456789abc",
  "student_id": "SV20260001",
  "card_state": "ACTIVE",
  "profile": {
    "student_code": "SV20260001",
    "full_name": "Nguyễn Văn A",
    "email": "a@school.edu.vn",
    "faculty": "CNTT",
    "major": "Kỹ thuật phần mềm",
    "class_name": "KTPM2026",
    "academic_year": "2026-2030",
    "card_serial": "2612054981920001"
  },
  "photo_bytes": 8420,
  "photo_base64": "/9j/4AAQSkZJRgABAQ...",
  "key_generated": true,
  "pin_initialized": true,
  "pin_tries_remaining": 9,
  "transaction_counter": 5
}
```
> **Hiển thị ảnh trên Mobile:** Ghép prefix `data:image/jpeg;base64,` + `photo_base64` (hoặc decode Base64 trực tiếp sang `Uint8List` / `Bitmap` / `UIImage`).

### 3.2. Kiểm tra trạng thái & năng lực mật mã trên chip
- `GET /api/card-lifecycle/{cardId}/on-card-status` → trả về `card_status`, `pin_status`, `transaction_counter`, `capabilities`.

### 3.3. Sinh mã QR thanh toán động 60s & Barcode thẻ (`POST /api/cards/{cardId}/payment-qr`)
Dùng cho màn hình xuất mã QR/Barcode của sinh viên để máy POS/thư viện quét.
- **Request:** `{}` *(body rỗng)*
- **Response `200 OK`:**
```json
{
  "card_id": "7ccf6e11-0a41-42b9-9a23-123456789abc",
  "student_id": "st-uuid",
  "student_code": "SV20260001",
  "qr_payload": "PAY-SV20260001-A1B2C3D4E5F60708",
  "ttl_seconds": 60,
  "expires_at": "2026-12-06T14:21:00Z",
  "barcode_payload": "SV20260001",
  "barcode_format": "CODE128"
}
```

---

## 4. Luồng Xác thực PIN & Quản lý Thẻ Cá nhân (Bắt buộc PIN)

> **Bảo mật Mobile:** Tuyệt đối không lưu PIN vào `SharedPreferences`/`Keychain`/log. Luôn yêu cầu người dùng nhập PIN khi cần xem dữ liệu nhạy cảm, sửa thông tin, hoặc thanh toán.

### 4.1. Xác thực PIN (`POST /api/cards/{cardId}/verify-pin`)
Chính sách **6 chữ số, 3 đợt × 3 lần = 9 lần thử** & Bắt buộc đổi PIN lần đầu:
```json
// Request (bắt buộc đúng 6 chữ số 0-9)
{ "pin": "246810" }

// Response 200 OK (Đúng PIN)
{
  "success": true,
  "attempts_left": 9,
  "blocked": false,
  "must_change_pin": true,
  "status_word": "9000"
}

// Response 401 Unauthorized (Sai PIN — SW=63Cx, tối đa 9 lần)
{
  "success": false,
  "attempts_left": 8,
  "blocked": false,
  "temp_locked": false,
  "status_word": "63C8",
  "message": "Sai mã PIN, còn 8 lần thử"
}

// Response 401 Unauthorized (Đợt 1 còn 6 lần → khóa 5 phút; Đợt 2 còn 3 lần → khóa 15 phút)
{
  "success": false,
  "attempts_left": 6,
  "blocked": false,
  "temp_locked": true,
  "pin_locked_until": "2026-12-06T15:05:00Z",
  "retry_after_sec": 300,
  "status_word": "63C6",
  "message": "Sai mã PIN, còn 6 lần thử — tạm khóa 5 phút"
}

// Response 401 Unauthorized (Sai lần thứ 9 — SW=6983 khóa cứng)
{
  "success": false,
  "attempts_left": 0,
  "blocked": true,
  "status_word": "6983",
  "message": "PIN đã bị khóa cứng (hết 9 lần thử sai — chỉ Admin mới có thể mở khóa)"
}
```
> **Bắt buộc đổi PIN lần đầu:** Nếu `must_change_pin: true` (hoặc gặp lỗi `9A0D SW_PIN_CHANGE_REQUIRED` khi thanh toán), Mobile phải điều hướng người dùng gọi `POST /api/cards/{cardId}/change-pin` trước khi cho phép thanh toán.

### 4.2. Xem chi tiết thẻ từ DB (`POST /api/cards/{cardId}/details`)
```json
// Request
{ "pin": "246810" }

// Response 200 OK
{
  "card_id": "...",
  "card_serial": "261205...",
  "student_id": "...",
  "student_code": "SV20260001",
  "full_name": "Nguyễn Văn A",
  "status": "ACTIVE",
  "last_tx_counter": 5,
  "pin_tries_remaining": 9,
  "must_change_pin": false
}
```

### 4.3. Đổi mã PIN (`POST /api/cards/{cardId}/change-pin`)
```json
// Request (bắt buộc đúng 6 chữ số 0-9, không trùng old_pin, không dùng PIN yếu 000000/111111/123456/654321)
{ "old_pin": "246810", "new_pin": "482917" }
// Response: 204 No Content
```

### 4.4. Cập nhật hồ sơ trên thẻ (`PUT /api/cards/{cardId}/profile`)
Tự động merge với các trường hiện có trên thẻ (hỗ trợ thêm `card_serial` — tag TLV `0x08`):
```json
// Request (chỉ cần truyền các trường muốn đổi)
{
  "pin": "482917",
  "profile": {
    "email": "newmail@school.edu.vn",
    "class_name": "KTPM2026B",
    "major": "Kỹ thuật phần mềm",
    "card_serial": "2612054981920001"
  }
}
// Response: 204 No Content
```

### 4.5. Cập nhật / Xóa ảnh thẻ
- **Cập nhật ảnh:** `PUT /api/cards/{cardId}/photo`
  - Request: `{ "pin": "482917", "photo_base64": "<base64 JPEG hoặc PNG>" }`
  - Backend tự resize về ≤ `180×240` và nén JPEG `≤ 15 KB`.
  - Response `200 OK`: `{ "photo_bytes": 9120 }`
- **Xóa ảnh:** `DELETE /api/cards/{cardId}/photo`
  - Request: `{ "pin": "482917" }` → `204 No Content`

---

## 5. Ví & Nạp tiền (`Wallet Top-Up`)

### 5.1. Lấy cấu hình nạp tiền (`GET /api/wallets/top-up-config`)
```json
// Response 200 OK
{
  "min_amount": 10000,
  "max_amount": 5000000,
  "presets": [100000, 200000, 500000, 1000000],
  "fee": 0,
  "methods": [
    { "code": "vietqr", "label": "Chuyển khoản VietQR 24/7", "enabled": true },
    { "code": "ewallet", "label": "Ví MoMo / ZaloPay", "enabled": true },
    { "code": "counter", "label": "Quầy tài chính trường", "enabled": true }
  ]
}
```

### 5.2. Tạo đơn nạp tiền (`POST /api/wallets/{walletId}/top-ups`)
Hỗ trợ `idempotency_key` trong body hoặc header `X-Idempotency-Key`.
```json
// Request
{
  "amount": 200000,
  "method": "vietqr",
  "idempotency_key": "topup-uuid-001"
}

// Response 201 Created
{
  "tx_code": "TOPUP-261206-A1B2C3",
  "wallet_id": "wallet-uuid",
  "method": "vietqr",
  "amount": 200000,
  "fee": 0,
  "status": "PENDING",
  "expires_in_seconds": 900,
  "expires_at": "2026-12-06T14:35:00Z",
  "qr_payload": "VIETQR|BIDV|21510008899012|200000|NAPVI TOPUP-261206-A1B2C3|V1",
  "bank_transfer": {
    "bank_name": "BIDV · CN Đại học",
    "bank_bin": "970418",
    "account_number": "21510008899012",
    "account_holder": "TRUONG DH CONG NGHE",
    "transfer_content": "NAPVI TOPUP-261206-A1B2C3"
  }
}
```
> *Ghi chú:* Với `method: "ewallet"`, response trả thêm `ewallet_redirect_url`; với `method: "counter"`, response trả thêm `counter_receipt_code`.

### 5.3. Kiểm tra trạng thái / Xác nhận / Tạo lại mã nạp tiền
- **Kiểm tra trạng thái (Polling):** `GET /api/wallets/top-ups/{txCode}/status`
  ```json
  // Response 200 OK
  {
    "tx_code": "TOPUP-261206-A1B2C3",
    "status": "COMPLETED",
    "amount": 200000,
    "balance_after": 675000,
    "completed_at": "2026-12-06T14:24:10Z"
  }
  ```
  *Giá trị `status`:* `PENDING` | `COMPLETED` | `EXPIRED`.
- **Xác nhận hoàn tất nạp tiền:** `POST /api/wallets/top-ups/{txCode}/confirm` → Cộng ví, ghi sổ cái kế toán kép, trả về `status: "COMPLETED"` kèm `balance_after`.
- **Tạo lại QR mới khi hết hạn:** `POST /api/wallets/top-ups/{txCode}/regenerate` → Gia hạn thêm 15 phút và cấp lại `qr_payload`.

---

## 6. Luồng Thanh toán POS (Resolve QR + Ký ECDSA P-256 + Trừ ví Atomic)

### 6.1. Tra cứu đơn hàng từ mã QR / Mã quầy POS (`POST /api/payments/resolve`)
```json
// Request
{
  "raw_code": "CANTEEN-01",
  "card_id": "card-uuid"
}

// Response 200 OK
{
  "order_id": "pos-20261206-a1b2c3",
  "pos_code": "CANTEEN-01",
  "merchant_code": "CANTEEN-01",
  "merchant_name": "Cơm trưa căn tin",
  "amount": 25000,
  "currency": "VND",
  "next_tx_counter": 6,
  "expires_at": "2026-12-06T14:25:00Z"
}
```
> *Các mã POS mặc định hỗ trợ:* `CANTEEN-01` (25.000đ), `LIBRARY-POS` (12.000đ), `CAFE-CAMPUS` (35.000đ), `PARKING-A1` (60.000đ), và các mã QR động `PAY-...`. Mã không tồn tại trả HTTP `404`.

### 6.2. Thực hiện thanh toán Atomic (`POST /api/payments/execute`)
Backend tự thực hiện trọn vẹn: tạo giao dịch, sinh challenge CSPRNG 32B, xác thực PIN, ký trên thẻ (`SIGN_TRANSACTION`), verify chữ ký ECDSA P-256 & counter, trừ ví và ghi sổ cái trong 1 lần gọi.
Hỗ trợ `idempotency_key` trong body hoặc header `X-Idempotency-Key`, và chấp nhận `merchant_code` hoặc `pos_code`.

```json
// Request
{
  "student_id": "<student_uuid>",
  "card_id": "<card_uuid>",
  "amount": 25000,
  "currency": "VND",
  "merchant_code": "CANTEEN-01",
  "description": "Cơm trưa căn tin",
  "idempotency_key": "pos-order-20261206-0001",
  "pin": "482917"
}

// Response 200 OK
{
  "payment": {
    "id": "...",
    "student_id": "...",
    "card_id": "...",
    "wallet_id": "...",
    "amount": 25000,
    "currency": "VND",
    "merchant_code": "CANTEEN-01",
    "status": "COMPLETED",
    "idempotency_key": "pos-order-20261206-0001",
    "completed_at": "2026-12-06T14:20:00Z"
  },
  "counter": 6,
  "signature": "A1B2C3...",
  "verified": true,
  "wallet_balance": 450000
}
```

> **Quy tắc Retry & Idempotency cho Mobile:**
> - Luôn sinh `idempotency_key` duy nhất cho mỗi đơn hàng (UUID v4).
> - **Tuyệt đối không tự động retry mù** khi nhận lỗi timeout / `503` — hãy gọi `GET /api/payments/student/{studentId}` kiểm tra trạng thái đơn trước khi yêu cầu khách quẹt lại.

---

## 7. Bảng Xử lý Lỗi Hiển thị UI cho Mobile

| Tình huống / Nội dung lỗi | Gợi ý hiển thị cho người dùng |
| :--- | :--- |
| `63C8`..`63C1` (`WRONG_PIN`) | "Mã PIN không đúng, còn X lần thử." |
| `temp_locked: true` | "Bạn đã nhập sai nhiều lần, thẻ tạm khóa trong 5 phút (hoặc 15 phút). Thử lại sau `retry_after_sec` giây." |
| `6983` (`SW_AUTH_BLOCKED`) | "Thẻ đã bị khóa cứng do nhập sai 9 lần. Vui lòng liên hệ Phòng Công tác Sinh viên để Admin mở khóa." |
| `9A06` (`SW_INVALID_PIN_FORMAT`) | "PIN phải gồm đúng 6 chữ số, không trùng PIN cũ và không dùng PIN yếu (`123456`, `000000`, `111111`, `654321`)." |
| `9A0D` (`SW_PIN_CHANGE_REQUIRED`) | "Bạn cần đổi mã PIN mặc định lần đầu trước khi thực hiện thanh toán." |
| `9A02` (`SW_CARD_BLOCKED`) | "Thẻ đang bị tạm khóa." |
| `9A03` (`SW_CARD_TERMINATED`) | "Thẻ đã bị hủy hiệu lực." |
| `9A08` (`SW_COUNTER_OVERFLOW`) | "Thẻ đã đạt giới hạn giao dịch tối đa, vui lòng cấp phát thẻ mới." |
| `insufficient balance` | "Số dư ví không đủ để thực hiện giao dịch." |
| `pos_not_found` (`404`) | "Mã quầy POS hoặc mã QR thanh toán không hợp lệ." |
| `429` / `503` | "Hệ thống đang bận, vui lòng thử lại sau giây lát." |

---

## 8. Không gian Học tập Cá nhân, AI Import & Home Dashboard

### 8.1. Home Dashboard Aggregator (`GET /api/students/{studentId}/dashboard`)
Trả về gộp trong 1 request: `student`, `card` (thẻ đang hoạt động), `wallet`, `gpa`, `next_class` (lịch học tiếp theo), `next_exam` (lịch thi gần nhất), `quick_links` (danh sách WebView links đang bật).

### 8.2. Thời khóa biểu (`student_schedules`)
- **Lấy TKB:** `GET /api/students/{studentId}/schedules?semester=&academic_year=`
- **Lịch học tiếp theo:** `GET /api/students/{studentId}/schedules/next` → `{ "next_class": ... }`
- **Thêm / Sửa / Xóa tay:**
  - `POST /api/students/{studentId}/schedules`
  - `PUT /api/students/{studentId}/schedules/{scheduleId}`
  - `DELETE /api/students/{studentId}/schedules/{scheduleId}`
  ```json
  // Schema StudentSchedule
  {
    "semester": "HK2",
    "academic_year": "2025-2026",
    "course_code": "IT4420",
    "course_name": "Phát triển ứng dụng di động",
    "day_of_week": 5,
    "start_time": "09:30",
    "end_time": "11:30",
    "room": "Phòng B304",
    "lecturer": "GV Trần Minh",
    "start_date": "2026-02-01",
    "end_date": "2026-06-15",
    "note": ""
  }
  ```
- **Upload & Import (2 bước Preview → Commit):**
  - `POST /api/students/{studentId}/schedules/import` *(multipart/form-data, field `file`; hỗ trợ `.csv`, `.xlsx`, `.ics`, và tự động fallback sang **Gemini AI** cho `.txt` / `.pdf` / ảnh `.png`, `.jpg`, `.webp`; thêm `?use_ai=true` để ép dùng AI)*
  - `POST /api/students/{studentId}/schedules/import/commit`
    ```json
    { "semester": "HK2", "academic_year": "2025-2026", "strategy": "replace", "rows": [...] }
    ```

### 8.3. Lịch thi (`student_exams`)
- **Danh sách lịch thi:** `GET /api/students/{studentId}/exams?upcoming=true`
- **Thêm / Sửa / Xóa:** `POST / PUT / DELETE /api/students/{studentId}/exams[/{examId}]`
  ```json
  // Schema StudentExam
  {
    "semester": "HK2",
    "academic_year": "2025-2026",
    "course_code": "IT4120",
    "course_name": "Cơ sở dữ liệu phân tán",
    "exam_type": "FINAL",
    "exam_date": "2026-12-12",
    "start_time": "07:30",
    "duration_min": 90,
    "room": "Phòng A201",
    "seat_number": "18",
    "note": ""
  }
  ```
- **Import (CSV / XLSX / AI Fallback PDF & Ảnh):**
  - `POST /api/students/{studentId}/exams/import` → Preview
  - `POST /api/students/{studentId}/exams/import/commit` → Lưu

### 8.4. Điểm thi, GPA, Xu hướng GPA & Hệ quy chuẩn
- **Danh sách điểm:** `GET /api/students/{studentId}/grades?semester=&academic_year=`
- **Thêm / Sửa / Xóa:**
  - `POST /api/students/{studentId}/grades`
  - `PUT /api/students/{studentId}/grades/{gradeId}` *(hỗ trợ bật/tắt `exclude_from_gpa`)*
  - `DELETE /api/students/{studentId}/grades/{gradeId}`
- **Import bảng điểm (CSV / XLSX / AI Fallback PDF & Ảnh):**
  - `POST /api/students/{studentId}/grades/import` → Preview (gắn cờ `action`: `NEW` | `UPDATE` | `SKIP_OFFICIAL`)
  - `POST /api/students/{studentId}/grades/import/commit` → Lưu & tính lại GPA
- **Xem GPA tổng hợp:** `GET /api/students/{studentId}/gpa` *(trả về `cumulative_gpa`, `semester_gpa`, `scale4_gpa`, `scale10_gpa`, `credits_earned`, `credits_total`)*
- **Xem xu hướng GPA theo từng học kỳ:** `GET /api/students/{studentId}/gpa/trend`
  ```json
  // Response 200 OK
  [
    {
      "label": "HK1-25",
      "semester": "HK1",
      "academic_year": "2025-2026",
      "gpa4": 3.61,
      "gpa10": 8.42,
      "credits": 18
    }
  ]
  ```
- **Cấu hình hệ quy chuẩn & công thức tính GPA:**
  - `GET /api/students/{studentId}/grading-config`
  - `PUT /api/students/{studentId}/grading-config` *(lưu xong tự động tính lại toàn bộ điểm chữ & GPA)*
    ```json
    {
      "preset_name": "CUSTOM",
      "scale_rules": [
        { "min_score": 9.0, "letter": "A+", "gpa_point": 4.0, "is_passing": true },
        { "min_score": 8.5, "letter": "A",  "gpa_point": 3.7, "is_passing": true },
        { "min_score": 4.0, "letter": "D",  "gpa_point": 1.0, "is_passing": true },
        { "min_score": 0.0, "letter": "F",  "gpa_point": 0.0, "is_passing": false }
      ],
      "gpa_scale": "4.0",
      "weighting_mode": "WEIGHTED_BY_CREDITS",
      "failed_policy": "INCLUDE_FAILED",
      "retake_policy": "HIGHEST",
      "rounding_decimals": 2
    }
    ```

### 8.5. Điểm danh (`student_attendance`)
- `POST /api/students/{studentId}/attendance`
- `GET /api/students/{studentId}/attendance?from=YYYY-MM-DD&to=YYYY-MM-DD&limit=50`
- `GET /api/students/{studentId}/attendance/summary?from=YYYY-MM-DD&to=YYYY-MM-DD`

### 8.6. Cổng thông tin & WebView Links (`campus_links`)
- **Mobile lấy danh sách link đang bật:** `GET /api/campus-links?category=` (`ACADEMIC`, `NEWS`, `LIBRARY`, `SCHOLARSHIP`, `SUPPORT`)
- **Admin quản trị link:** `POST /api/admin/campus-links`, `PUT / DELETE /api/admin/campus-links/{linkId}`

> **Cấu hình Gemini AI trên Backend:** Đặt biến môi trường `GEMINI_API_KEY` (và tùy chọn `GEMINI_MODEL`, mặc định `gemini-2.5-flash`). Mỗi sinh viên có hạn mức mặc định **10 lượt AI parse/ngày**.
