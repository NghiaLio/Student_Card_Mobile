---
name: "Smart Student Card v2.0"
description: "Hệ thống thiết kế tối giản, rõ ràng và đáng tin cậy cho ứng dụng di động Smart Student Card v2.0 (Thẻ sinh viên, Ví, Thanh toán ECDSA & Không gian Học tập)."
---

## Overview

Smart Student Card v2.0 là ứng dụng di động dành cho sinh viên đại học, kết hợp thẻ sinh viên thông minh (NFC/QR, xác thực PIN 6 số), ví thanh toán ký số ECDSA và không gian học tập cá nhân (Dashboard, Thời khóa biểu, Lịch thi, Bảng điểm GPA & AI Import).

Phong cách thiết kế theo hướng **Minimalist Utility (Tối giản thực dụng)**: ưu tiên độ rõ nét, tương phản cao, khoảng trắng thoáng, phân cấp thông tin mạch lạc và tiết chế màu sắc tối đa để người dùng thao tác nhanh, chính xác trong các tình huống thực tế như quẹt thẻ, nhập PIN hay kiểm tra lịch học.

## Colors

Bảng màu tiết chế, lấy nền trắng và xám trung tính làm chủ đạo, chỉ dùng một màu nhấn cam ấm (`primary`) cho hành động chính và các màu trạng thái (`success`, `warning`, `error`) đúng ngữ cảnh nghiệp vụ (trạng thái thẻ, số lần thử PIN, kết quả thanh toán, điểm đạt/rớt).

```yaml
colors:
  primary: "#C65300"
  on-primary: "#FFFFFF"
  primary-container: "#FFF7ED"
  on-primary-container: "#9A3412"
  secondary: "#475569"
  on-secondary: "#FFFFFF"
  secondary-container: "#F1F5F9"
  on-secondary-container: "#1E293B"
  background: "#F8FAFC"
  on-background: "#0F172A"
  surface: "#FFFFFF"
  on-surface: "#0F172A"
  surface-container: "#F1F5F9"
  on-surface-container: "#334155"
  surface-dim: "#E2E8F0"
  on-surface-variant: "#475569"
  outline: "#CBD5E1"
  outline-variant: "#E2E8F0"
  success: "#15803D"
  on-success: "#FFFFFF"
  success-container: "#DCFCE7"
  on-success-container: "#14532D"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  warning-container: "#FEF3C7"
  on-warning-container: "#78350F"
  error: "#BA1A1A"
  on-error: "#FFFFFF"
  error-container: "#FFDAD6"
  on-error-container: "#93000A"
```

## Typography

Sử dụng bộ ba font dễ đọc trên màn hình di động: **Wix Madefor Display** cho tiêu đề, **Instrument Sans** cho nội dung và **Red Hat Mono** cho mã sinh viên, số thẻ, mã giao dịch, điểm GPA và các con số tài chính (`tabular-nums`).

```yaml
typography:
  display-lg:
    fontFamily: "Wix Madefor Display"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Wix Madefor Display"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Wix Madefor Display"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 30px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Wix Madefor Display"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
  title-lg:
    fontFamily: "Wix Madefor Display"
    fontSize: 17px
    fontWeight: 600
    lineHeight: 24px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
  body-sm:
    fontFamily: "Instrument Sans"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 19px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
  mono-md:
    fontFamily: "Red Hat Mono"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
```

## Layout & Spacing

Bố cục **Fluid Grid** chuẩn di động (viewport `390px`), lề ngang `16px` (`page-margin`) và nhịp khoảng cách theo bội số `4px` / `8px`. Mỗi màn hình giữ mật độ thông tin vừa phải, ưu tiên một điểm nhấn chính ở phần trên và danh sách thao tác rõ ràng bên dưới.

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Sử dụng **Low-contrast outlines** (viền mảnh 1px màu `outline-variant`) kết hợp phân tầng nền nhẹ giữa `background` (`#F8FAFC`), `surface` (`#FFFFFF`) và `surface-container` (`#F1F5F9`). Không sử dụng đổ bóng nặng, không dùng hiệu ứng glassmorphism hay gradient trang trí.

## Shapes

Bo góc gọn gàng, đồng nhất và tiết chế: nút bấm và ô nhập dùng `md` (`8px`), thẻ nội dung dùng `lg` (`12px`), chip và huy hiệu trạng thái dùng `full` (`9999px`).

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 8px
  lg: 12px
  xl: 16px
  full: 9999px
```

## Motion & Micro-interaction

Chuyển động nhanh, dứt khoát và không phô trương. Phản hồi bấm nút hoàn tất trong `120ms`, chuyển tab hoặc mở sheet trong `200ms`. Tôn trọng `prefers-reduced-motion`, không dùng hiệu ứng nhấp nháy hay vòng lặp trang trí.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Ngắn gọn, trực diện:** Dùng tiếng Việt tự nhiên, rõ nghĩa, ưu tiên động từ hành động cụ thể trên nút bấm (`Xác nhận thanh toán`, `Nhập lịch bằng AI`, `Đổi mã PIN`).
- **Trạng thái lỗi rõ hướng xử lý:** Luôn hiển thị thông báo dễ hiểu kèm số lần thử còn lại hoặc thời gian chờ (theo bảng mã lỗi API v2.0).
- **Số liệu chuẩn xác:** Mọi số tiền (`475.000 đ`), điểm GPA (`3.68 / 4.00`), đếm ngược giây (`300s`) và thời gian (`07:30 – 09:30`) đều dùng `tabular-nums`.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Footer** → `@components/Footer.html`
- **Header** → `@components/Header.html`
- **Navigationshell** → `@components/NavigationShell.html`
- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`

## Do's and Don'ts

- **Do:** Giữ nền sáng, viền mảnh, phân cấp bằng kích thước chữ và khoảng trắng; dùng màu trạng thái chỉ cho badge, cảnh báo PIN và kết quả giao dịch.
- **Don't:** Không dùng gradient sặc sỡ, không dùng shadow đậm, không nhồi nhét nhiều thẻ màu mè trên cùng một hàng.
