# [BUG-09] Token cũ vẫn dùng được sau khi bấm Đăng xuất trên giao diện

Nhãn: bug, severity:high, priority: P1.

**Mã yêu cầu / Test Case liên quan:** R02.3 / TC-026

**Severity:** High (Cao)

**Priority:** P1 - Khẩn cấp

**Môi trường:** Ubuntu 24.04, PHP 8.3.6, Laravel 12.62, MySQL 8.0.46, Chromium. FullTestDataSeeder, mã nguồn ab66150.

## Các bước tái hiện

1. Đăng nhập khach1@shopmee.vn.
2. Sao chép access_token trong F12 > Application > Local Storage.
3. Bấm Đăng xuất.
4. Gửi GET /api/v1/orders với header Authorization: Bearer {token cũ} và Accept: application/json.

## Kết quả mong đợi (theo đặc tả)

Đăng xuất hủy token. API trả HTTP 401.

## Kết quả thực tế

Giao diện không gọi POST /auth/logout. API trả HTTP 200 kèm 5 đơn hàng của khach1.

Tái hiện 2/2 lượt.

## Bằng chứng

Nhật ký yêu cầu:

```text
TC-026  POST /auth/login 200
TC-026  GET /orders 200
```

Ảnh đính kèm: [TC-026.png](anh/TC-026.png)

## Phân tích nguyên nhân gốc (5 Whys)

1. Token cũ đọc được đơn vì vẫn còn trong bảng personal_access_tokens.
2. Không có yêu cầu nào báo máy chủ xóa token.
3. handleLogout chỉ xóa localStorage (Header.jsx dòng 63–66).
4. API POST /auth/logout có sẵn và chạy đúng (TC-027 đạt) nhưng giao diện không gọi.
5. Đăng xuất được coi là việc của trình duyệt, chưa nối với yêu cầu hủy phiên phía máy chủ ở R02.3.
