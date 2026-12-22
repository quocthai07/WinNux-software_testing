# Kiểm thử đơn vị PHPUnit cho hai hàm giỏ hàng

Đặng Nhật Tinh (50.01.104.162), Nhóm 6

Đã xây dựng bộ kiểm thử đơn vị cho hai hàm `kiemTraSoLuongMua` và `tinhTongGioHang`. Dữ liệu kiểm thử được chọn từ phân lớp tương đương (EP), phân tích giá trị biên (BVA) và các đường đi đã xác định trong phần hộp trắng. Bộ kiểm thử chạy bằng PHPUnit, đo độ bao phủ nhánh bằng Xdebug và có log, ảnh cùng báo cáo HTML đi kèm.

## 1. Bộ kiểm thử

Đã bổ sung hai file `CartRulesWhiteBoxTest.php` và `CartRulesEpBvaTest.php` trong `Shopmee/tests/Unit/`, chạy cùng bộ `CartRulesTest.php` mà Long đã viết. Cả ba file đều dùng `#[DataProvider]`: mỗi ca là một dòng dữ liệu có tên, và một hàm test chạy lần lượt qua từng dòng.

| File | Nội dung | Số ca | Ca biên 99 |
|---|---|---:|---:|
| [CartRulesTest.php](../../Shopmee/tests/Unit/CartRulesTest.php) | Bộ kiểm thử đã có của Long | 20 (SM-UT-001 đến 020) | 0 |
| [CartRulesWhiteBoxTest.php](../../Shopmee/tests/Unit/CartRulesWhiteBoxTest.php) | Các ca hộp trắng từ đường cơ sở, MC/DC và vòng lặp | 9 (WB-SL, WB-TT, xem [Hop-trang.md](Hop-trang.md)) | 2 |
| [CartRulesEpBvaTest.php](../../Shopmee/tests/Unit/CartRulesEpBvaTest.php) | Các ca EP/BVA bổ sung | 11 (SM-UT-021 đến 032, trừ 027) | 1 |

Tổng cộng đã viết 20 ca và 3 ca kiểm tra biên 99. Ba ca biên 99 ban đầu nằm trong nhóm `known-bug` để chạy riêng, từ khi sửa BUG-03 thì chạy cùng bộ Unit. Các ca EP/BVA bổ sung dựa trên việc đối chiếu với bộ SM-UT-001 đến 020 của Long, tập trung vào những phân hoạch và giá trị biên còn thiếu. Mã ca được đánh số tiếp từ SM-UT-021 để ghép hai bộ vào cùng bảng TestCase.

## 2. Phân hoạch và giá trị biên cho kiemTraSoLuongMua

Theo R04.1, số lượng q hợp lệ khi q là số nguyên, 1 ≤ q ≤ 99 và q ≤ tồn kho S.

| Lớp | Mô tả | Ca đã có (Long) | Ca bổ sung |
|---|---|---|---|
| EP1, hợp lệ | q nguyên, 1 ≤ q ≤ min(99, S) | 005 đến 008 | 023, 025, 026, WB-SL-01, WB-SL-05 |
| EP2, không hợp lệ | q nguyên, q < 1 | 003, 004 | WB-SL-03 |
| EP3, không hợp lệ | q > S | 009, 010 | 024, WB-SL-04 |
| EP4, không hợp lệ | q > 99, dù vẫn ≤ S | | 027, WB-SL-06 |
| EP5, không hợp lệ | q không phải số nguyên | 001 (chuỗi), 002 (số thực) | 021 (null), 022 (bool), WB-SL-02 |

| Biên | Giá trị kiểm tra | Ca |
|---|---|---|
| Biên dưới 1 | 0, 1, 2 | 004, 005, 006 (Long) |
| Biên trên là tồn kho, S = 10 | 9, 10, 11 | 007, 008, 009 (Long) |
| Biên trên là tồn kho, S nhỏ nhất bằng 1 | 1, 2 | 023, 024 |
| Biên trên 99 | 98, 99, 100 | 025; 026 và WB-SL-05; 027 và WB-SL-06 |

Ca 026 và 027 dùng q = S = 99 và q = S = 100 để kiểm tra riêng biên 99. Khi q = S, điều kiện tồn kho đã thỏa nên kết quả chỉ còn phụ thuộc vào giới hạn 99. Trước khi sửa BUG-03, mã chưa kiểm tra giới hạn này nên ca 027 không đạt.

## 3. Phân hoạch và giá trị biên cho tinhTongGioHang

Theo R04.3, tổng bằng Σ(đơn giá × số lượng) và giỏ rỗng có tổng bằng 0. Hàm trả về chuỗi có hai chữ số thập phân, theo kiểu `decimal` của cột `total_amount`.

| Lớp hoặc biên | Ca đã có (Long) | Ca bổ sung |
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

Ca 029 (0,01 × 99 = 0,99) và WB-TT-05 (100 lần 0,10) kiểm tra độ chính xác khi tính tiền. Các phép tính này giúp phát hiện sai số có thể xuất hiện nếu cộng bằng `float`.

## 4. Kết quả chạy

Số liệu dưới đây là của lần chạy trước khi sửa BUG-03. Sau khi sửa, cả 23 ca đều đạt và bộ Unit đạt 44/44, xem [Hoi-quy.md](Hoi-quy.md).

Bộ kiểm thử đã chạy ngày 20/12/2026 trong container `shopmee-web`, với PHP 8.2.37, PHPUnit 11.5.55 và Xdebug 3.5.3. Kết quả từng lượt chạy:

| Lượt chạy | Kết quả | Minh chứng |
|---|---|---|
| Bộ 20 ca bổ sung | 20/20 đạt | [Log 20 ca](minh-chung/02_chay-20-ca.txt) |
| Nhóm `known-bug` (WB-SL-05, WB-SL-06, SM-UT-027) | WB-SL-05 đạt. WB-SL-06 và SM-UT-027 không đạt: hàm trả `true` cho q = 100 | [Log biên 99](minh-chung/04_known-bug-bien-99.txt) |
| Cả bộ Unit, cùng lệnh với CI và loại nhóm `known-bug` | 41/41 đạt, 51 phép khẳng định | [Log bộ Unit](minh-chung/05_bo-unit-nhu-ci.txt) |

Độ bao phủ trên `app/Domain/Cart` được đo bằng bộ 20 ca bổ sung. [Log Xdebug](minh-chung/03_do-bao-phu-nhanh.txt) và [báo cáo HTML](minh-chung/coverage-html/index.html) ghi nhận các chỉ số sau:

| Chỉ số | Kết quả |
|---|---:|
| Dòng | 9/9 (100%) |
| Nhánh | 11/11 (100%) |
| Đường đi theo Xdebug | 6/8 (75%) |

Với 11/11 nhánh được thực thi, bộ kiểm thử đạt mục tiêu từ 80% nhánh trở lên trong phạm vi hai hàm. Hai đường đi chưa phủ được giải thích ở mục 4 của [Hop-trang.md](Hop-trang.md): một đường không khả thi, đường còn lại là giỏ rỗng kiểu `Traversable`. Hàm gọi thật trong `OrderService` truyền vào mảng thường, và ca SM-UT-011 của Long đã phủ đường này.

![Báo cáo độ bao phủ CartRules](minh-chung/06_bao-cao-html-CartRules.png)

CI của nhóm được cấu hình dùng PCOV. Lượt đo riêng ở trên sử dụng Xdebug để có số liệu về nhánh. Các lệnh chạy lại nằm trong [README.md](README.md).

## 5. Giới hạn

- Phạm vi kiểm thử gồm hai hàm thuần. Việc tầng HTTP có chặn số lượng trước khi gọi hàm hay không thuộc phần kiểm thử API của Long.
- CI chỉ chạy bộ Unit và Playwright. Các ca gọi API trong `CartTest` chạy trên máy.
