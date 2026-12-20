# ShopMee · Kiểm thử giỏ hàng F04

**Nguyễn Hoàng Long** — 50.01.104.085, Nhóm 6, COMP1307

Vòng kiểm thử local ngày **20/12/2026** sử dụng mã nguồn [eef81c8](https://github.com/quocthai07/WinNux-software_testing/commit/eef81c8dd33d3586157c53de17467afe8dc974b3) cùng các thay đổi trong gói này. Phiên bản kế hoạch TP-SM-N6 0.1 đang chờ nhóm duyệt. Các số liệu dưới đây là kết quả kỹ thuật của vòng chạy này.

## Kết quả bàn giao

| Nội dung | Kết quả | Minh chứng |
|---|---|---|
| 20 ca giỏ hàng, SM-F04-001 đến 020 | 20 đạt, 371 phép khẳng định trên API và CSDL | [Excel gồm RTM, F04, Unit](outputs/01a29245-97a7-7fc0-be0a-a8425ba9b0a0/ShopMee_F04_Long.xlsx) và [log F04](evidence/f04.txt) |
| 20 unit test, SM-UT-001 đến 020 | 20 đạt, 30 phép khẳng định | [Phân tích hai hàm, CFG, V(G)](Hop-trang.md) và [log Xdebug](evidence/unit.txt) |
| Phạm vi đo của CartRules | 9/9 dòng, 11/11 nhánh, 7/8 đường đi. Một đường bất khả thi. | [Dữ liệu đường đi](evidence/paths.txt) |
| Kiểm tra tổng tiền trên trình duyệt | 4 trạng thái chọn hàng đều khớp | [Log Chrome](evidence/ui.txt) |
| Hỗ trợ F05 về COD, quyền sở hữu, hoàn kho và hoàn tác | 3 ca đạt, 34 phép khẳng định trên SQLite | [Log hỗ trợ F05](evidence/f05.txt) |
| Hai khách tranh mua SP_B trên MySQL | 1 đơn, tồn 0. Khách còn lại nhận HTTP 500. Cần chốt phản hồi. | [Log RR12](evidence/rr12.txt) và [bản nháp Issue](RR12.md) |
| Bộ PHPUnit mặc định | Bản gốc 82/84 đạt. Bản hiện tại 125/127 đạt. Cùng 2 ca lỗi. | [Mã gốc](evidence/baseline.txt) và [sau thay đổi](evidence/suite.txt) |

Bộ mặc định tăng 43 ca, gồm 20 unit, 20 F04 và 3 ca hỗ trợ. RR12 dùng hai kết nối MySQL và chạy riêng. Các kiểm tra hỗ trợ không cộng vào chỉ tiêu 20 F04, 20 unit hoặc 10 kịch bản UI của nhóm. Chưa chạy GitHub Actions, chưa tạo Issue và chưa có xác nhận rà soát chéo.

### Hai ca lỗi đã có trên bản gốc

- [AdminApiTest.php](../../Shopmee/tests/Feature/AdminApiTest.php) dòng 452 yêu cầu `data.shops` là `true`, trong khi API trả danh sách hai cửa hàng. Đối chiếu hợp đồng API trước khi sửa phép khẳng định.
- [MomoPaymentTest.php](../../Shopmee/tests/Feature/MomoPaymentTest.php) dòng 138 kỳ vọng HTTP 400 khi cổng thanh toán lỗi. [MomoService](../../Shopmee/app/Services/MomoService.php) chuyển sang mô phỏng và API trả 201. MoMo nằm ngoài phạm vi COD của bản nháp.

Cả hai ca được giữ nguyên. Mã gốc được xuất từ Git vào thư mục tạm trong container, dùng cùng phiên bản thư viện và chạy với cấu hình PHPUnit của kho.

## Cài đặt và chạy lại

Chạy trong PowerShell tại thư mục có `docker-compose.yml`. Môi trường đã thử gồm Windows, Docker Desktop, Compose 5.7.0, PHP 8.2.37, Laravel 12.62.0, MySQL 8.0.46, SQLite 3.46.1, Node 20.20.2, npm 10.8.2, Vite 8.0.14 và PHPUnit 11.5.55.

```powershell
docker desktop start
docker compose -f docker-compose.yml -f testing/long/compose.local.yaml up -d --build
docker compose ps
docker logs --tail 12 shopmee-web
docker logs --tail 10 shopmee-ui
```

Lần đầu, chờ Composer hoàn tất và Apache khởi động. Tệp [compose.local.yaml](compose.local.yaml) giới hạn cổng web ở 127.0.0.1, giữ MySQL trong mạng Docker, dùng phiên lưu trên tệp và cài giao diện bằng `npm ci`. Compose nạp [dữ liệu mẫu](../../db-init/01-shopmee-seed.sql) khi volume MySQL còn trống. Nếu đã có `Shopmee/.env`, kiểm tra `DB_HOST=db` và `DB_DATABASE=shopmee` trước khi dùng cấu hình này. Không commit `.env`.

- [Giao diện](http://localhost:5173) và [API sản phẩm](http://localhost:8080/api/v1/products). [phpMyAdmin](http://localhost:8081) chỉ dùng cục bộ.
- Tài khoản mẫu `khach1@shopmee.vn` và `khach3@shopmee.vn` dùng mật khẩu thử `12345678` trong [seeder](../../Shopmee/database/seeders/FullTestDataSeeder.php). Chỉ dùng trên dữ liệu thử.
- Kiểm tra nhanh qua HTTP thành công với 12 sản phẩm ở trang đầu và tài khoản thứ ba có giỏ trống. Thêm biến thể 1 số lượng 1, đọc lại tồn 50, xóa đúng dòng vừa tạo, xác nhận số lượng về 0 và đăng xuất.
- Với giỏ mẫu của tài khoản thứ nhất, mở [giỏ hàng](http://localhost:5173/cart), chọn cả hai dòng, chỉ dòng 2 × 590.000 đ, bỏ hết, rồi chỉ dòng 1 × 150.000 đ. Chrome 158 qua Playwright ghi nhận lần lượt **1.330.000, 1.180.000, 0 và 150.000 đ**. Phiên thử đăng nhập bằng API, chỉ thay đổi ô chọn và đã đăng xuất. Đây là kiểm tra bổ sung trên dữ liệu seed, tách khỏi ca F04 dùng dữ liệu giả lập bên dưới.
- Build giao diện bằng `docker exec shopmee-ui npm run build -- --outDir /tmp/shopmee-build` đã thành công. Để dừng các dịch vụ mà vẫn giữ dữ liệu, chạy `docker compose -f docker-compose.yml -f testing/long/compose.local.yaml stop`. Để bật lại cấu hình đã tạo, dùng `docker compose -f docker-compose.yml -f testing/long/compose.local.yaml start`.

### Lệnh kiểm thử

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testdox tests/Unit/CartRulesTest.php
docker exec shopmee-web php vendor/bin/phpunit --colors=never --testdox tests/Feature/CartF04Test.php
docker exec shopmee-web php vendor/bin/phpunit --colors=never --testdox tests/Feature/CheckoutStockTest.php
docker exec -e DB_CONNECTION=mysql -e DB_DATABASE=information_schema -e DB_HOST=db shopmee-web php vendor/bin/phpunit --testdox --colors=never tests/Integration/LastStockMySqlTest.php
docker exec shopmee-web php vendor/bin/phpunit --colors=never
```

Với RR12, giữ nguyên đường dẫn tệp test và các tùy chọn môi trường. Chỉ test đó dùng MySQL. Bộ mặc định dùng SQLite trong bộ nhớ theo [phpunit.xml](../../Shopmee/phpunit.xml). Lệnh cuối trả mã thoát 1 vì hai ca đã nêu ở trên.

Xdebug 3.5.3 đã cài trong container hiện tại, chỉ nạp khi đo. Khi tạo lại container, cài lại nếu thiếu rồi chạy lệnh đo sau.

```powershell
docker exec shopmee-web sh -c 'test -f "$(php-config --extension-dir)/xdebug.so" || IPE_DONT_ENABLE=1 install-php-extensions xdebug'
docker exec shopmee-web php -d memory_limit=768M -dzend_extension=xdebug -d 'xdebug.mode=coverage' vendor/bin/phpunit --no-configuration --bootstrap vendor/autoload.php --coverage-filter app/Domain/Cart --path-coverage --coverage-text --colors=never --testdox tests/Unit/CartRulesTest.php
```

## Cách đọc bảng ca và quy tắc F04

Sheet **RTM** tổng hợp 6 yêu cầu con đề xuất và đếm kết quả theo trạng thái từ **F04**. Sheet **Unit** tách riêng kiểm thử hộp trắng. Kết quả thực tế cho từng dòng được đối chiếu từ các phép khẳng định thành công trong PHPUnit, có mã tương ứng ở log. Cột phụ trách ghi người nhận việc theo kế hoạch. Lượt này thực thi tự động bằng Codex và PHPUnit.

[CartF04Test](../../Shopmee/tests/Feature/CartF04Test.php) dùng `RefreshDatabase` để mỗi ca bắt đầu với khách KH_A mới, đăng nhập qua Sanctum. Tạo giỏ ban đầu theo cột tiền điều kiện, rồi tự hoàn tác khi kết thúc. Ba SKU là dữ liệu factory của test, không phụ thuộc ID MySQL.

| Biến thể | Giá (đ) | Tồn S | Giá trị cần kiểm tra |
|---|---:|---:|---|
| SP_A | 100.000 | 10 | 0, 1, 2, 9, 10, 11 và cộng dồn |
| SP_B | 75.000 | 1 | 2 SP_A + 1 SP_B = 275.000 đ |
| SP_C | 40.000 | 0 | Không nhận yêu cầu thêm 1 |

Dùng tiền tố `/api/v1`. Khi thêm, gửi `product_variant_id` và `quantity`. Khi sửa, gửi `cart_item_id` và `quantity`. Khi xóa một dòng dùng ID dòng giỏ trên URL, khi xóa nhiều gửi mảng `cart_item_ids`. Đọc lại `GET /cart`, `GET /cart/count` và đối chiếu các bảng `cart_items`, `product_variants`. Sai dữ liệu trả 422, vượt tồn trả 400. Không trừ tồn khi thay đổi giỏ. Ca lỗi phải giữ nguyên dữ liệu.

API giỏ trả các dòng, không có trường tổng tiền. Cột tổng trong F04 được tính từ toàn bộ dòng API và đối chiếu số dự kiến tính trước. Khi người mua chọn một phần giỏ, [Cart.jsx](../../shopmee-ui/src/pages/Cart/Cart.jsx) chỉ tính các dòng được chọn. [CheckoutStockTest](../../Shopmee/tests/Feature/CheckoutStockTest.php) còn xác nhận số tiền lưu thật trên đơn COD, giá hiện tại khi đặt và việc giữ lại dòng chưa chọn.

## Phối hợp và điểm cần chốt

Theo [kế hoạch mục 11](../../Ke_hoach_kiem_thu_nhap_ShopMee_Nhom_6.md), Long phụ trách F04, hai hàm và 20 unit test. [README gốc](../../README.md) lại giao hộp trắng cho Tinh và ghi R04–R05, Playwright, Issue cho Long. Bản bàn giao theo kế hoạch được chỉ định. Thái cần xác nhận bản phân công chính thức để tránh làm trùng.

| Thành viên | Việc phối hợp |
|---|---|
| Trần Nguyễn Xuân Sơn | C02 cùng Long, rà soát EP/BVA, ghép 6 yêu cầu con vào RTM. Biên 99 chưa có cơ sở trong các Form Request hiện tại. |
| Đặng Nhật Tinh | Dùng SM-F04-001, 013–015 cho UI07 và 019–020 cho UI08. Ghép kiểm tra COD, dữ liệu, RR07, RR11, RR12 vào F05, CI và theo dõi Issue. |
| Đổng Quốc Thái | Chốt phân công, C04 về PHPUnit, cùng Sơn chốt C03 về giá, tồn và hủy đơn. Rà soát RR12 với Tinh, tổng hợp số liệu, xác nhận phiên bản trước nộp. |

Đối chiếu C03 trên mã hiện tại cho thấy COD là `cash_on_delivery`. Tạo đơn `pending` trừ tồn và xóa dòng đã mua. Chủ đơn hủy khi còn `pending` chuyển sang `cancelled` và hoàn tồn một lần. Hai trạng thái `returned` và `failed` cũng tồn tại trong [OrderStatus](../../Shopmee/app/Enums/OrderStatus.php). Cần thống nhất phạm vi trước khi kết luận bao phủ mọi chuyển trạng thái.
