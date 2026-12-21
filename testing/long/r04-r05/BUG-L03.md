# [BUG-L03] Shop chuyển đơn COD từ chờ xác nhận thẳng sang đã giao và đã thanh toán

**TC-080 / R05.4** · Severity **High** · Priority **P1** · [Issue #7](https://github.com/quocthai07/WinNux-software_testing/issues/7)

Ngày 21/12/2026, Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46. Kiểm thử lại trên mã ứng dụng 479e9e7 với FullTestDataSeeder.php. Tái hiện 2/2 lần theo điều kiện đã nêu. Các đường dẫn API tương đối với /api/v1. Issue ban đầu lưu bằng chứng của lượt thử trước khi chuyển seed.

## Các bước tái hiện

1. khach3 đặt COD 2 CAP-100W-2M, tổng 240.000 đ.
2. seller1 gửi PATCH /seller/orders/{id} với status=delivered khi đơn còn pending.
3. khach3 xem đơn. Kiểm tra MySQL.

## Kết quả mong đợi

Theo luồng dự kiến tại Mục 4, phải xác nhận rồi giao hàng. Giữ pending và chưa thanh toán. Chờ nhóm chốt C03.

## Kết quả thực tế

HTTP 200. Đơn chuyển thẳng sang delivered, payment_status = paid. Tồn cáp còn 118.

## Minh chứng

```text
TC-080    pending → PATCH status=delivered    HTTP 200
MySQL    status=delivered    payment_status=paid    stock CAP-100W-2M=118
```

Đối chiếu với luồng dự kiến tại Mục 4 của kế hoạch nháp và R05.4 trong RTM. Thái và Sơn cần xác nhận quy tắc C03. Không có giao dịch tiền thật. TC-079 kiểm tra luồng đủ các bước.

Tra mã ca trong [lượt đầu](results.json) và [lượt lặp](results-repeat.json). Phần `log` ghi phản hồi HTTP. Phần `database` ghi dữ liệu sau thao tác.

## 5 Whys

1. Đơn vừa tạo đã ghi nhận thanh toán.
2. Dịch vụ gán paid khi đích là delivered.
3. Shop có thể gửi đích này khi đơn còn pending.
4. Request chỉ xét tên trạng thái đích, dịch vụ kiểm tra quyền shop.
5. Thiếu đối chiếu cặp trạng thái hiện tại và đích với tập chuyển hợp lệ.

Phân tích kỹ thuật cần được người sửa xác nhận trong Shopmee/app/Services/OrderService.php và UpdateOrderStatusRequest.php.

## Đề xuất sửa và kiểm tra lại

Xác nhận luồng C03. Kiểm tra chuyển trạng thái tại máy chủ trước khi thay đổi trạng thái và thanh toán. Chạy lại TC-079 và TC-080.

Chưa có kết quả kiểm thử xác nhận sau sửa.
