# Hợp đồng API Chung FE (Mobile Flutter) ↔ BE (Go Smart Card Server)

**Phiên bản:** `v2.1 (Unified Integration Contract)`  
**Mục đích:** Tài liệu chuẩn duy nhất dùng để ghép nối ứng dụng **Student Card Mobile (Flutter)** với **Smart Card Backend (Go)** sau khi đã đồng bộ và bổ sung đầy đủ các endpoint còn thiếu.

> [!IMPORTANT]
> **Từ Phase 5 (Payment Gateway), các mục Wallet/Payment trong tài liệu này được thay thế/bổ sung bởi [INTEGRATION_GUIDE_MOBILE_WEB.md](INTEGRATION_GUIDE_MOBILE_WEB.md)** (nạp VietQR dùng `NAPVI TX...`, STOMP realtime, hoàn tiền, khóa ví, bảng lỗi PG). Các phần Auth/Card/Study giữ nguyên.

---

## 1. Quy ước Chung (Global Conventions)

### 1.1. Base URL & Headers
- **Android Emulator:** `http://10.0.2.2:9090`
- **iOS Simulator / Local:** `http://localhost:9090`
- **Thiết bị thật qua Ngrok:** `https://<ngrok-domain>` *(bắt buộc kèm header `ngrok-skip-browser-warning: true`)*
- **Content-Type mặc định:** `application/json; charset=utf-8` *(riêng các API import file TKB/Lịch thi/Bảng điểm dùng `multipart/form-data`, field `file`)*
- **Idempotency:** Hỗ trợ truyền `idempotency_key` trong JSON body hoặc header `X-Idempotency-Key` cho `POST /api/payments/execute` và `POST /api/wallets/{walletId}/top-ups`.

### 1.2. Quy ước Payload & Format Dữ liệu
- **Naming Convention:** Toàn bộ JSON key dùng `snake_case`.
- **Response Envelope:** BE trả trực tiếp JSON object/array (không bọc wrapper `{"success": true, "data": ...}`).
- **Tiền tệ (VND):** Số nguyên `int64` (VD: `475000`, `25000`). FE tự format hiển thị.
- **Timestamp:** `ISO-8601` (VD: `"2026-12-06T14:20:00Z"`).
- **Ảnh thẻ:** Giao tiếp qua chuỗi Base64 (`photo_base64`), không dùng `multipart` hay `photoUrl`.

### 1.3. Quy ước Lỗi
- Mọi lỗi HTTP `4xx`/`5xx` trả JSON:
  ```json
  { "error": "<thông báo lỗi>" }
  ```
- **Ngoại lệ duy nhất:** `POST /api/cards/{cardId}/verify-pin` khi sai PIN trả HTTP `401` kèm JSON cấu trúc có `attempts_left`, `blocked`, `temp_locked`, `pin_locked_until`, `retry_after_sec`, `status_word`, `message`.

---

## 2. Ma trận Ghép nối Nhanh FE ↔ BE

| Phân hệ | Màn hình / Cubit FE | Method & Endpoint BE | Ghi chú đồng bộ |
|---|---|---|---|
| **Auth** | `LoginForm` (`AuthCubit.login`) | `POST /api/auth/login` | Hỗ trợ `email` hoặc `identifier` (MSSV); trả `access_token`, `refresh_token`, `user`, `student` (`primary_card_id`) |
| **Auth** | Dio `AuthInterceptor` | `POST /api/auth/refresh` | Làm mới `access_token` & `refresh_token` |
| **Auth** | `LoginAuthSheets` (NFC/Bio) | `POST /api/auth/nfc-biometric` | Hỗ trợ `mode: "BIOMETRIC"` (kèm `refresh_token`) hoặc `mode: "NFC"` (`nfc_card_serial`) |
| **Auth** | `LoginAuthSheets` (Quên MK) | `POST /api/auth/forgot-password` | Validate email, trả `message` + `masked_email` |
| **Auth** | `AuthCubit.logout` | `POST /api/auth/logout` | Body `{"refresh_token": "..."}` → `204 No Content` |
| **Home** | `DashboardCubit` | `GET /api/students/{studentId}/dashboard` | Gộp `student`, `card`, `wallet`, `gpa`, `next_class`, `next_exam`, `quick_links` |
| **Home** | `CampusLinksCard` | `GET /api/campus-links?category=` | Lọc `ACADEMIC`, `NEWS`, `LIBRARY`, `SCHOLARSHIP`, `SUPPORT` |
| **Card** | `CardPage` (Lấy danh sách thẻ) | `GET /api/card-lifecycle?student_id={studentId}` | Lấy danh sách thẻ theo `student_id` |
| **Card** | `CardPage` (Đọc chip không PIN) | `POST /api/cards/{cardId}/read` | Trả `profile` (gồm `card_serial`), `photo_base64`, `pin_tries_remaining`, `transaction_counter` |
| **Card** | `CardPage` (Trạng thái chip) | `GET /api/card-lifecycle/{cardId}/on-card-status` | Trả `card_status`, `pin_status`, `capabilities` |
| **Card** | `CardCodeDialog` (QR 60s + Barcode) | `POST /api/cards/{cardId}/payment-qr` | Trả `qr_payload`, `ttl_seconds: 60`, `expires_at`, `barcode_payload` |
| **Card** | `PinVerifyPage` (`verifyPin`) | `POST /api/cards/{cardId}/verify-pin` | Kiểm tra PIN 6 số, xử lý 3 đợt khóa (5p / 15p / khóa cứng) & `must_change_pin` |
| **Card** | `CardPage` (Chi tiết có PIN) | `POST /api/cards/{cardId}/details` | Body `{"pin": "..."}` |
| **Card** | `PinChangePage` (`changePin`) | `POST /api/cards/{cardId}/change-pin` | Body `{"old_pin", "new_pin"}` → `204 No Content` |
| **Card** | `CardProfilePage` (`updateProfile`) | `PUT /api/cards/{cardId}/profile` | Body `{"pin", "profile": {...}}` → `204 No Content` |
| **Card** | `CardPhotoPage` (`updatePhoto`) | `PUT /api/cards/{cardId}/photo` | Body `{"pin", "photo_base64"}` → `{"photo_bytes": ...}` |
| **Card** | `CardPhotoPage` (`deletePhoto`) | `DELETE /api/cards/{cardId}/photo` | Body `{"pin"}` → `204 No Content` |
| **Wallet** | `WalletPage` (Thông tin ví) | `GET /api/wallets?student_id={studentId}` | Trả `id`, `balance`, `currency`, `status` |
| **Wallet** | `WalletTopUpPage` (Cấu hình nạp) | `GET /api/wallets/top-up-config` | Trả `min_amount`, `max_amount`, `presets`, `fee`, `methods` |
| **Wallet** | `WalletPage` (Lịch sử ví) | `GET /api/wallets/{walletId}/transactions?limit=30` | Trả danh sách `LedgerEntry` |
| **Wallet** | `WalletPage` (Thanh toán thẻ) | `GET /api/payments/student/{studentId}?limit=30` | Trả danh sách `PaymentRequest` |
| **Wallet** | `WalletTopUpPage` (Tạo đơn nạp) | `POST /api/wallets/{walletId}/top-ups` | Tạo đơn VietQR / MoMo / Quầy (`PENDING`, TTL 15p) |
| **Wallet** | `WalletVietQrPage` (Kiểm tra) | `GET /api/wallets/top-ups/{txCode}/status` | Trả `status` (`PENDING`/`COMPLETED`/`EXPIRED`), `balance_after` |
| **Wallet** | `WalletVietQrPage` (Xác nhận nạp) | `POST /api/wallets/top-ups/{txCode}/confirm` | Cộng ví + ghi sổ cái, chuyển `COMPLETED` |
| **Wallet** | `WalletVietQrPage` (Tạo lại QR) | `POST /api/wallets/top-ups/{txCode}/regenerate` | Làm mới `qr_payload` và `expires_at` (+15p) |
| **Payment** | `QrScanPage` (`preparePayment`) | `POST /api/payments/resolve` | Resolve `raw_code` (`CANTEEN-01`, `PAY-...`) ra `order_id`, `amount`, `merchant_name` |
| **Payment** | `PaymentConfirmPage` (`executePayment`) | `POST /api/payments/execute` | BE tự sinh challenge, verify PIN, ký ECDSA P-256, trừ ví atomic |
| **Study** | `StudyPage` (TKB & Lịch thi) | `GET /api/students/{studentId}/schedules` & `GET /api/students/{studentId}/exams` | FE gọi 2 endpoint và gộp theo cờ `isExam` |
| **Study** | `ScheduleFormPage` (CRUD) | `POST/PUT/DELETE /api/students/{studentId}/schedules[/{scheduleId}]` & `/exams[/{examId}]` | Tách endpoint theo lịch học / lịch thi |
| **Study** | `AiImportPage` (Preview) | `POST /api/students/{studentId}/{schedules\|exams\|grades}/import` | `multipart/form-data` (`file`), hỗ trợ CSV/XLSX/ICS + Gemini AI fallback (10 lượt/ngày) |
| **Study** | `AiImportPage` (Commit) | `POST /api/students/{studentId}/{schedules\|exams\|grades}/import/commit` | Lưu dữ liệu đã duyệt (`strategy: "replace"` \| `"merge"`) |
| **Study** | `GradesPage` (Điểm & GPA) | `GET /api/students/{studentId}/grades`, `GET .../gpa`, `GET .../gpa/trend` | Tách danh sách điểm, tổng hợp GPA, và xu hướng GPA theo học kỳ |
| **Study** | `AddCourseSheet` / `GradeDetailPage` | `POST/PUT/DELETE /api/students/{studentId}/grades[/{gradeId}]` | Hỗ trợ `exclude_from_gpa`; tự động tính lại GPA |
| **Study** | `GpaConfigPage` | `GET` & `PUT /api/students/{studentId}/grading-config` | Lưu xong BE tự tính lại toàn bộ điểm chữ & GPA |

---

## 3. Đặc tả Chi tiết Các Endpoint Đã Bổ sung & Đồng bộ

### 3.1. Xác thực (`Auth`)

#### `POST /api/auth/login`
Hỗ trợ đăng nhập bằng `email` hoặc `identifier` (có thể truyền Email hoặc Mã sinh viên `SV20260001`).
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

#### `POST /api/auth/refresh`
```json
// Request
{ "refresh_token": "rt-uuid" }

// Response 200 OK — cấu trúc giống /api/auth/login (cấp access_token & refresh_token mới)
```

#### `POST /api/auth/nfc-biometric`
```json
// Request (Biometric dùng refresh_token đã lưu, hoặc NFC dùng serial thẻ)
{
  "mode": "BIOMETRIC",
  "refresh_token": "rt-uuid",
  "nfc_card_serial": "261205..."
}

// Response 200 OK — cấu trúc giống /api/auth/login
```

#### `POST /api/auth/forgot-password`
```json
// Request
{ "email": "sv01@school.edu.vn" }

// Response 200 OK
{
  "message": "Đã gửi hướng dẫn khôi phục tới sv01@school.edu.vn",
  "masked_email": "sv***@school.edu.vn"
}
```

---

### 3.2. Thẻ sinh viên (`Card`)

#### `POST /api/cards/{cardId}/payment-qr`
Sinh mã QR thanh toán động (TTL 60 giây) và dữ liệu Barcode `CODE128` cho màn hình `CardCodeDialog`.
```json
// Request: {} (body rỗng)

// Response 200 OK
{
  "card_id": "card-uuid",
  "student_id": "st-uuid",
  "student_code": "SV20260001",
  "qr_payload": "PAY-SV20260001-A1B2C3D4E5F60708",
  "ttl_seconds": 60,
  "expires_at": "2026-12-06T14:21:00Z",
  "barcode_payload": "SV20260001",
  "barcode_format": "CODE128"
}
```
> *Lưu ý chính sách PIN trên `POST /api/cards/{cardId}/verify-pin`:* 3 đợt × 3 lần (tối đa 9 lần). Hết đợt 1 (còn 6 lần) tạm khóa **5 phút** (`retry_after_sec: 300`); hết đợt 2 (còn 3 lần) tạm khóa **15 phút**; sai lần 9 khóa cứng (`blocked: true`, `status_word: "6983"`). Nếu `must_change_pin: true`, FE bắt buộc điều hướng sang đổi PIN.

---

### 3.3. Ví & Nạp tiền (`Wallet Top-Up`)

#### `GET /api/wallets/top-up-config`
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

#### `POST /api/wallets/{walletId}/top-ups`
```json
// Request (Headers tùy chọn: X-Idempotency-Key: <uuid>)
{
  "amount": 200000,
  "method": "vietqr",
  "idempotency_key": "topup-uuid-001"
}

// Response 201 Created
{
  "tx_code": "TOPUP-261206-A1B2C3",
  "wallet_id": "w-uuid",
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

#### `GET /api/wallets/top-ups/{txCode}/status` & `POST /api/wallets/top-ups/{txCode}/confirm` & `POST /api/wallets/top-ups/{txCode}/regenerate`
- `GET .../status`: Trả `{ "tx_code": "...", "status": "PENDING|COMPLETED|EXPIRED", "amount": 200000, "balance_after": 675000, "completed_at": "..." }`.
- `POST .../confirm`: Xác nhận hoàn tất giao dịch nạp tiền, cộng số dư ví & ghi sổ cái kế toán kép.
- `POST .../regenerate`: Làm mới `qr_payload` và gia hạn thêm 15 phút.

---

### 3.4. Thanh toán POS (`Payment Resolve & Execute`)

#### `POST /api/payments/resolve`
Tra cứu thông tin đơn hàng từ mã quầy POS hoặc mã QR quét được trên `QrScanPage`.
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
> *Danh sách mã POS hỗ trợ sẵn:* `CANTEEN-01` (25.000đ), `LIBRARY-POS` (12.000đ), `CAFE-CAMPUS` (35.000đ), `PARKING-A1` (60.000đ), và các mã QR động `PAY-...`.

#### `POST /api/payments/execute`
- Chấp nhận `idempotency_key` trong body hoặc header `X-Idempotency-Key`.
- Chấp nhận `merchant_code` hoặc `pos_code`.
- Mobile chỉ cần gửi `student_id`, `card_id`, `amount`, `merchant_code`/`pos_code`, `idempotency_key`, `pin` — **Backend tự thực hiện toàn bộ** bước sinh challenge 32B, verify PIN, ký `SIGN_TRANSACTION` ECDSA P-256 trên thẻ, kiểm tra counter và trừ ví atomic.

---

### 3.5. Học tập & Xu hướng GPA (`Study`)

#### `GET /api/students/{studentId}/gpa/trend`
Trả về chuỗi điểm GPA theo từng học kỳ (tính theo `grading-config` hiện tại của sinh viên) để vẽ biểu đồ `GpaTrendChartCard`:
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
  },
  {
    "label": "HK2-25",
    "semester": "HK2",
    "academic_year": "2025-2026",
    "gpa4": 3.75,
    "gpa10": 8.68,
    "credits": 16
  }
]
```

---

## 4. Checklist Ghép nối FE – BE

1. **Sau khi gọi `POST /api/auth/login`**: FE lưu `access_token`, `refresh_token`, `student.id` (dùng cho `{studentId}`), `student.primary_card_id` (dùng cho `{cardId}`).
2. **Lấy `{walletId}`**: Gọi `GET /api/wallets?student_id={studentId}` để lấy `id` dùng cho nạp tiền và lịch sử giao dịch.
3. **Khi `verify-pin` hoặc `execute` báo `must_change_pin: true` / `9A0D`**: Điều hướng bắt buộc sang `POST /api/cards/{cardId}/change-pin`.
4. **Khi ảnh thẻ trả về `photo_base64`**: Decode Base64 trực tiếp; khi cập nhật ảnh, gửi `photo_base64` trong JSON lên `PUT /api/cards/{cardId}/photo` (BE tự resize `≤ 180×240`, JPEG `≤ 15 KB`).
5. **Khi thanh toán gặp timeout / `503`**: Không tự retry mù; kiểm tra `GET /api/payments/student/{studentId}` trước khi cho người dùng thử lại.
