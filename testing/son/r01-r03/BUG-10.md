# [BUG-10] Tài khoản chưa xác nhận OTP (pending) vẫn đăng nhập được

Nhãn: bug, severity:high, priority: P1.

**Mã yêu cầu / Test Case liên quan:** R02.1 / TC-020

**Severity:** High (Cao)

**Priority:** P1 - Khẩn cấp

**Môi trường:** Ubuntu 24.04, PHP 8.3.6, Laravel 12.62, MySQL 8.0.46, Chromium. FullTestDataSeeder, mã nguồn ab66150.

## Các bước tái hiện

1. Đăng ký tài khoản mới, dừng ở bước nhập OTP.
2. Mở lại /login, đăng nhập bằng tài khoản đó.
3. Xem thanh điều hướng và cột status trong bảng users.

## Kết quả mong đợi (theo đặc tả)

Từ chối vì tài khoản chưa kích hoạt. Không cấp token.

## Kết quả thực tế

HTTP 200, cấp token và hiện "Xin chào, Nguyễn Văn A" trong khi status vẫn là pending.

Tái hiện 2/2 lượt.

## Bằng chứng

Nhật ký yêu cầu:

```text
TC-020  POST /register 200
TC-020  POST /auth/login 200
```

Ảnh đính kèm: [TC-020.png](anh/TC-020.png)

## Phân tích nguyên nhân gốc (5 Whys)

1. Tài khoản pending vào được vì API cấp token.
2. AuthService::login chỉ chặn trạng thái Blocked (dòng 135).
3. Trạng thái Pending không được xét nên đi thẳng tới bước tạo token.
4. Điều kiện viết theo kiểu chặn từng trạng thái xấu, không phải chỉ cho phép Active.
5. Chưa có ca kiểm thử đăng nhập cho từng giá trị của UserStatus.
