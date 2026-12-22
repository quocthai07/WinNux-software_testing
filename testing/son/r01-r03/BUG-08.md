# [BUG-08] Đăng ký chấp nhận họ tên 1 hoặc 51 ký tự và mật khẩu 65 ký tự

Nhãn: bug, severity:medium, priority: P2.

**Mã yêu cầu / Test Case liên quan:** R01.1, R01.3 / TC-002, TC-005, TC-015

**Severity:** Medium (Trung bình)

**Priority:** P2 - Cao

**Môi trường:** Ubuntu 24.04, PHP 8.3.6, Laravel 12.62, MySQL 8.0.46, Chromium. FullTestDataSeeder, mã nguồn ab66150.

## Các bước tái hiện

1. Mở /login, thẻ Đăng ký.
2. Nhập họ tên "A", các trường khác hợp lệ, bấm Đăng ký.
3. Lặp lại với email khác: họ tên 51 ký tự; rồi họ tên hợp lệ và mật khẩu 65 ký tự.
4. Kiểm tra bảng users.

## Kết quả mong đợi (theo đặc tả)

Từ chối cả ba lần và báo giới hạn họ tên 2–50, mật khẩu 8–64 ký tự. Không tạo tài khoản.

## Kết quả thực tế

Cả ba lần đều HTTP 200, báo đăng ký thành công và chuyển sang nhập OTP. Bảng users có thêm 3 tài khoản pending.

Tái hiện 2/2 lượt.

## Bằng chứng

Nhật ký yêu cầu:

```text
TC-002  POST /register 200
TC-005  POST /register 200
TC-015  POST /register 200
```

Ảnh đính kèm: [TC-002.png](anh/TC-002.png), [TC-005.png](anh/TC-005.png), [TC-015.png](anh/TC-015.png)

## Phân tích nguyên nhân gốc (5 Whys)

1. Tài khoản sai độ dài được tạo vì máy chủ duyệt dữ liệu.
2. RegisterRequest chỉ có max:255 cho họ tên (dòng 26), không có min:2 và max:50.
3. Mật khẩu chỉ có min:8 (dòng 28), không có max:64.
4. Biểu mẫu cũng không giới hạn độ dài, ô mật khẩu còn ghi "Tối thiểu 6 ký tự".
5. Quy tắc kiểm tra được viết theo độ dài cột CSDL, chưa đối chiếu với đặc tả R01.1 và R01.3.
