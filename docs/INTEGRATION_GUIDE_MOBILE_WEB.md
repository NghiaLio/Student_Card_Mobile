# Hướng dẫn Tích hợp Payment Gateway cho Mobile (Flutter) & Web Admin

**Phiên bản:** `v1.0` — áp dụng từ BE build sau Phase 5 (`PAYMENT_GATEWAY_POSTGRES_PLAN.md`)  
**Đối tượng:** Team Mobile Flutter (`student_card_mobile`) và Team Web Admin (`web/`)  
**BE Base URL:** giữ nguyên (`http://10.0.2.2:9090` / Ngrok). **FE không gọi trực tiếp Payment Gateway** — mọi giao tiếp với PG (`:18080`) do BE thực hiện; FE chỉ dùng các endpoint BE bên dưới.

Tài liệu này **bổ sung & thay thế một phần** các mục Wallet/Payment trong [SHARED_API_CONTRACT.md](SHARED_API_CONTRACT.md) (v2.1). Các endpoint khác (Auth, Card, Study...) giữ nguyên.

---

## 1. Tóm tắt thay đổi so với v2.1

| # | Thay đổi | Ảnh hưởng FE |
|---|---|---|
| 1 | Số dư & sổ cái chuyển sang **Payment Gateway là Source of Truth**; BE trả cache + sync live | FE không đổi contract, nhưng `balance` luôn là số live (BE tự sync trước khi trả) |
| 2 | Nạp VietQR: nội dung CK đổi thành **`NAPVI <pg_deposit_code>`** (VD: `NAPVI TXFSJJHX8F`), không còn dùng `tx_code` TOPUP-... | FE hiển thị nguyên văn `bank_transfer.transfer_content` từ response, **không tự ghép chuỗi** |
| 3 | Nạp SePay hoàn tất **tự động qua STOMP** (PGSyncWorker poll PG mỗi ~3s) | FE subscribe `/topic/sepay/{txCode}` thay vì polling `GET .../status` liên tục |
| 4 | Endpoint mới: **hoàn tiền** `POST /api/payments/{id}/refund` | Web Admin + Mobile (nếu có màn hình refund) |
| 5 | Endpoint mới: **khóa/mở khóa ví** `PUT /api/wallets/{id}/status` | Web Admin |
| 6 | Lỗi từ PG được map sang HTTP status chuẩn (`403/404/409/410/422/503`) | FE xử lý theo bảng mục 5 |
| 7 | `POST /api/payments/execute` trả thêm `pg_payment_id`, `pg_transaction_id`, `authorization_ref` | FE bỏ qua các field `pg_*` (nội bộ); giữ nguyên cách đọc `payment`, `counter`, `signature`, `verified`, `wallet_balance` |
| 8 | Idempotency `POST /api/payments/execute`: cùng `idempotency_key` **đồng thời** trả về cùng một payment (đã fix race, verify E2E 10/12) | FE vẫn bắt buộc gửi `idempotency_key` UUID cho mỗi lần bấm "Thanh toán" |

---

## 2. Mobile Flutter — Tích hợp chi tiết

### 2.1. Luồng nạp tiền VietQR (thay đổi quan trọng nhất)

```
WalletTopUpPage                     BE (:9090)                STOMP WS
     │  POST /api/wallets/{id}/top-ups     │                       │
     │────────────────────────────────────>│                       │
     │  201 {tx_code, qr_payload,          │                       │
     │       bank_transfer.transfer_content│                       │
     │       = "NAPVI TX...."}             │                       │
     │  render VietQR từ qr_payload        │                       │
     │  hiện NDCK: transfer_content        │                       │
     │                                     │                       │
     │  subscribe /topic/sepay/{tx_code} ──────────────────────────>│
     │                                     │   (user CK banking)   │
     │                                     │<── PG worker + poller ──│
     │  <── MESSAGE {paid:true, status:"MATCHED", balance_after} ──│
     │  → chuyển màn hình thành công       │                       │
```

**Bước 1 — Tạo đơn nạp:**
```http
POST /api/wallets/{walletId}/top-ups
Content-Type: application/json
X-Idempotency-Key: <uuid>          // bắt buộc, phòng double-tap

{ "amount": 150000, "method": "vietqr", "idempotency_key": "<uuid>" }
```

```json
// 201 Created
{
  "tx_code": "TOPUP-261210-20FF4D",
  "wallet_id": "w-uuid",
  "method": "vietqr",
  "amount": 150000,
  "fee": 0,
  "status": "PENDING",
  "expires_in_seconds": 899,
  "expires_at": "2026-12-10T21:43:14+07:00",
  "qr_payload": "VIETQR|970422|001122334455|150000|NAPVI TXFSJJHX8F|V1",
  "bank_transfer": {
    "bank_name": "MBBank",
    "bank_bin": "970422",
    "account_number": "001122334455",
    "account_holder": "TRUONG DH CONG NGHE",
    "transfer_content": "NAPVI TXFSJJHX8F"
  }
}
```

> [!CAUTION]
> `transfer_content` giờ mang mã deposit của PG (`TX...`), **khác** với `tx_code` (`TOPUP-...`). FE phải hiển thị/copy đúng `transfer_content` — nếu user ghi thiếu/sai mã, đơn sẽ không tự khớp và phải xử lý thủ công ở Admin PG.

**Bước 1b — FE tự render mã QR VietQR ở local (khuyến nghị):**

BE **không** render ảnh QR; FE dùng dữ liệu trong `bank_transfer` + `amount` + `transfer_content` để tự sinh QR theo chuẩn **EMVCo QRR (VietQR)** — đây là định dạng mọi app ngân hàng Việt Nam quét được. FE chỉ cần dựng chuỗi theo mẫu:

```
000201                            // Payload Format Indicator
010212                            // Point of Initiation: 12 = static/one-time (dùng 01 cho một lần)
38<len>5000000001<bin><len(acc)>  // Merchant Account Info: BIN + số TK nhận
51<len><len>03<bankName>          // (optional) Merchant Category/Bank name
52040000                          // MCC
5303704                           // Currency: 704 = VND
54<len><amount>                   // Amount (VND, không có dấu thập phân)
5802VN                            // Country
62<len>01<len><transfer_content>  // Label: nội dung CK bắt buộc "NAPVI TX..."
6304<CRC>                         // CRC16-CCITT (False) tính trên cả chuỗi
```

Quy tắc bắt buộc khi FE tự gen:
1. **Nguồn dữ liệu duy nhất là response BE** — không hardcode BIN/SKK/nd CK. Nếu cần thiếu trường, dùng `qr_payload` (chuỗi pipe `VIETQR|<bin>|<account>|<amount>|<content>|V1`) làm fallback đọc thông tin, nhưng luôn ưu tiên object `bank_transfer`.
2. **`transfer_content` phải nằm đúng tag 62-01** để app ngân hàng tự điền nội dung CK — người dùng vẫn phải chuyển khoản thủ công nếu app không auto-fill, nên bên cạnh QR vẫn hiện dòng text + nút copy `transfer_content`.
3. **CRC16-CCITT** phải tính đúng (poly `0x1021`, init `0xFFFF`, không đảo bit/xOR) — sai CRC là app báo QR không hợp lệ.
4. Không nhúng `tx_code` (`TOPUP-...`) vào QR — chỉ `transfer_content` (`NAPVI TX...`) mới là thứ PG đối soát.
5. Nếu sau này BE bổ sung field `qr_emvco` (chuỗi EMVCo hoàn chỉnh đã tính CRC sẵn), FE chuyển sang render trực tiếp từ field đó và bỏ bước tự dựng — BE sẽ thông báo trong changelog.

Thư viện Flutter gợi ý: `qr_flutter` (render từ chuỗi EMVCo) + tự build chuỗi theo mẫu trên; hoặc package `vietqr` nếu có sẵn trong hệ sinh thái team.

**Bước 2 — Subscribe STOMP realtime:**
```
WS:  ws://<host>:9090/ws          (hoặc /ws/stomp)
SUB: /topic/sepay/{tx_code}       // VD: /topic/sepay/TOPUP-261210-20FF4D
```
Payload nhận được khi đơn khớp:
```json
{
  "code": "TOPUP-261210-20FF4D",
  "paid": true,
  "status": "MATCHED",
  "transfer_amount": 150000,
  "topup_tx_code": "TOPUP-261210-20FF4D",
  "balance_after": 150000
}
```

**Bước 3 — Fallback polling** (app background / mất WS): vẫn dùng `GET /api/wallets/top-ups/{txCode}/status`:
```json
{ "tx_code": "TOPUP-261210-20FF4D", "status": "COMPLETED", "amount": 150000,
  "balance_after": 150000, "completed_at": "2026-12-10T14:28:32Z" }
```
`status`: `PENDING` | `COMPLETED` | `EXPIRED`. Khi hết hạn 15 phút → cho phép `POST .../regenerate` (gia hạn +15p, QR mới).

> [!NOTE]
> Nút "Xác nhận đã nạp" (`POST /api/wallets/top-ups/{txCode}/confirm`) với method `vietqr` bị **từ chối ở production** (tiền phải qua SePay thật). FE **không hiển thị nút này** cho method `vietqr`; chỉ giữ cho flow dev hoặc `counter`.

### 2.2. Lịch sử ví (`GET /api/wallets/{walletId}/transactions?limit=30`)

Response giờ là entries từ PG sổ cái — shape giữ nguyên contract:
```json
[
  {
    "id": "pg-entry-52",
    "ledger_transaction_id": "pg-tx-26",
    "ledger_account_id": "<wallet_id>",
    "entry_type": "DEBIT",
    "amount": 5000,
    "created_at": "2026-12-10T21:31:24+07:00"
  }
]
```
- `amount` luôn **số dương**; `entry_type` (`DEBIT`/`CREDIT`) quyết định dấu khi hiển thị.
- Không còn field mô tả chi tiết — FE group theo ngày, hiển thị `DEBIT` màu đỏ / `CREDIT` màu xanh như cũ.

### 2.3. Thanh toán thẻ (`POST /api/payments/execute`) — không đổi request

Request giữ nguyên (xem SHARED_API_CONTRACT v2.1 §3.4). Response thêm field nội bộ:
```json
{
  "payment": { "id": "...", "status": "COMPLETED", "amount": 25000,
               "pg_payment_id": "...", "pg_transaction_id": 21,
               "authorization_ref": "sc:<cardId>:1", "...": "..." },
  "counter": 1,
  "signature": "2A0E...",
  "verified": true,
  "wallet_balance": 125000
}
```
FE chỉ đọc: `payment.status`, `payment.id`, `counter`, `verified`, `wallet_balance`. Bỏ qua `pg_*`, `authorization_ref`.

**Xử lý kết quả theo HTTP status** (bảng đầy đủ ở mục 5):

| Status | Ý nghĩa | Hành động FE |
|---|---|---|
| `200` | COMPLETED | current: hiện thành công + `wallet_balance` mới |
| `401` (verify-pin) / `422` với SW lỗi PIN | Sai PIN | Hiện đúng luồng lockout cũ (3 đợt khóa) |
| `422` + `"wallet is not active"` | Ví bị khóa (frozen) | Hiện "Ví đang bị khóa, liên hệ Admin" — **không retry** |
| `422` + `"insufficient"`/`"limit"` | Thiếu tiền / vượt hạn mức PG | Hiện số dư cần nạp → dẫn sang màn nạp tiền |
| `503` | PG tạm bận sau khi thẻ **đã ký & tăng counter** | **Không cho bấm lại ngay.** Hiện "Đang xử lý, kiểm tra lại sau"; client gọi `GET /api/payments/student/{studentId}` xem đơn; nếu đơn còn `AUTHORIZED` → user retry **với cùng `idempotency_key` cũ** (BE resume từ đơn cũ, không bắt thẻ ký lại, không trừ 2 lần) |

> [!IMPORTANT]
> Quy tắc idempotency: **mỗi lần user bấm "Thanh toán" = 1 UUID mới. Retry/resume của cùng lần bấm = GIỮ UUID cũ.** Đã verify E2E: 2 request đồng thời cùng key → trả cùng một payment, chỉ trừ tiền 1 lần.

### 2.4. Dashboard & số dư

Không đổi: `GET /api/students/{id}/dashboard` và `GET /api/wallets?student_id=`. BE tự sync balance từ PG (timeout 2s, fallback cache khi PG gián đoạn) → FE luôn nhận `wallet.balance` + `wallet.status` mới nhất. Lưu ý `wallet.status` giờ có thể là `FROZEN` — hiện banner cảnh báo nếu frozen.

---

## 3. Web Admin — Tích hợp chi tiết

### 3.1. Hoàn tiền (`POST /api/payments/{paymentId}/refund`) — endpoint mới

Dùng ở trang `/transactions` (chi tiết giao dịch COMPLETED):
```http
POST /api/payments/a5a09997-.../refund
Authorization: Bearer <admin_token>
X-Idempotency-Key: <uuid>

{ "amount": 10000, "reason": "Hoàn tiền dư món ăn", "staff_id": "admin",
  "idempotency_key": "<uuid>" }
```
```json
// 200 OK — kết quả từ PG
{
  "transaction_id": 22,
  "parent_transaction_id": 21,
  "merchant_id": 7,
  "payer_account_id": 17,
  "amount": 10000,
  "refunded_total": 10000,
  "original_amount": 25000
}
```
- Hoàn **một phần** nhiều lần được (miễn tổng ≤ gốc): FE hiện `refunded_total / original_amount` để theo dõi.
- Hoàn vượt → `409` + `{"error": "... refund amount exceeds original payment"}`. FE validate `amount ≤ original_amount - refunded_total` trước khi gọi.
- Chỉ áp dụng đơn `COMPLETED` có giao dịch trên PG; đơn local cũ (chế độ `local`) → `422`.

### 3.2. Khóa / Mở khóa ví (`PUT /api/wallets/{walletId}/status`) — endpoint mới

Dùng ở trang `/students` hoặc `/student-detail`:
```http
PUT /api/wallets/ce687250-.../status
Authorization: Bearer <admin_token>

{ "status": "frozen", "reason": "Nghi vấn giao dịch bất thường" }
```
- `status`: `"frozen"` | `"active"`. Response `200` = wallet object đầy đủ (`status`, `balance`, `pg_synced_at`, ...).
- Ví frozen: sinh viên không thể thanh toán/nạp (`422 "wallet is not active"` từ phía Mobile). Web nên hiện toggle trạng thái + lý do.
- Lỗi PG (ví không tồn tại, PG bận) map theo bảng mục 5.

### 3.3. Đồng bộ & giám sát tích hợp PG — endpoints admin mới

| Endpoint | Mục đích |
|---|---|
| `POST /api/admin/pg/sync-wallets` | Đồng bộ hàng loạt toàn bộ sinh viên hiện có lên PG (tạo `accounts`, `deposit_codes`). Trả `{total, synced, failed, errors[]}` — hiển thị báo cáo; ví lỗi "student not found" là dữ liệu mồ côi, có thể bỏ qua/thông báo admin dọn |
| `GET /api/admin/pg/status` | Health check tích hợp: `{enabled, pg_healthy, last_entry_id, last_sync_at}` — đặt widget nhỏ ở dashboard admin: `pg_healthy=false` → banner cảnh báo "Tích hợp thanh toán gián đoạn, đang dùng cache" |

Gợi ý UI: trang `/system` hoặc widget trên `/transactions` hiển thị `pg_healthy` + `last_sync_at` + nút "Đồng bộ ví" gọi `sync-wallets`.

### 3.4. Danh sách giao dịch & lịch sử ví

- `/transactions`: dùng `GET /api/payments/student/{studentId}` như cũ; thêm cột hành động "Hoàn tiền" cho đơn `COMPLETED`.
- `/student-detail`: lịch sử ví dùng `GET /api/wallets/{walletId}/transactions` (shape xem mục 2.2). Số dư hiển thị là live từ PG.

---

## 4. Realtime STOMP (dùng chung Mobile & Web)

| Topic | Sự kiện | Payload |
|---|---|---|
| `/topic/sepay/{txCode}` | Đơn nạp VietQR khớp thành công | `{code, paid, status:"MATCHED", transfer_amount, topup_tx_code, balance_after}` |
| `/topic/wallet/{walletId}` | Biến động số dư ví (nạp/thanh toán/hoàn tiền) | `{wallet_id, balance, entry_id, transaction_id, type, amount}` |

- Endpoint WS: `ws://<host>:9090/ws` (hoặc `/ws/stomp`, STOMP 1.2).
- **Xác thực WS/STOMP:** `StompBroker` **bắt buộc xác thực HS256 JWT** mỗi khi `JWT_SECRET` được cấu hình (bao gồm cả secret dev mặc định trong BE). Client cần truyền `access_token` qua một trong các cách sau:
  - HTTP upgrade header: `Authorization: Bearer <access_token>`
  - Query string khi mở WS: `ws://<host>:9090/ws?token=<access_token>`
  - STOMP `CONNECT` frame header: `Authorization: Bearer <access_token>` hoặc `passcode: <access_token>`
- Web Admin có thể subscribe cùng topic `/topic/sepay/{txCode}` hoặc `/topic/wallet/{walletId}` để cập nhật số dư realtime ở `/student-detail`.

---

## 5. Bảng ánh xạ lỗi (áp dụng cho wallet/payment/refund)

BE map lỗi Payment Gateway sang HTTP status chuẩn, body `{"error": "..."}`:

| HTTP | Nguyên nhân PG | FE nên hiển thị / làm |
|---|---|---|
| `403` | Ví bị đóng băng / permission PG | "Ví đang bị khóa" — không retry |
| `404` | Không tìm thấy ví/đơn/tài khoản | Kiểm tra lại ID; báo lỗi dữ liệu |
| `409` | Xung đột (vd: hoàn tiền vượt số gốc, idempotency key reuse với payload khác) | Hiện message error; không retry mù |
| `410` | Đơn hết hạn (expired) | Cho tạo đơn mới / regenerate QR |
| `422` | `insufficient_funds`, `limit_exceeded`, `idempotency_conflict`, ví không active | Hiện message; dẫn nạp tiền hoặc báo admin |
| `503` | PG busy / timeout | Retry **có kiểm tra trạng thái** (xem mục 2.3), giữ nguyên idempotency key |

---

## 6. Checklist ghép nối

**Mobile:**
1. [ ] `WalletTopUpPage`: **FE tự gen QR VietQR (EMVCo) local từ `bank_transfer`** theo mục 2.1 Bước 1b; hiển thị + nút copy `transfer_content` (không hardcode BIN/SKK/nội dung CK).
2. [ ] Subscribe `/topic/sepay/{tx_code}` khi mở màn hình QR; fallback poll `GET .../status` mỗi 5s khi WS rớt.
3. [ ] Bỏ nút confirm cho method `vietqr` (production từ chối).
4. [ ] `execute`: sinh UUID mới mỗi lần bấm; giữ UUID khi resume sau `503`; xử lý `422 wallet is not active` và `insufficient_funds`.
5. [ ] History ví: đọc `entry_type` + `amount` dương.
6. [ ] Banner khi `wallet.status == "FROZEN"`.
**Web Admin:**

1. [x] Nút "Hoàn tiền" ở `/transactions` cho đơn COMPLETED (validate partial refund).
2. [x] Toggle khóa/mở ví `PUT /api/wallets/{id}/status` ở `/student-detail`.
3. [x] Widget `GET /api/admin/pg/status` + nút `POST /api/admin/pg/sync-wallets` ở trang system.
4. [ ] (Tùy chọn) subscribe STOMP `/topic/sepay/{txCode}` để cập nhật realtime.

---

## 7. Trạng thái verify (E2E 10/12/2026)

Đã chạy thật trên 4 tiến trình (BE `:9090` + PG API/Worker `:18080` + Java Card Simulator `:8082` + Neon PostgreSQL): nạp VietQR SePay tự chốt ~2s qua STOMP/poller ✅ · nạp tiền mặt ✅ · POS execute (ECDSA + confirm PG) ✅ · hoàn tiền một phần + từ chối hoàn vượt (409) ✅ · khóa ví chặn thanh toán ✅ · unfreeze ✅ · concurrency idempotency ✅ · đối soát sổ cái 5/5 `ok:true` ✅.

Ràng buộc môi trường đã chốt: PG `:18080` (không dùng `:8080`), BE tự đọc `.env` từ thư mục chạy, FE **không** cần biết cấu hình PG.