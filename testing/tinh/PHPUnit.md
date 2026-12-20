# Kiểm thử đơn vị PHPUnit cho hai hàm giỏ hàng

Đặng Nhật Tinh (50.01.104.162), Nhóm 6. Phần này ứng với việc thứ hai của TV4: viết từ 20 kiểm thử đơn vị tham số hóa trở lên cho `kiemTraSoLuongMua` và `tinhTongGioHang`, dữ liệu lấy từ EP/BVA, rồi đo độ bao phủ nhánh.

## 1. Bộ kiểm thử

Mã kiểm thử nằm trong `Shopmee/tests/Unit/`. Cả ba file đều dùng `#[DataProvider]`: mỗi ca là một dòng dữ liệu có tên, và một hàm test chạy lần lượt qua từng dòng.

| File | Người viết | Số ca chạy mặc định | Nhóm `known-bug` |
|---|---|---:|---:|
| [CartRulesTest.php](../../Shopmee/tests/Unit/CartRulesTest.php) | Long | 20 (SM-UT-001 đến 020) | 0 |
| [CartRulesWhiteBoxTest.php](../../Shopmee/tests/Unit/CartRulesWhiteBoxTest.php) | Tinh | 9 (WB-SL, WB-TT, xem [Hop-trang.md](Hop-trang.md)) | 2 |
| [CartRulesEpBvaTest.php](../../Shopmee/tests/Unit/CartRulesEpBvaTest.php) | Tinh | 11 (SM-UT-021 đến 032) | 1 |

Phần của Tinh có 20 ca chạy mặc định và 3 ca ghi nhận lỗi biên 99. Bộ SM-UT-001 đến 020 của Long đã phủ phần lớn phân hoạch chính, nên các ca SM-UT-021 trở đi chỉ thêm những phân hoạch và giá trị biên mà bộ đó chưa có. Số thứ tự được đánh tiếp theo bộ của Long, để hai bộ ghép lại thành một bảng trong sheet TestCase.

## 2. Phân hoạch và giá trị biên cho kiemTraSoLuongMua

Theo R04.1, số lượng q hợp lệ khi q là số nguyên, 1 ≤ q ≤ 99 và q ≤ tồn kho S.

| Lớp | Mô tả | Ca của Long | Ca của Tinh |
|---|---|---|---|
| EP1, hợp lệ | q nguyên, 1 ≤ q ≤ min(99, S) | 005 đến 008 | 023, 025, 026, WB-SL-01, WB-SL-05 |
| EP2, không hợp lệ | q nguyên, q < 1 | 003, 004 | WB-SL-03 |
| EP3, không hợp lệ | q > S | 009, 010 | 024, WB-SL-04 |
| EP4, không hợp lệ | q > 99, dù vẫn ≤ S | | 027, WB-SL-06 (`known-bug`) |
| EP5, không hợp lệ | q không phải số nguyên | 001 (chuỗi), 002 (số thực) | 021 (null), 022 (bool), WB-SL-02 |

| Biên | Giá trị kiểm tra | Ca |
|---|---|---|
| Biên dưới 1 | 0, 1, 2 | 004, 005, 006 (Long) |
| Biên trên là tồn kho, S = 10 | 9, 10, 11 | 007, 008, 009 (Long) |
| Biên trên là tồn kho, S nhỏ nhất bằng 1 | 1, 2 | 023, 024 |
| Biên trên 99 | 98, 99, 100 | 025; 026 và WB-SL-05; 027 và WB-SL-06 |

Ca 026 và 027 đặt q = S = 99 và q = S = 100. Hai ca này tách riêng biên 99: ở q = S thì điều kiện tồn kho luôn thỏa, nên kết quả chỉ còn phụ thuộc vào giới hạn 99. Mã hiện tại không có giới hạn này, nên ca 027 không đạt.

## 3. Phân hoạch và giá trị biên cho tinhTongGioHang

Theo R04.3, tổng bằng Σ(đơn giá × số lượng) và giỏ rỗng có tổng bằng 0. Hàm trả về chuỗi có hai chữ số thập phân, theo kiểu `decimal` của cột `total_amount`.

| Lớp hoặc biên | Ca của Long | Ca của Tinh |
|---|---|---|
| Giỏ rỗng | 011 | WB-TT-01 |
| Một dòng, nhiều dòng, đổi thứ tự dòng | 012 đến 015, 017 | WB-TT-02 đến 04 |
| Đơn giá bằng 0 | 016, 017 | |
| Đơn giá có 2 chữ số lẻ | 018, 019 | WB-TT-05 |
| Đơn giá có 1 chữ số lẻ (`12.5`) | | 031 |
| Đơn giá không có phần lẻ (`15000`) | | 032 |
| Đơn giá nhỏ nhất khác 0 (`0.01`) | | 028, 029 |
| Số lượng ở biên 1 và 99 | | 028; 029, 030 |
| Số tiền rất lớn | 020 | |

Ca 029 (0,01 × 99 = 0,99) và WB-TT-05 (100 lần 0,10) nhắm vào lỗi làm tròn. Nếu hàm cộng bằng `float` thì kết quả sẽ lệch ở chữ số lẻ cuối.

## 4. Kết quả chạy

Chạy ngày 20/12/2026 trong container `shopmee-web` (PHP 8.2.37, PHPUnit 11.5.55, Xdebug 3.5.3).

| Lượt chạy | Kết quả |
|---|---|
| 20 ca của Tinh | 20/20 đạt |
| Nhóm `known-bug` (WB-SL-05, WB-SL-06, SM-UT-027) | WB-SL-05 đạt. WB-SL-06 và SM-UT-027 không đạt: hàm trả `true` cho q = 100 |
| Cả bộ Unit, đúng lệnh CI chạy | 41/41 đạt, 51 phép khẳng định |

Độ bao phủ do Xdebug đo trên `app/Domain/Cart`, chỉ với 20 ca của Tinh. Log và ảnh chụp nằm ở [5_MinhChung/TV4_Tinh](../../5_MinhChung/TV4_Tinh/README.md).

| Chỉ số | Kết quả |
|---|---:|
| Dòng | 9/9 (100%) |
| Nhánh | 11/11 (100%) |
| Đường đi theo Xdebug | 6/8 (75%) |

Học phần yêu cầu từ 80% nhánh trở lên, nên bộ kiểm thử đạt. Hai đường đi chưa phủ đã được giải thích ở mục 4 của [Hop-trang.md](Hop-trang.md): một đường không khả thi, đường còn lại là giỏ rỗng kiểu `Traversable`. Hàm gọi thật trong `OrderService` truyền vào mảng thường, và ca SM-UT-011 của Long đã phủ đường này.

![Báo cáo độ bao phủ CartRules](../../5_MinhChung/TV4_Tinh/06_bao-cao-html-CartRules.png)

CI của nhóm dùng PCOV. PCOV chỉ đo được độ bao phủ dòng, nên số liệu nhánh ở trên được đo riêng bằng Xdebug. Lệnh đo nằm trong [README.md](README.md).

## 5. Giới hạn

- Các ca chỉ kiểm tra hai hàm thuần. Việc tầng HTTP có chặn số lượng trước khi gọi hàm hay không thuộc phần kiểm thử API của Long.
- Kết luận về biên 99 phụ thuộc vào câu hỏi làm rõ C02 (xem [Hop-trang.md](Hop-trang.md), mục 5).
