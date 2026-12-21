# [BUG-L04] Giỏ tự chọn lại dòng đã bỏ khi tải chậm trên Vite dev

**EX2 / R05.2** · Severity **High** · Priority **P2** · New

Kiểm thử ngày 21/12/2026 trên Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46, dữ liệu giả. Chrome, Vite dev, mã nguồn 2e3492d. Tái hiện 2/2 lần theo điều kiện đã nêu.

## Các bước tái hiện

1. Mở giỏ có 2 A và 1 B trong Vite dev. Trì hoãn phản hồi GET /cart thứ hai 1,4 giây.
2. Bỏ chọn B sau lần tải đầu. Chờ 2 giây.
3. Đặt COD và xem đơn.

## Kết quả mong đợi

Chỉ đặt 2 A, tổng 200.000 đ. Giỏ còn 1 B.

## Kết quả thực tế

B tự được chọn lại. Đơn có cả 2 dòng, 275.000 đ. Tái hiện 2/2 với độ trễ, không xảy ra khi chờ tải xong mới bỏ chọn.

## Minh chứng

```text
EX2-lag1 và EX2-lag2    B=false → true    200000 → 275000    A+B
EX2-control            B=false → false   200000 → 200000    A
EX2-preview            B=false → false   200000 → 200000    A
```

Chỉ xác nhận trong Vite dev với React StrictMode. Giữ nguyên nội dung trả về, chỉ trì hoãn phản hồi. Khi đợi tải xong mới bỏ chọn hoặc chạy bản build bằng Vite preview, thử nghiệm cho đơn đúng. Chưa kết luận cho môi trường triển khai. Xem [trước](explore/EX2-truoc.png), [sau](explore/EX2-sau.png), [lượt 1](explore/EX2-lag1.json), [lượt 2](explore/EX2-lag2.json), [đối chứng](explore/EX2-control.json) và [bản build](explore/EX2-preview.json).

## 5 Whys

1. Đơn tăng 75.000 đ vì chứa cả B.
2. Yêu cầu đặt đơn gửi cả hai mã dòng.
3. B tự trở lại danh sách đã chọn.
4. Mỗi lần tải giỏ thành công đều chọn toàn bộ dòng khả dụng.
5. Ở chế độ phát triển có hai phản hồi. Phản hồi đến trễ ghi đè lựa chọn mới của khách.

Phân tích kỹ thuật cần được người sửa xác nhận trong shopmee-ui/src/pages/Cart/Cart.jsx và shopmee-ui/src/main.jsx.

## Đề xuất sửa và kiểm tra lại

Bỏ qua phản hồi lỗi thời, chỉ khởi tạo lựa chọn khi cần. Chạy lại EX2 với hai thời điểm bỏ chọn.

Chưa có kết quả kiểm thử xác nhận sau sửa.
