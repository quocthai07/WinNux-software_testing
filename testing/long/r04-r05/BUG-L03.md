# [BUG-L03] Shop chuyển đơn COD từ chờ xác nhận thẳng sang đã giao và đã thanh toán

**TC-080 / R05.4** · Severity **High** · Priority **P1** · New

Kiểm thử ngày 21/12/2026 trên Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46, dữ liệu giả. Mã nguồn 4a11060. Đường dẫn API tương đối với /api/v1. Tái hiện 2/2 lần theo điều kiện đã nêu.

## Các bước tái hiện

1. Đặt COD 2 A giá 200.000 đ.
2. Shop sở hữu sản phẩm gửi PATCH /seller/orders/{id} với status=delivered khi đơn pending.
3. KH_A đọc lại trạng thái đơn.

## Kết quả mong đợi

Theo luồng mục 4 kế hoạch, phải xác nhận rồi giao hàng. Không ghi nhận thanh toán khi bỏ qua các bước.

## Kết quả thực tế

HTTP 200. Đơn chuyển sang delivered và payment_status thành paid. Tồn A = 8.

## Minh chứng

```text
TC-080    pending → PATCH status=delivered    HTTP 200
MySQL    status=delivered    payment_status=paid    stock A=8
```

Mốc đối chiếu là luồng tại Mục 4 của kế hoạch nháp và R05.4 trong RTM. Nhờ Thái và Sơn xác nhận C03 về việc cấm bỏ qua bước. Chưa có giao dịch tiền thật. TC-079 bao phủ luồng đi đủ các bước.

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
