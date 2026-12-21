# [BUG-L01] Giỏ hàng nhận 100 sản phẩm khi tồn kho 120

**TC-046 / R04.1** · Severity **High** · Priority **P1** · [Issue #5](https://github.com/quocthai07/WinNux-software_testing/issues/5)

Ngày 21/12/2026, Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46. Kiểm thử lại trên mã ứng dụng 479e9e7 với FullTestDataSeeder.php. Tái hiện 2/2 lần theo điều kiện đã nêu. Các đường dẫn API tương đối với /api/v1. Issue ban đầu lưu bằng chứng của lượt thử trước khi chuyển seed.

## Các bước tái hiện

1. Dùng khach3, giỏ rỗng. Chọn CAP-100W-2M giá 120.000 đ, tồn 120.
2. Nhập 99 rồi nhấn + và thêm vào giỏ, hoặc POST /cart/add với quantity = 100.
3. Tải lại giỏ và kiểm tra MySQL.

## Kết quả mong đợi

Theo R04.1, từ chối 100. Giỏ trống, tổng 0 đ, tồn 120.

## Kết quả thực tế

HTTP 200. Giỏ lưu 100 cáp, tổng 12.000.000 đ. Tồn vẫn 120.

## Minh chứng

```text
TC-046    POST /cart/add    quantity=100, stock=120    HTTP 200
GET /cart    CAP-100W-2M=100    total=12000000    stock=120
EX1    99 → nhấn + → 100 → thêm → tải lại vẫn thấy 100
```

[Ảnh sau khi tải lại](explore/EX1.png) và [nhật ký EX1](explore/EX1.json).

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
