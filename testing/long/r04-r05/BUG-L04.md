# [BUG-L04] Giỏ tự chọn lại dòng đã bỏ khi tải chậm trên Vite dev

**EX2 / R05.2** · Severity **High** · Priority **P2** · [Issue #8](https://github.com/quocthai07/WinNux-software_testing/issues/8)

Ngày 21/12/2026, Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46. Kiểm thử lại trên mã ứng dụng 479e9e7 với FullTestDataSeeder.php. Tái hiện 2/2 lần theo điều kiện đã nêu. Các đường dẫn API tương đối với /api/v1. Issue ban đầu lưu bằng chứng của lượt thử trước khi chuyển seed.

## Các bước tái hiện

1. Mở giỏ của khach3 gồm 2 CAP-100W-2M và 1 SDP-20K-DEN. Trì hoãn phản hồi GET /cart thứ hai 1,4 giây khi chạy Vite dev.
2. Bỏ chọn pin sau lần tải đầu, chờ 2 giây.
3. Đặt COD và xem đơn.

## Kết quả mong đợi

Chỉ đặt 2 cáp, tổng 240.000 đ. Giỏ còn 1 pin sạc dự phòng.

## Kết quả thực tế

Pin tự được chọn lại. Đơn gồm 2 dòng, tổng 690.000 đ. Tái hiện 2/2 lượt có độ trễ. Đối chứng đợi tải xong và Vite preview đều đúng.

## Minh chứng

```text
EX2-lag1 và EX2-lag2    B=false → true    240000 → 690000    A+B
EX2-control            B=false → false   240000 → 240000    A
EX2-preview            B=false → false   240000 → 240000    A
```

Chỉ xác nhận trong Vite dev với React StrictMode. Nội dung phản hồi giữ nguyên. TC-073 qua API vẫn đạt. Xem [trước](explore/EX2-truoc.png), [sau](explore/EX2-sau.png), [lượt 1](explore/EX2-lag1.json), [lượt 2](explore/EX2-lag2.json), [đối chứng](explore/EX2-control.json) và [bản build](explore/EX2-preview.json).

## 5 Whys

1. Đơn tăng 450.000 đ vì chứa cả pin sạc dự phòng.
2. Yêu cầu đặt đơn gửi cả hai mã dòng.
3. B tự trở lại danh sách đã chọn.
4. Mỗi lần tải giỏ thành công đều chọn toàn bộ dòng khả dụng.
5. Ở chế độ phát triển có hai phản hồi. Phản hồi đến trễ ghi đè lựa chọn mới của khách.

Phân tích kỹ thuật cần được người sửa xác nhận trong shopmee-ui/src/pages/Cart/Cart.jsx và shopmee-ui/src/main.jsx.

## Đề xuất sửa và kiểm tra lại

Bỏ qua phản hồi lỗi thời. Chỉ khởi tạo lựa chọn khi cần. Chạy lại EX2 với hai thời điểm bỏ chọn và bản build.

Chưa có kết quả kiểm thử xác nhận sau sửa.
