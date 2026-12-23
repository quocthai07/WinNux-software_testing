# Tiểu luận Học phần Kiểm thử Phần mềm cơ bản (COMP1307)

## 1. Thông tin nhóm
* **Tên nhóm:** Nhóm 6 (WinNux)
* **Lớp học phần:** 2611COMP130701 (Ca 3)
* **Mục đích kho lưu trữ:** Quản lý mã nguồn, kịch bản kiểm thử (Test Cases, BDD, API Postman), theo dõi lỗi (Issues) và tiến độ tiểu luận cuối kỳ.
* **Hệ thống kiểm thử (SUT):** Website bán hàng ShopMee (Laravel PHP 8.2 + MySQL 8 + Vite)

## 2. Danh sách thành viên & Phân công vai trò
| STT | Họ và tên | MSSV | Vai trò dự kiến |
| :---: | :--- | :---: | :--- |
| 1 | Đổng Quốc Thái | 50.01.104.143 | Trưởng nhóm, Docker/CI, Đặc tả R01–R05, Kế hoạch, Báo cáo hoàn tất, ghép bài & video  |
| 2 | Trần Nguyễn Xuân Sơn | 50.01.104.135 | 40 ca thủ công R01–R03, EP+BVA, nửa đầu RTM, 3–4 Issues, 5 kịch bản Playwright |
| 3 | Nguyễn Hoàng Long | 50.01.104.085 | 40 ca thủ công R04–R05, EP+BVA, Bảng QĐ, Chuyển trạng thái, 2 phiên thăm dò, RTM, 3–4 Issues (5 Whys), 5 kịch bản Playwright |
| 4 | Đặng Nhật Tinh | 50.01.104.162 | Hộp trắng 2 hàm PHP (CFG, V(G), MC/DC, vòng lặp), >=20 PHPUnit, coverage >=80%, PR hồi quy CI |

## 3. Cấu trúc quản lý trên GitHub
* **Bảng công việc (Projects):** Theo dõi tiến độ qua 4 trạng thái: `To do` $\rightarrow$ `In progress` $\rightarrow$ `Review` $\rightarrow$ `Done`.
* **Quản lý lỗi (Issues & Labels):** Phân loại khiếm khuyết với các nhãn `bug`, `severity:high`, `severity:low`.

## 4. Cài đặt và chạy lại trên máy mới

Nhóm chạy website và các bộ kiểm thử bằng Docker. PHP 8.2, Composer, MySQL 8 và Node.js đều nằm trong container nên không phải cài riêng trên máy.

### 4.1. Phần mềm cần có

Máy cần có Git và Docker Desktop. Trên Windows có thể cài bằng winget:

```powershell
winget install --id Git.Git
winget install --id Docker.DockerDesktop
```

Cài xong thì mở Docker Desktop và chờ đến khi báo đang chạy. Các cổng 8080, 8081, 5173 và 3306 phải trống. Nếu máy đang bật Apache hoặc MySQL của XAMPP thì tắt trước.

### 4.2. Bật website

```powershell
git clone https://github.com/quocthai07/WinNux-software_testing.git
cd WinNux-software_testing
docker compose up -d
```

Lần đầu Composer phải cài thư viện PHP, có thể mất khoảng 10 phút. Lệnh sau cho biết đã xong hay chưa, khi thấy dòng `apache2 -D FOREGROUND` là dùng được:

```powershell
docker logs --tail 3 shopmee-web
```

| Địa chỉ | Nội dung |
|---|---|
| <http://localhost:5173> | Giao diện ShopMee |
| <http://localhost:8080/api/v1/products> | API danh sách sản phẩm |
| <http://localhost:8081> | phpMyAdmin |

Dữ liệu mẫu trong [db-init](db-init/01-shopmee-seed.sql) được nạp tự động ở lần chạy đầu. Các tài khoản dưới đây chỉ dùng để thử, mật khẩu chung là `12345678`.

| Vai trò | Email |
|---|---|
| Người mua | `khach1@shopmee.vn`, `khach2@shopmee.vn`, `khach3@shopmee.vn` |
| Người bán | `seller1@shopmee.vn`, `seller2@shopmee.vn` |
| Quản trị | `admin@admin.com` |

Đăng ký tài khoản mới cần mã OTP gửi qua email, mà repo không kèm mật khẩu gửi thư. Để thử chức năng này, cho website ghi thư vào log:

```powershell
docker exec shopmee-web sed -i 's/^MAIL_MAILER=.*/MAIL_MAILER=log/' .env
docker exec shopmee-web chmod -R 777 storage
```

Sau khi bấm đăng ký, lệnh sau in ra các mã OTP, mã mới nhất nằm ở dòng cuối:

```powershell
docker exec shopmee-web grep -E '^\s*[0-9]{6}\s*$' storage/logs/laravel.log
```

Nếu đăng ký báo lỗi gửi mail sau khi chạy PHPUnit thì chạy lại lệnh `chmod` ở trên, vì PHPUnit có thể tạo file log mà website không ghi được.

### 4.3. Chạy PHPUnit

Bộ Unit, cùng bộ với GitHub Actions:

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testsuite=Unit
```

Kết quả mong đợi là `OK (44 tests, 54 assertions)`.

Cả bộ Unit và Feature:

```powershell
docker exec shopmee-web php vendor/bin/phpunit
```

Bộ này có 156 ca, chạy khoảng 2 phút, trong đó 154 ca đạt. Hai ca `test_admin_revenue_includes_shop_breakdown` và `test_checkout_with_momo_fails_when_external_api_fails` không đạt từ trước khi sửa BUG-03, nhóm giữ nguyên và ghi lại trong [Hoi-quy.md](testing/tinh/Hoi-quy.md). PHPUnit dùng SQLite trong bộ nhớ nên không làm thay đổi dữ liệu của website.

### 4.4. Đo độ bao phủ nhánh

Cài Xdebug vào container, chỉ cần làm một lần:

```powershell
docker exec shopmee-web sh -c 'IPE_DONT_ENABLE=1 install-php-extensions xdebug'
```

Đo hai hàm kiểm tra số lượng mua và tính tổng giỏ hàng:

```powershell
docker exec shopmee-web php -d memory_limit=768M -d zend_extension=xdebug -d xdebug.mode=coverage vendor/bin/phpunit --no-configuration --bootstrap vendor/autoload.php --coverage-filter app/Domain/Cart --path-coverage --coverage-text tests/Unit/CartRulesWhiteBoxTest.php tests/Unit/CartRulesEpBvaTest.php
```

Kết quả mong đợi có dòng `Branches: 100.00% (11/11)`. Cách xuất báo cáo HTML nằm trong [README phần hộp trắng](testing/tinh/README.md).

### 4.5. Chạy Playwright

Bộ này có 10 kịch bản: PW-01 đến PW-05 cho R01–R03, PW-06 đến PW-10 cho R04–R05. Các kịch bản gọi PHP để chuẩn bị và dọn dữ liệu, vì vậy cách gọn nhất là chạy trong một container tạm đã có PHP. Dữ liệu thử nằm trong cơ sở dữ liệu riêng tên `shopmee_long_tc_chaylai`, không đụng đến dữ liệu của website.

Mở container tạm:

```powershell
docker compose run --rm -w /root web bash
```

Trong container, cài Node.js và tải mã nguồn từ nhánh `main`:

```bash
apt-get update && apt-get install -y nodejs npm
git clone --depth 1 https://github.com/quocthai07/WinNux-software_testing.git
cd WinNux-software_testing
```

Khai báo môi trường thử:

```bash
export APP_ENV=testing APP_URL=http://localhost:8080
export DB_CONNECTION=mysql DB_HOST=db DB_DATABASE=shopmee_long_tc_chaylai DB_USERNAME=root DB_PASSWORD=
export SESSION_DRIVER=array CACHE_STORE=array QUEUE_CONNECTION=sync MAIL_MAILER=array BCRYPT_ROUNDS=4
```

Cài thư viện, tạo bảng và nạp dữ liệu mẫu:

```bash
cp Shopmee/.env.example Shopmee/.env
composer install --no-interaction --working-dir=Shopmee
php Shopmee/artisan key:generate --force
php Shopmee/artisan migrate:fresh --force
php Shopmee/artisan db:seed --class=FullTestDataSeeder --force
npm ci --prefix shopmee-ui
npm ci --prefix tests/e2e
(cd tests/e2e && npx playwright install --with-deps chromium)
```

Bật API và giao diện ở chế độ nền, chờ vài giây rồi chạy 10 kịch bản:

```bash
(cd Shopmee && php -S 127.0.0.1:8080 -t public > /tmp/api.log 2>&1 &)
(cd shopmee-ui && npm run dev -- --host localhost --port 5173 --strictPort > /tmp/ui.log 2>&1 &)
sleep 10
(cd tests/e2e && npx playwright test --workers=1)
```

Kết quả mong đợi là `10 passed`. Cả phần cài đặt và chạy mất khoảng 6 phút. Gõ `exit` để thoát, container tạm sẽ tự xóa.

Máy đã cài sẵn PHP, Composer và Node.js thì có thể chạy trực tiếp theo hướng dẫn của [Sơn](testing/son/r01-r03/README.md) hoặc [Long](testing/long/r04-r05/README.md).

### 4.6. GitHub Actions

Mỗi lần push lên `main` hoặc mở Pull Request vào `main`, [ci.yml](.github/workflows/ci.yml) chạy bộ Unit và 10 kịch bản Playwright. Kết quả và ảnh chụp của Playwright nằm trong [tab Actions](https://github.com/quocthai07/WinNux-software_testing/actions), ảnh được giữ 7 ngày trong mục `playwright-results`.

### 4.7. Dừng website

```powershell
docker compose stop
```

Muốn xóa hết và nạp lại dữ liệu mẫu từ đầu thì chạy hai lệnh sau. Mọi dữ liệu đã nhập trên website sẽ mất.

```powershell
docker compose down -v
docker compose up -d
```

## 5. Tài liệu kiểm thử

| Nội dung | Người phụ trách | Vị trí |
|---|---|---|
| Kế hoạch kiểm thử | Đổng Quốc Thái | [Ke_hoach_kiem_thu_nhap_ShopMee_Nhom_6.md](Ke_hoach_kiem_thu_nhap_ShopMee_Nhom_6.md) |
| R01–R03: đăng ký, đăng nhập, tìm kiếm và lọc | Trần Nguyễn Xuân Sơn | [testing/son/r01-r03](testing/son/r01-r03/README.md) |
| R04–R05: giỏ hàng, đặt hàng COD và hủy đơn | Nguyễn Hoàng Long | [testing/long/r04-r05](testing/long/r04-r05/README.md) |
| Hộp trắng, PHPUnit, hồi quy | Đặng Nhật Tinh | [testing/tinh](testing/tinh/README.md) |
| Mã PHPUnit | Long, Tinh | [Shopmee/tests](Shopmee/tests) |
| Mã Playwright | Sơn, Long | [tests/e2e](tests/e2e) |
| Báo cáo lỗi | Cả nhóm | [GitHub Issues](https://github.com/quocthai07/WinNux-software_testing/issues?q=is%3Aissue) |
