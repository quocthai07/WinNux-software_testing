# [BUG-07] Ô tìm kiếm trang chủ luôn trả về toàn bộ sản phẩm, bỏ qua từ khóa và danh mục đang chọn

Nhãn: bug, severity:high, priority: P1.

**Mã yêu cầu / Test Case liên quan:** R03.1, R03.2, R03.4 / TC-031, TC-033, TC-034, TC-038

**Severity:** High (Cao)

**Priority:** P1 - Khẩn cấp

**Môi trường:** Ubuntu 24.04, PHP 8.3.6, Laravel 12.62, MySQL 8.0.46, Chromium. FullTestDataSeeder, mã nguồn ab66150.

## Các bước tái hiện

1. Mở http://localhost:5173, bật F12 > Network.
2. Nhập "Tai nghe", bấm Tìm kiếm.
3. Lặp lại với "xyzkhongco" và "`<script>alert(1)</script>`".
4. Chọn danh mục Laptop & Văn phòng, nhập "chuột", bấm Tìm kiếm.

## Kết quả mong đợi (theo đặc tả)

"Tai nghe" chỉ ra Tai nghe Bluetooth ShopMee Pro. Hai từ khóa không khớp cho danh sách trống và báo không tìm thấy. Danh mục + "chuột" chỉ ra Chuột công thái học Silent.

## Kết quả thực tế

Cả 4 lần đều HTTP 200 và hiện đủ 12 sản phẩm, không có thông báo không tìm thấy. Yêu cầu gửi đi là /products/search?keyword=..., không có category_id. Danh mục tự nhảy về Tất cả.

Tái hiện 2/2 lượt.

## Bằng chứng

Nhật ký yêu cầu:

```text
TC-031  GET /products/search?keyword=Tai nghe&page=[object Object] 200
TC-033  GET /products/search?keyword=xyzkhongco&page=[object Object] 200
TC-034  GET /products/search?keyword=<script>alert(1)</script>&page=[object Object] 200
TC-038  GET /products/search?keyword=chuột&page=[object Object] 200
```

Ảnh đính kèm: [TC-031.png](anh/TC-031.png), [TC-033.png](anh/TC-033.png), [TC-034.png](anh/TC-034.png), [TC-038.png](anh/TC-038.png)

## Phân tích nguyên nhân gốc (5 Whys)

1. Trang chủ hiện đủ 12 sản phẩm vì API trả về cả 12.
2. API không lọc vì không nhận được từ khóa.
3. API đọc tham số q (PublicProductController.php dòng 161) nhưng giao diện gửi keyword (Home.jsx dòng 69).
4. Hàm searchProducts còn xóa danh mục đang chọn (Home.jsx dòng 66) nên không gửi category_id.
5. Giao diện và API chưa thống nhất hợp đồng tham số, chưa có kiểm thử tìm kiếm từ đầu đến cuối.

## Ghi chú

Liên quan Issue #4 của Thái (cùng hiện tượng với từ khóa !@#$%). TC-035 gọi thẳng API với q=!@#$% trả về 0 sản phẩm, nên nguyên nhân trực tiếp của #4 là sai tên tham số. Thiếu escape là điểm yếu riêng của API: q chỉ gồm % vẫn trả về đủ 12 sản phẩm. Trang chủ cũng chưa có dòng báo không tìm thấy khi danh sách trống.
