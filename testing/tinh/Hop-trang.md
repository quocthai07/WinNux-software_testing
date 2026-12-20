# Kiểm thử hộp trắng hai hàm giỏ hàng ShopMee

Đặng Nhật Tinh (50.01.104.162), Nhóm 6, lớp 2611COMP130701

Phần này thuộc Mục 5 của tiểu luận, ứng với việc đầu tiên của TV4 trong bảng phân công.

## 1. Hàm được chọn và cơ sở để viết kết quả mong đợi

| Tên dùng trong tiểu luận | Mã nguồn | Được gọi ở |
|---|---|---|
| `kiemTraSoLuongMua($soLuong, $tonKho)` | [`CartRules::allowsQuantity`](../../Shopmee/app/Domain/Cart/CartRules.php) | `CartService` khi thêm, cộng dồn và sửa giỏ; `OrderService` khi đặt hàng |
| `tinhTongGioHang($gioHang)` | [`CartRules::total`](../../Shopmee/app/Domain/Cart/CartRules.php) | `OrderService`, giá trị trả về được lưu vào `orders.total_amount` |

Hai quy tắc này vốn nằm rải rác trong `CartService` và `OrderService`. Long đã tách chúng ra lớp `CartRules` để kiểm thử độc lập ([phân tích của Long](../long/Hop-trang.md)). Phần dưới đây phân tích lại hai hàm theo yêu cầu của học phần: đánh số nút, vẽ CFG, tính V(G), lập tập đường cơ sở, thêm MC/DC cho điều kiện ghép và kiểm thử vòng lặp.

Kết quả mong đợi của mọi ca đều tính từ đặc tả của nhóm:

- R04.1: số lượng thêm vào giỏ là số nguyên từ 1 đến 99 và không vượt tồn kho.
- R04.3: tổng tiền bằng Σ(đơn giá × số lượng), giỏ rỗng thì tổng bằng 0.

Với hàm tính tổng, mỗi dòng đầu vào có `unit_price` là chuỗi số thập phân và `quantity` là số nguyên. Hàm trả về chuỗi có đúng hai chữ số thập phân, khớp với kiểu `decimal` của cột trong CSDL.

## 2. Hàm kiemTraSoLuongMua

### 2.1. Mã nguồn đánh số nút

```php
public static function allowsQuantity(mixed $quantity, int $stock): bool
{
    if (! is_int($quantity)) {          // 1
        return false;                   // 2
    }

    if ($quantity < 1                   // 3
        || $quantity > $stock) {        // 4
        return false;                   // 5
    }

    return true;                        // 6
}                                       // 7 (kết thúc)
```

Trong mã gốc, hai vế của `||` nằm cùng một dòng. Ở đây tách ra hai dòng để đánh số. PHP tính `||` theo kiểu ngắn mạch: nếu `q < 1` đúng thì vế `q > S` không được tính nữa. Vì vậy mỗi vế được coi là một nút quyết định riêng.

### 2.2. Đồ thị luồng điều khiển

![CFG kiemTraSoLuongMua](cfg/cfg_kiemTraSoLuongMua.png)

File gốc để chỉnh sửa: [cfg_kiemTraSoLuongMua.drawio](cfg/cfg_kiemTraSoLuongMua.drawio).

- 7 nút: 1, 2, 3, 4, 5, 6, 7.
- 9 cạnh: 1→2 (Đ), 1→3 (S), 3→5 (Đ), 3→4 (S), 4→5 (Đ), 4→6 (S), 2→7, 5→7, 6→7.
- 3 nút quyết định: 1, 3, 4 (tô cam trên hình).

### 2.3. Độ phức tạp V(G)

| Cách tính | Phép tính | V(G) |
|---|---|---|
| Theo cạnh và nút | E − N + 2 = 9 − 7 + 2 | 4 |
| Theo nút quyết định | P + 1 = 3 + 1 | 4 |
| Theo số miền | R1 (1-2-7-5-3), R2 (3-5-4), R3 (4-5-7-6), R4 (miền ngoài) | 4 |

Nếu gộp cả `q < 1 || q > S` thành một nút như cách làm của Bài 8.2 thì P = 2 và V(G) = 3. Nhóm tách thành hai nút để đếm đúng từng điều kiện đơn. Cách đếm này cũng giống cách Xdebug đếm nhánh, và cần cho phần MC/DC ở mục 2.5.

### 2.4. Tập đường cơ sở

P1 là đường cơ bản. Mỗi đường còn lại lật một nút quyết định của P1 (nút 1, 3, rồi 4).

| Đường | Các nút | Dữ liệu (q, S) | Mong đợi theo R04.1 | Mã ca |
|---|---|---|---|---|
| P1 | 1-3-4-6-7 | (5, 10) | `true`, vì 5 là số nguyên trong [1, 99] và ≤ 10 | WB-SL-01 |
| P2 | 1-2-7 | (2.5, 10) | `false`, vì 2,5 không phải số nguyên | WB-SL-02 |
| P3 | 1-3-5-7 | (0, 10) | `false`, vì 0 < 1 | WB-SL-03 |
| P4 | 1-3-4-5-7 | (11, 10) | `false`, vì 11 vượt tồn kho | WB-SL-04 |

Bốn ca này đi qua cả 6 nút lệnh và cả 6 cạnh ra của các nút quyết định, tức đạt 100% câu lệnh và 100% nhánh.

### 2.5. MC/DC cho điều kiện `q < 1 || q > S`

Đặt A là `q < 1`, B là `q > S`, quyết định D = A ∨ B.

| Ca | (q, S) | A | B | D | Ghi chú |
|---|---|---|---|---|---|
| WB-SL-03 | (0, 10) | Đ | S | Đ | So với WB-SL-01, chỉ A đổi và D đổi theo, nên A tác động độc lập |
| WB-SL-04 | (11, 10) | S | Đ | Đ | So với WB-SL-01, chỉ B đổi và D đổi theo, nên B tác động độc lập |
| WB-SL-01 | (5, 10) | S | S | S | Ca dùng chung cho cả hai cặp |
| (không có) | | Đ | Đ | Đ | Cần S < q < 1, tức tồn kho âm. Cột `stock_quantity` có kiểu `unsignedInteger` nên tổ hợp này không xảy ra, và MC/DC cũng không đòi hỏi nó |

MC/DC đạt với n + 1 = 3 ca. Ba ca này trùng với P1, P3 và P4, nên không phải viết thêm ca nào. Nút 1 (`is_int`) chỉ có một điều kiện, nên cặp WB-SL-02 và WB-SL-01 vừa phủ nhánh vừa đủ MC/DC cho nút này.

### 2.6. Biên 99 không có trên CFG

R04.1 giới hạn số lượng tối đa là 99, nhưng hàm chỉ so `q` với tồn kho. Lớp kiểm tra dữ liệu ở tầng HTTP cũng chỉ có `required|integer|min:1` ([AddToCartRequest](../../Shopmee/app/Http/Requests/Api/V1/AddToCartRequest.php), [UpdateCartItemRequest](../../Shopmee/app/Http/Requests/Api/V1/UpdateCartItemRequest.php)).

Nếu chỉ dựa vào CFG thì không bao giờ sinh ra ca cho biên này, vì trong mã không có nút nào chứa số 99. Đây là hạn chế của kiểm thử hộp trắng mà giáo trình nêu ở mục 8.1: hộp trắng không thấy được chức năng bị thiếu. Nhóm thêm hai ca phân tích giá trị biên lấy từ đặc tả:

| Mã ca | (q, S) | Mong đợi theo R04.1 | Kết quả |
|---|---|---|---|
| WB-SL-05 | (99, 200) | `true` | Đạt |
| WB-SL-06 | (100, 200) | `false` | Không đạt, hàm trả `true` |

Hai ca này được gắn nhóm `known-bug` và bị loại khỏi lượt chạy mặc định trong [phpunit.xml](../../Shopmee/phpunit.xml), để CI không báo đỏ vì một lỗi đã biết trong khi chờ sửa. Lỗi này sẽ được báo lên GitHub Issues và sửa bằng một PR ở phần kiểm thử hồi quy (Mục 8). Riêng mức 99 hiện vẫn là câu hỏi làm rõ C02 (xem mục 5).

## 3. Hàm tinhTongGioHang

### 3.1. Mã nguồn đánh số nút

```php
public static function total(iterable $items): string
{
    $total = BigDecimal::zero();                              // 1
    foreach ($items as $item) {                               // 2
        $total = $total->plus(BigDecimal::of($item['unit_price'])
            ->multipliedBy($item['quantity']));               // 3
    }

    return (string) $total->toScale(2);                       // 4
}                                                             // 5 (kết thúc)
```

### 3.2. Đồ thị luồng điều khiển

![CFG tinhTongGioHang](cfg/cfg_tinhTongGioHang.png)

File gốc: [cfg_tinhTongGioHang.drawio](cfg/cfg_tinhTongGioHang.drawio).

- 5 nút: 1, 2, 3, 4, 5.
- 5 cạnh: 1→2, 2→3 (Đ, còn dòng), 3→2 (quay lại đầu vòng), 2→4 (S, hết dòng), 4→5.
- 1 nút quyết định: nút 2.

### 3.3. Độ phức tạp V(G)

| Cách tính | Phép tính | V(G) |
|---|---|---|
| Theo cạnh và nút | 5 − 5 + 2 | 2 |
| Theo nút quyết định | 1 + 1 | 2 |
| Theo số miền | R1 (vòng 2-3-2), R2 (miền ngoài) | 2 |

### 3.4. Tập đường cơ sở

| Đường | Các nút | Dữ liệu | Mong đợi theo R04.3 | Mã ca |
|---|---|---|---|---|
| T1 | 1-2-4-5 | giỏ rỗng | `"0.00"` | WB-TT-01 |
| T2 | 1-2-3-2-4-5 | 1 dòng, 100.000 đ × 2 | `"200000.00"` | WB-TT-02 |

### 3.5. Kiểm thử vòng lặp

Bộ số lần lặp chuẩn cho vòng lặp đơn là 0, 1, 2, m, n−1, n, n+1. Đặc tả chưa quy định số dòng tối đa n trong một giỏ hay một đơn, nên chưa làm được ba ca n−1, n, n+1. Điểm này nằm trong câu hỏi làm rõ ở mục 5. Nhóm thêm một ca lặp 100 lần để kiểm tra việc cộng dồn số lẻ.

| Số lần lặp | Mã ca | Dữ liệu | Mong đợi (tính tay) |
|---|---|---|---|
| 0 | WB-TT-01 | `[]` | `0.00` |
| 1 | WB-TT-02 | 100.000 × 2 | `200000.00` |
| 2 | WB-TT-03 | 100.000 × 2 và 75.000 × 1 | `275000.00` |
| m = 5 | WB-TT-04 | 10.000 × 1, 20.000 × 2, 30.000 × 3, 40.000 × 4, 50.000 × 5 | 10.000 + 40.000 + 90.000 + 160.000 + 250.000 = `550000.00` |
| 100 | WB-TT-05 | 100 dòng, mỗi dòng 0,10 × 1 | `10.00` |

Ca 100 lần lặp dùng để bắt lỗi làm tròn: nếu cộng bằng `float`, 100 lần 0,1 cho ra 9,9999… chứ không ra đúng 10.

### 3.6. Dòng dữ liệu

| Biến | def (nút) | use (nút, loại) | Cặp du | Ca phủ |
|---|---|---|---|---|
| `$total` | 1 | 4, c-use | (1, 4) | WB-TT-01 |
| `$total` | 1 | 3, c-use | (1, 3) | WB-TT-02 |
| `$total` | 3 | 4, c-use | (3, 4) | WB-TT-02 |
| `$total` | 3 | 3, c-use ở vòng sau | (3, 3) | WB-TT-03 |
| `$item` | 2 | 3, c-use | (2, 3) | WB-TT-02 |

Không có bất thường ur, du hay dd: `$total` luôn được gán trước khi dùng, và giá trị nào được gán cũng được dùng lại sau đó.

## 4. Kết quả chạy

Chạy ngày 20/12/2026 trong container `shopmee-web` (PHP 8.2.37, PHPUnit 11.5.55, Xdebug 3.5.3). Mã kiểm thử: [CartRulesWhiteBoxTest.php](../../Shopmee/tests/Unit/CartRulesWhiteBoxTest.php).

| Lượt chạy | Kết quả |
|---|---|
| 9 ca hộp trắng (WB-SL-01 đến 04, WB-TT-01 đến 05) | 9/9 đạt |
| Nhóm `known-bug` (WB-SL-05, 06) | WB-SL-05 đạt, WB-SL-06 không đạt: với q = 100 hàm trả `true`, trong khi R04.1 yêu cầu `false` |
| Cả bộ Unit (20 ca của Long, 9 ca ở trên, 1 ca mẫu của Laravel) | 30/30 đạt, nhóm `known-bug` không chạy |

Độ bao phủ do Xdebug đo trên `app/Domain/Cart`, chỉ tính 9 ca ở trên:

| Chỉ số | Kết quả |
|---|---:|
| Dòng | 9/9 (100%) |
| Nhánh | 11/11 (100%) |
| Đường đi theo Xdebug | 6/8 (75%) |

Mục tiêu của học phần là từ 80% nhánh trở lên, nên hai hàm đã đạt.

Xdebug đếm đường đi trên các khối lệnh của máy ảo PHP chứ không trên CFG ở mức mã nguồn, nên số đường của Xdebug lệch với V(G). Hai đường chưa phủ là:

- Ở `allowsQuantity`, Xdebug liệt kê 5 đường, đã phủ 4. Đường thứ năm không thể xảy ra: khi `q < 1` đúng thì cả biểu thức `||` đúng, nên không thể đi tới `return true`. Bốn đường đã phủ chính là P1 đến P4.
- Ở `total`, Xdebug liệt kê 3 đường, đã phủ 2. Đường còn lại là vòng lặp rỗng trên một đối tượng `Traversable` như `ArrayIterator`. Ở mức mã nguồn, đường này vẫn là T1. Ca SM-UT-011 của Long đi qua đường này, nên khi chạy cả bộ Unit thì đạt 7/8.

## 5. Câu hỏi làm rõ và giới hạn

1. C02, biên 99: bảng phân công ngày 18/12 ghi R04.1 là 1–99, còn bản kế hoạch nháp coi 99 là giới hạn dự kiến. Nhóm cần chốt trước khi coi WB-SL-06 là lỗi chính thức.
2. Đặc tả chưa có số dòng tối đa trong giỏ hoặc đơn, nên phần kiểm thử vòng lặp còn thiếu n−1, n, n+1.
3. Hàm tính tổng không làm tròn đơn giá có hơn hai chữ số lẻ và không kiểm tra giới hạn của cột CSDL. Những đầu vào nằm ngoài hợp đồng này không được dùng để kết luận lỗi.
4. Độ bao phủ ở trên chỉ đo cho hai hàm, chưa đo toàn bộ mã Laravel.

Cách chạy lại các ca trên: xem [README.md](README.md).
