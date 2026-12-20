# Kiểm thử hộp trắng giỏ hàng ShopMee

**Nguyễn Hoàng Long · 50.01.104.085**

Nhóm 6, COMP1307. Vòng local ngày 20/12/2026 trên nền `eef81c8` cùng thay đổi chưa commit.

Hai hàm dự kiến ở mục 6.2 của [kế hoạch](../../Ke_hoach_kiem_thu_nhap_ShopMee_Nhom_6.md) chưa có tên riêng trong bản gốc. [CartRules.php](../../Shopmee/app/Domain/Cart/CartRules.php) tách quy tắc từ [CartService](../../Shopmee/app/Services/CartService.php) và [OrderService](../../Shopmee/app/Services/OrderService.php). Các dịch vụ đều gọi mã được kiểm thử. [CartRulesTest.php](../../Shopmee/tests/Unit/CartRulesTest.php) dùng PHPUnit thuần, không cần máy chủ hoặc CSDL. Dữ liệu và giá trị mong đợi của từng mã nằm trong bảng Unit ở [tệp Excel](outputs/01a29245-97a7-7fc0-be0a-a8425ba9b0a0/ShopMee_F04_Long.xlsx).

## 1. Kiểm tra số lượng mua

`CartRules::allowsQuantity(mixed $quantity, int $stock): bool` tương ứng với `kiemTraSoLuongMua`. Hàm nhận tổng số lượng của một biến thể sau thao tác và tồn hiện tại. Hàm trả về đúng khi số lượng là số nguyên PHP trong [1, S]. Với S = 0, mọi số lượng dương đều bị từ chối.

**Phân biệt đầu vào HTTP và đầu vào hàm.** Hai Form Request kiểm tra `required|integer|min:1`. Giá trị như chuỗi `"2"` có thể qua lớp HTTP và được chuẩn hóa thành số nguyên. Ca SM-UT-001 truyền chuỗi thẳng vào hàm để kiểm tra hợp đồng bên trong. Khi thêm trùng biến thể, dịch vụ kiểm tra cả lượng gửi lên và lượng cộng dồn. Mã hiện tại không quy định mức tối đa 99. Sơn và Long cần xác nhận C02 trước khi thêm biên này.

### CFG và độ phức tạp

Đồ thị biểu diễn ba phép thử, tách hai vế của `||` theo thứ tự đánh giá ngắn mạch. Các lệnh trả về cùng đi tới một nút kết thúc.

```mermaid
flowchart TD
    A([A. Bắt đầu]) --> B{B. q là int?}
    B -- Không --> C[C. Trả false do kiểu]
    B -- Có --> D{"D. q < 1?"}
    D -- Có --> F[F. Trả false do số lượng]
    D -- Không --> E{"E. q > S?"}
    E -- Có --> F
    E -- Không --> G[G. Trả true]
    C --> H([H. Kết thúc])
    F --> H
    G --> H
```

Với một thành phần liên thông, **V(G) = E − N + 2 = 10 − 8 + 2 = 4**. Nếu chỉ đếm hai câu lệnh `if`, ta sẽ bỏ qua việc PHP có thể không đánh giá vế phải của `||`.

| Đường độc lập | Nút đi qua | Dữ liệu điển hình (q, S) | Kết quả | Mã SM-UT |
|---|---|---|---|---|
| Q1 | A B C H | ("2", 10), (1.5, 10) | false | 001, 002 |
| Q2 | A B D F H | (−1, 10), (0, 10) | false | 003, 004 |
| Q3 | A B D E F H | (11, 10), (1, 0) | false | 009, 010 |
| Q4 | A B D E G H | (1, 10), (2, 10), (9, 10), (10, 10) | true | 005–008 |

Có thể đối chiếu tác động độc lập của từng điều kiện bằng các cặp sau.

| Điều kiện thay đổi | Cặp SM-UT | Giải thích |
|---|---|---|
| Kiểu dữ liệu | 001 và 006 | Chuỗi "2" bị loại, số nguyên 2 hợp lệ. |
| q < 1 | 004 và 005 | q đổi từ 0 sang 1 khi S = 10. Vế q > S sẽ sai ở cả hai giá trị nếu được tính. |
| q > S | 008 và 009 | q đổi từ 10 sang 11 khi S = 10. Vế q < 1 luôn sai. |

## 2. Tính tổng tiền các dòng đã chọn

`CartRules::total(iterable $items): string` tương ứng với `tinhTongGioHang`. Checkout lọc các dòng được chọn và kiểm tra tồn trước khi tính tổng. Mỗi dòng truyền vào có `unit_price` là chuỗi thập phân với tối đa hai chữ số lẻ và `quantity` là số nguyên dương. Giá lấy từ biến thể ở thời điểm đặt. Hàm trả về chuỗi thập phân có đúng hai chữ số lẻ để lưu vào `orders.total_amount`. Controller giữ kiểu số của phản hồi API.

Công thức là tổng các tích đơn giá × số lượng. Dùng `BigDecimal` từ `brick/math` 0.14.8 đã có trong lockfile để tránh sai số nhị phân của số thực. Hàm không làm tròn giá có hơn hai chữ số lẻ và không tự kiểm tra giới hạn cột CSDL. Giá trị ngoài hợp đồng này chưa được dùng để kết luận lỗi.

### CFG và độ phức tạp

```mermaid
flowchart TD
    A([A. Bắt đầu]) --> B[B. Tổng bằng 0]
    B --> C{C. Còn dòng?}
    C -- Có --> D[D. Cộng đơn giá nhân số lượng]
    D --> C
    C -- Không --> E[E. Trả chuỗi với hai chữ số lẻ]
    E --> F([F. Kết thúc])
```

**V(G) = 6 − 6 + 2 = 2**. Hai đường cơ sở gồm bỏ qua vòng lặp và đi qua thân vòng một lần. Đường lặp nhiều lần dùng lại cạnh đã có.

| Đường | Nút đi qua | Số vòng | Mã SM-UT và mục đích |
|---|---|---:|---|
| T1 | A B C E F | 0 | 011, giỏ rỗng trả `0.00` |
| T2 | A B C D C E F | 1 | 012, 013, 016, 018, 020. Kiểm tra một dòng, số lượng lớn hơn 1, giá 0, số thập phân và tổng lớn |
| T2 lặp | A B C (D C)ⁿ E F | 2–3 | 014, 015, 017, 019. Kiểm tra 275.000 đ, đảo thứ tự, dòng miễn phí và 0,10 × 3 + 19,99 × 2 = 40,28 |

Cả 10 bộ dữ liệu của hàm tổng đều được kiểm tra ở dạng mảng và `ArrayIterator`. Đây là 10 ca với 20 phép khẳng định. Giá trị đối chiếu được khai báo trước trong bộ dữ liệu, độc lập với hàm cần thử.

## 3. Kết quả và giới hạn phép đo

PHPUnit 11.5.55, PHP 8.2.37 và Xdebug 3.5.3. [Log PHPUnit](evidence/unit.txt) ghi nhận 20/20 ca, 30 phép khẳng định. Lệnh ở [hướng dẫn](README.md) chỉ đo thư mục `app/Domain/Cart`, hiện chứa đúng hai hàm trên.

| Chỉ số Xdebug | Kết quả |
|---|---:|
| Phương thức | 2/2 |
| Dòng thực thi | 9/9 (100%) |
| Nhánh | 11/11 (100%) |
| Đường đi do công cụ liệt kê | 7/8 (87,5%) |

[Chi tiết từng đường đi](evidence/paths.txt) dùng số thứ tự khối lệnh PHP, khác ký hiệu nút CFG ở mức mã nguồn. Hàm số lượng đi qua 4/5 đường và hàm tính tổng qua 3/3. Đường `0 → 10 → 15 → 18` có số lần đi qua bằng 0. Bỏ qua khối 13 nghĩa là `q < 1` đã đúng, vì thế `q < 1 || q > S` phải đúng và phải tới khối 16 trả `false`. Không thể tới khối 18 trả `true` theo đường này. Vòng lặp rỗng trên mảng và trên bộ lặp có hai đường ở mức lệnh máy ảo PHP nhưng cùng là T1 ở mức mã nguồn.

Tất cả các lệnh trả về và thân vòng lặp đều đã chạy. Kết quả bao phủ trên chỉ áp dụng cho hai hàm, chưa đo toàn bộ Laravel hoặc mã React.
