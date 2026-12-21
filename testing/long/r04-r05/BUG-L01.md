# [BUG-L01] Giỏ hàng nhận 100 sản phẩm khi tồn kho 120

**TC-046 / R04.1** · Severity **High** · Priority **P1** · New

Kiểm thử ngày 21/12/2026 trên Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46, dữ liệu giả. Mã nguồn 4a11060. Đường dẫn API tương đối với /api/v1. Tái hiện 2/2 lần theo điều kiện đã nêu.

## Các bước tái hiện

1. Đăng nhập KH_A, giỏ rỗng, tồn A = 120.
2. POST /cart/add với 100 A.
3. Đọc GET /cart và /cart/count.

## Kết quả mong đợi

Từ chối lượng trên 99. Giỏ rỗng, tồn không đổi.

## Kết quả thực tế

HTTP 200, lưu 100 A. Tổng 10.000.000 đ, tồn vẫn 120.

## Minh chứng

```text
TC-046    POST /cart/add    quantity=100, stock=120    HTTP 200
GET /cart    A=100    total=10000000    stock=120
EX1    99 → nhấn + → 100 → thêm → tải lại vẫn thấy 100
```

Có thể tái hiện trên giao diện bằng cách chọn biến thể A, nhập 99 rồi nhấn dấu cộng. Xác nhận thêm, mở giỏ và tải lại. Đơn giá của A là 100.000 đ. [Ảnh sau khi tải lại](explore/EX1.png) và [nhật ký EX1](explore/EX1.json).

Tra mã ca trong [lượt đầu](results.json) và [lượt lặp](results-repeat.json). Phần `log` ghi phản hồi HTTP. Phần `database` ghi dữ liệu sau thao tác.

## 5 Whys

1. Giỏ đã lưu 100 A vì API duyệt yêu cầu.
2. 100 không vượt tồn 120 nên kiểm tra kho trả đúng.
3. CartRules chỉ so số lượng với 1 và tồn.
4. AddToCartRequest thiếu max:99.
5. Giới hạn 99 của R04.1 chưa được áp dụng đồng nhất ở bước nhận và kiểm tra số lượng.

Phân tích kỹ thuật cần được người sửa xác nhận trong Shopmee/app/Domain/Cart/CartRules.php và AddToCartRequest.php.

## Đề xuất sửa và kiểm tra lại

Chốt giới hạn với Thái. Kiểm tra trên cả thêm, sửa và cộng dồn theo min(99, tồn). Chạy lại TC-044 đến TC-046 và ca cộng dồn qua 99.

Chưa có kết quả kiểm thử xác nhận sau sửa.
