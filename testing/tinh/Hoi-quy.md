# Kiểm thử hồi quy khi sửa BUG-03

Đặng Nhật Tinh (50.01.104.162), Nhóm 6

BUG-03 ([Issue #5](https://github.com/quocthai07/WinNux-software_testing/issues/5)): giỏ hàng nhận 100 sản phẩm, trong khi R04.1 chỉ cho mua từ 1 đến 99. Long phát hiện lỗi này ở TC-046. Khi phân tích hộp trắng, hai ca WB-SL-06 và SM-UT-027 cũng không đạt vì cùng nguyên nhân.

## 1. Cách thực hiện

1. Commit thứ nhất chỉ sửa phần kiểm thử: đưa 3 ca biên 99 vào lượt chạy mặc định và thêm 6 ca gọi API ở mức 99 và 100. Mã ứng dụng giữ nguyên nên bộ hồi quy phải báo lỗi.
2. Commit thứ hai sửa mã ứng dụng, sau đó chạy lại đúng bộ hồi quy đó.

Hai commit được đẩy riêng để GitHub Actions ghi lại đủ hai lượt chạy. Cả hai nằm trong [PR #16](https://github.com/quocthai07/WinNux-software_testing/pull/16).

## 2. Phần mã đã sửa

| File | Thay đổi |
|---|---|
| [CartRules.php](../../Shopmee/app/Domain/Cart/CartRules.php) | So số lượng với `min($stock, 99)` thay vì chỉ so với tồn kho |
| [AddToCartRequest.php](../../Shopmee/app/Http/Requests/Api/V1/AddToCartRequest.php), [UpdateCartItemRequest.php](../../Shopmee/app/Http/Requests/Api/V1/UpdateCartItemRequest.php) | Thêm `max:99` và câu báo lỗi |
| [CartService.php](../../Shopmee/app/Services/CartService.php), [OrderService.php](../../Shopmee/app/Services/OrderService.php) | Sửa câu báo lỗi cho đúng cả trường hợp vượt 99 |

Chỉ thêm `max:99` ở request thì chưa đủ. Khách có sẵn 40 sản phẩm rồi thêm 60 thì mỗi lần gửi đều dưới 99, nhưng tổng là 100. Vì vậy giới hạn phải nằm trong `CartRules`, là chỗ được gọi khi cộng dồn và khi đặt hàng.

## 3. Kết quả trước và sau khi sửa

Các ca liên quan trực tiếp đến BUG-03:

| Ca | Dữ liệu | Mong đợi theo R04.1 | Trước | Sau |
|---|---|---|---|---|
| WB-SL-05 | q = 99, tồn 200 | `true` | Đạt | Đạt |
| WB-SL-06 | q = 100, tồn 200 | `false` | Không đạt | Đạt |
| SM-UT-027 | q = 100, tồn 100 | `false` | Không đạt | Đạt |
| API, thêm 99 | giỏ trống, tồn 200 | HTTP 200, giỏ có 99 | Đạt | Đạt |
| API, thêm 100 | giỏ trống, tồn 200 | HTTP 422, giỏ trống | Không đạt | Đạt |
| API, cộng dồn 40 + 59 | giỏ có 40, tồn 200 | HTTP 200, giỏ có 99 | Đạt | Đạt |
| API, cộng dồn 40 + 60 | giỏ có 40, tồn 200 | HTTP 400, giỏ còn 40 | Không đạt | Đạt |
| API, sửa thành 99 | giỏ có 1, tồn 200 | HTTP 200, giỏ có 99 | Đạt | Đạt |
| API, sửa thành 100 | giỏ có 1, tồn 200 | HTTP 422, giỏ còn 1 | Không đạt | Đạt |

Tổng hợp theo bộ kiểm thử, chạy trên máy ngày 22/12/2026:

| Bộ kiểm thử | Trước | Sau |
|---|---|---|
| Unit | 42/44 đạt | 44/44 đạt |
| `CartTest` (gọi API) | 9/12 đạt | 12/12 đạt |
| Nhánh của `CartRules` (Xdebug) | 11/11 | 11/11 |

Log đầy đủ: [trước khi sửa](minh-chung/07_hoi-quy-truoc-sua.txt), [sau khi sửa](minh-chung/08_hoi-quy-sau-sua.txt).

Các ca đang đạt trước khi sửa vẫn đạt sau khi sửa. Chạy cả bộ Unit và Feature (156 ca) còn 2 ca không đạt: `test_admin_revenue_includes_shop_breakdown` và `test_checkout_with_momo_fails_when_external_api_fails`. Hai ca này đã không đạt từ trước khi sửa và không thuộc phạm vi BUG-03.

## 4. Kết quả trên GitHub Actions

| Lượt | Commit | PHPUnit Unit Tests | Playwright |
|---|---|---|---|
| Trước khi sửa | `806a314` | Không đạt ([lượt chạy](https://github.com/quocthai07/WinNux-software_testing/actions/runs/51039947865)) | Đạt |
| Sau khi sửa | `ffb0062` | Đạt ([lượt chạy](https://github.com/quocthai07/WinNux-software_testing/actions/runs/51040780781)) | Đạt |

![CI đỏ trước khi sửa](minh-chung/09_ci-do-truoc-sua.png)

![CI đỏ ở commit 806a314, xanh ở commit ffb0062](minh-chung/10_ci-do-sang-xanh.png)

CI chỉ chạy bộ Unit và Playwright. Kết quả 12 ca `CartTest` ở mục 3 là chạy trên máy.

## 5. Giới hạn

- Giao diện vẫn cho bấm lên 100 khi tồn kho còn đủ. Máy chủ từ chối và giao diện hiện câu báo lỗi của máy chủ.
- TC-046 của Long chưa được chạy lại bằng bộ chạy riêng. Ca "API, thêm 100" ở trên kiểm tra cùng tình huống.
