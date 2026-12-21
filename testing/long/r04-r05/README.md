# ShopMee · R04 và R05 · Nguyễn Hoàng Long

## Kết quả ngày 21/12/2026

Hai lượt chạy TC-041 đến TC-080 với dữ liệu độc lập cho cùng 35 ca đạt và 5 ca không đạt. R04 đạt 19/20, R05 đạt 16/20. Kết quả dưới đây do công cụ thu qua API Laravel và MySQL. Các bước trong Excel dùng để thực hiện lại thủ công. Năm kịch bản Playwright kiểm tra thêm giao diện. Các ca tự động chưa thay thế việc xác nhận thủ công theo yêu cầu của nhóm.

| Mã | Ca và yêu cầu | Mức độ | Minh chứng |
| --- | --- | --- | --- |
| [BUG-L01](BUG-L01.md) | TC-046, R04.1 | High, P1 | Nhận 100 A khi tồn 120. [Giỏ sau tải lại](explore/EX1.png) |
| [BUG-L02](BUG-L02.md) | TC-061, 063, 064, R05.1 | Medium, P2 | Lưu số điện thoại sai. [Nhật ký lần hai](results-repeat.json) |
| [BUG-L03](BUG-L03.md) | TC-080, R05.4 | High, P1 | Ghi đã thanh toán khi bỏ qua các bước giao hàng. Chờ xác nhận C03. |
| [BUG-L04](BUG-L04.md) | EX2, R05.2 | High, P2 | Dòng B được chọn lại trong Vite dev khi phản hồi đến trễ. [Trước](explore/EX2-truoc.png) và [sau](explore/EX2-sau.png) |

TC-073 kiểm tra API khi chỉ truyền mã dòng A và đạt. EX2 là phát hiện bổ sung ở giao diện. Hai lần lặp có độ trễ 1,4 giây đều ghi đơn 275.000 đ. Khi chờ tải xong hoặc dùng Vite preview, đơn đúng 200.000 đ. Xem các nhật ký [lượt 1](explore/EX2-lag1.json), [lượt 2](explore/EX2-lag2.json), [đối chứng](explore/EX2-control.json), [bản build](explore/EX2-preview.json). Chưa có kết quả kiểm tra sau sửa.

## Dữ liệu và bằng chứng

- [Danh mục và kết quả mong đợi](cases.mjs), [bộ chạy](run.mjs), [dữ liệu thử](fixture.php), [lần đầu](results.json), [lặp lại](results-repeat.json). Trường `checks` chứa các phép so sánh với kỳ vọng. Lượt lặp ghi thêm trạng thái thanh toán trong dữ liệu đơn.
- [Biên địa chỉ](address-bva.json) kiểm tra thêm độ dài 0, 1, 2, 254, 255, 256 và một dấu cách. Trần 255 theo mã nguồn. Các phép đo này nằm ngoài 40 ca.
- [Kịch bản Playwright](../../../tests/e2e/long-r04-r05.spec.js). [Chrome](playwright.txt) và [Chromium](playwright-chromium.txt) cùng đạt 5/5. PW-06 thêm một A, PW-07 tăng số lượng, PW-08 xóa dòng cuối, PW-09 đặt COD, PW-10 hủy khi chờ xác nhận. Ảnh tương ứng từ [PW-06](PW-06.png), [PW-07](PW-07.png), [PW-08](PW-08.png), [PW-09](PW-09.png) đến [PW-10](PW-10.png). Ảnh sản phẩm ngoài máy bị chặn có chủ ý để giữ phiên thử cục bộ.
- Bộ 40 ca chạy trên 4a11060. Nhánh tích hợp dựa trên 2e3492d có cùng mã ứng dụng. Không thay đổi bộ kiểm thử PHPUnit của nhóm.

## Chạy lại trong PowerShell

Cần Docker, PHP 8.2 có pdo_mysql, Composer, Node.js 22 và npm. Dùng ba cửa sổ ở thư mục gốc kho. Chỉ sử dụng cơ sở dữ liệu tạm. Giữ tệp .env hiện tại nếu đã có. Trước tiên kiểm tra các cổng 8080, 5173 và 13306 đang trống.

**Chuẩn bị một lần**

```powershell
if (-not (Test-Path Shopmee/.env)) { Copy-Item Shopmee/.env.example Shopmee/.env }
composer install --working-dir=Shopmee
if (-not (Select-String -Path Shopmee/.env -Pattern '^APP_KEY=.+')) { php Shopmee/artisan key:generate }
npm.cmd ci --prefix shopmee-ui
npm.cmd ci --prefix tests/e2e
node tests/e2e/node_modules/@playwright/test/cli.js install chromium ffmpeg
```

**Cửa sổ 1** khởi động MySQL và API. Đợi lệnh kiểm tra in `mysqld is alive` rồi chạy migrate. Cơ sở dữ liệu nằm trong bộ nhớ. Dừng container sẽ xóa dữ liệu thử.

```powershell
docker run -d --rm --name shopmee-long-replay --tmpfs /var/lib/mysql:rw -p 127.0.0.1:13306:3306 -e MYSQL_ALLOW_EMPTY_PASSWORD=yes -e MYSQL_DATABASE=shopmee_long_tc_1221 mysql:8.0
docker exec shopmee-long-replay mysqladmin ping -h 127.0.0.1
. ./testing/long/r04-r05/env.ps1
Set-Location Shopmee
php artisan migrate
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
