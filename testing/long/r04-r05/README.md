# ShopMee · Kiểm thử R04 và R05 từ FullTestDataSeeder

Nguyễn Hoàng Long · TV3 · 21/12/2026

Hai lượt độc lập của TC-041 đến TC-080 cho cùng 35 ca đạt và 5 ca không đạt. R04 đạt 19/20 và R05 đạt 16/20. Các ca trong Excel có bước tái hiện, kết quả thu tự động qua API và MySQL. Bộ Playwright đạt 5/5 trên Chrome và 5/5 trên Chromium. Các lượt này không xác nhận việc người kiểm thử tự thao tác bằng tay.

## Dữ liệu đầu vào

[FullTestDataSeeder.php](../../../Shopmee/database/seeders/FullTestDataSeeder.php) tạo 6 tài khoản, 12 sản phẩm, 18 biến thể, 7 đơn và 4 địa chỉ. Bộ kiểm thử dùng email và SKU để truy vấn ID thật. Trước mỗi ca, [fixture.php](fixture.php) kiểm tra trạng thái gốc của khach3, 2 đơn của khach2, quyền của seller1, đơn giá và tồn kho trong MySQL. Bản ghi giỏ tạm được chuẩn bị theo tiền điều kiện. Sau khi đọc kết quả, bộ chạy xóa các dòng và đơn thử của khach3, giữ địa chỉ gốc, hoàn nguyên tồn kho. Chạy tuần tự trên database tạm dành riêng cho bộ này vì các ca dùng chung khach3. Không chạy đồng thời với bộ khác.

| Vai trò | SKU trong seeder | Đơn giá | Tồn ban đầu | Ca áp dụng |
|---|---|---:|---:|---|
| A mặc định, cáp sạc | CAP-100W-2M | 120.000 đ | 120 | Biên 99, giỏ, đơn hàng |
| A tồn thấp, tai nghe trắng | TN-PRO-TRANG | 590.000 đ | 5 | TC-047, 051, 052, 054 |
| A hết hàng, pin xám | SDP-20K-XAM | 450.000 đ | 0 | TC-048 |
| B, pin đen | SDP-20K-DEN | 450.000 đ | 1 | Giỏ hai dòng, TC-070 và 072 |

- TC-061 đến 066 thay từng trường trên bản sao địa chỉ của khach3. Luôn đối chiếu địa chỉ mặc định gốc và số bản ghi mới.
- TC-070 chuẩn bị giỏ có hai pin khi kho chỉ còn một để kiểm tra bước đặt hàng. TC-071 bỏ mã địa chỉ trong yêu cầu dù người mua có địa chỉ.
- TC-075 kiểm tra khach2 vẫn thấy đúng hai đơn của mình và không thể đọc đơn của khach3. TC-076 kiểm tra tồn cáp từ 120 xuống 118 rồi về 120 sau khi hủy, kể cả khi gửi lại yêu cầu.
- [cases.mjs](cases.mjs) xác định ca, [seed.cjs](seed.cjs) quy định giá và mức tồn cần có để đối chiếu đầu vào. [run.mjs](run.mjs) kiểm tra phản hồi, giỏ, hai kho hàng, đơn, chi tiết và địa chỉ. Nếu giá hay tồn gốc đổi, bộ chạy dừng để tránh kết luận trên dữ liệu sai. Các lượt trước khi chuyển seed có trong commit `479e9e7`.

## Minh chứng

| Báo cáo | Ca | Quan sát trên dữ liệu nhóm |
|---|---|---|
| [BUG-L01](BUG-L01.md) | TC-046 | 100 cáp vẫn được lưu, tổng 12.000.000 đ |
| [BUG-L02](BUG-L02.md) | TC-061, 063, 064 | Mỗi ca thêm được một địa chỉ có SĐT sai |
| [BUG-L03](BUG-L03.md) | TC-080 | Đơn COD 240.000 đ chuyển từ pending thẳng sang delivered và paid. Cần chốt C03 |
| [BUG-L04](BUG-L04.md) | EX2 | Vite dev tự chọn lại pin khi phản hồi đến muộn. TC-073 qua API vẫn đạt |

[Lượt đầu](results.json) và [lượt lặp](results-repeat.json) lưu cùng tiêu chí, phản hồi HTTP, dữ liệu MySQL và các phép so sánh. [Biên địa chỉ](address-bva.json) và [các phiên thăm dò](explore/) nằm ngoài 40 ca. EX2 có hai lượt trễ, một lượt đợi tải xong và một lượt trên Vite preview.

[Kịch bản Playwright](../../../tests/e2e/long-r04-r05.spec.js) dùng cùng điều kiện với các ca API. [Chrome](playwright.txt) đạt 5/5 trong 18,0 giây và [Chromium](playwright-chromium.txt) đạt 5/5 trong 16,8 giây.

| Playwright | Ca | Ảnh và tiêu chí |
|---|---|---|
| PW-06 | TC-042 | [Thêm 1 cáp, tổng 120.000 đ](PW-06.png) |
| PW-07 | TC-055 | [Tăng từ 2 lên 3 cáp, giữ 1 pin, tổng từ 690.000 lên 810.000 đ](PW-07.png) |
| PW-08 | TC-059 | [Xóa dòng cáp cuối và kiểm tra giỏ trống](PW-08.png) |
| PW-09 | TC-067 | [COD 690.000 đ, hai dòng, tồn cáp và pin là 118 và 0](PW-09.png) |
| PW-10 | TC-076 | [Hủy đơn, yêu cầu hủy lần hai bị từ chối, tồn cáp về 120](PW-10.png) |

Một số ảnh sản phẩm không hiển thị vì đường dẫn trong seeder chưa có tệp JPG tương ứng trong bản Git. Ảnh chụp giữ nguyên giao diện quan sát được.

## Chạy lại trong PowerShell

Cần Docker, PHP 8.2 có pdo_mysql, Composer, Node.js 22 và npm. Dùng ba cửa sổ ở thư mục gốc kho. Chỉ sử dụng cơ sở dữ liệu tạm. Giữ tệp .env hiện tại nếu đã có. Trước tiên kiểm tra các cổng 8080, 5173 và 13307 đang trống.

**Chuẩn bị một lần**

```powershell
if (-not (Test-Path Shopmee/.env)) { Copy-Item Shopmee/.env.example Shopmee/.env }
composer install --working-dir=Shopmee
if (-not (Select-String -Path Shopmee/.env -Pattern '^APP_KEY=.+')) { php Shopmee/artisan key:generate }
npm.cmd ci --prefix shopmee-ui
npm.cmd ci --prefix tests/e2e
node tests/e2e/node_modules/@playwright/test/cli.js install chromium ffmpeg
```

**Cửa sổ 1** khởi động MySQL và API. Nếu lệnh docker run thất bại, dừng tại đó. Chờ đến khi mysqladmin trả về `mysqld is alive` mới chạy migrate và seed. Chỉ chạy FullTestDataSeeder một lần trên database thử mới. Không nạp chồng lên SQL của Docker Compose. Cơ sở dữ liệu nằm trong bộ nhớ. Dừng container sẽ xóa dữ liệu thử.

```powershell
docker run -d --rm --name shopmee-long-replay --tmpfs /var/lib/mysql:rw -p 127.0.0.1:13307:3306 -e MYSQL_ALLOW_EMPTY_PASSWORD=yes -e MYSQL_DATABASE=shopmee_long_tc_full1221 mysql:8.0
docker exec shopmee-long-replay mysqladmin ping -h 127.0.0.1
. ./testing/long/r04-r05/env.ps1
Set-Location Shopmee
php artisan migrate
php artisan db:seed --class=FullTestDataSeeder
php -S 127.0.0.1:8080 -t public
```

**Cửa sổ 2** khởi động giao diện.

```powershell
Set-Location shopmee-ui
npm.cmd run dev -- --host localhost --port 5173 --strictPort
```

**Cửa sổ 3** ghi kết quả mới vào thư mục tạm riêng. Kết quả 40 ca nằm trong JSON, không suy ra từ mã thoát của lệnh.

```powershell
. ./testing/long/r04-r05/env.ps1
$out = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ("shopmee-" + [guid]::NewGuid()))
node testing/long/r04-r05/run.mjs "$out/results.json"
(Get-Content -Raw -Encoding UTF8 "$out/results.json" | ConvertFrom-Json).cases | Group-Object status
node testing/long/r04-r05/address-bva.mjs "$out/address.json"
npm.cmd test --prefix tests/e2e -- --workers=1
node tests/e2e/explore.cjs "$out" EX1
$env:SHOPMEE_DELAY='1'
node tests/e2e/explore.cjs "$out" EX2
$env:SHOPMEE_SETTLE='1'
New-Item -ItemType Directory "$out/control"
node tests/e2e/explore.cjs "$out/control" EX2
```

Để đối chiếu bản build, dùng thêm một cửa sổ tại shopmee-ui, chạy `npm.cmd run build` rồi `npm.cmd run preview -- --host localhost --port 5174 --strictPort`. Tại cửa sổ 3 đặt `$env:SHOPMEE_SETTLE=''`, `$env:SHOPMEE_PREVIEW='1'` và chạy EX2 vào thư mục mới. EX2 chỉ trì hoãn phản hồi GET /cart thứ hai khi SHOPMEE_DELAY có giá trị. Không thay đổi nội dung trả về.

Kết thúc bằng Ctrl+C ở các cửa sổ chạy máy chủ, sau đó `docker stop shopmee-long-replay`. Đóng các cửa sổ thử để bỏ biến môi trường tạm. Trên GitHub, quy trình CI hiện kích hoạt khi tạo PR vào main hoặc push lên main.
