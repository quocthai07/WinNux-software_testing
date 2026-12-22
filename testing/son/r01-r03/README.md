# ShopMee · Kiểm thử R01, R02, R03

Trần Nguyễn Xuân Sơn · TV2 · TC-001 đến TC-040, PW-01 đến PW-05

Hai lượt chạy ngày 22/12/2026 cho cùng kết quả: 31 đạt, 9 không đạt. R01 đạt 15/18, R02 đạt 10/12, R03 đạt 6/10. Playwright đạt 5/5. Cả hai lượt do bộ chạy tự động thao tác trên Chromium, API và MySQL, có AI hỗ trợ. Các lượt này không thay cho việc người kiểm thử tự thao tác bằng tay.

| Tệp | Nội dung |
|---|---|
| [cases.cjs](cases.cjs), [run.cjs](run.cjs) | 40 ca và bộ chạy |
| [results.json](results.json), [results-repeat.json](results-repeat.json) | Kết quả hai lượt, kèm nhật ký yêu cầu |
| [fixture.php](fixture.php) | Tra cứu bảng users, đặt OTP thử. Chỉ ghi vào tài khoản `son.*@shopmee.vn` |
| [BUG-07](BUG-07.md), [BUG-08](BUG-08.md), [BUG-09](BUG-09.md), [BUG-10](BUG-10.md) | 4 báo cáo lỗi |
| [Kịch bản Playwright](../../../tests/e2e/son-r01-r03.spec.js) | Dùng Page Object trong `tests/e2e/pages`, dữ liệu trong `tests/e2e/data` |

## Chạy lại (bash)

Cần Docker, PHP 8.2 trở lên có pdo_mysql, Composer, Node.js 22. Các cổng 8080, 5173, 13307 phải trống. Chạy ở thư mục gốc kho, trên database thử riêng.

```bash
# Chuẩn bị một lần
[ -f Shopmee/.env ] || cp Shopmee/.env.example Shopmee/.env
composer install --working-dir=Shopmee
grep -q '^APP_KEY=.' Shopmee/.env || php Shopmee/artisan key:generate
npm ci --prefix shopmee-ui && npm ci --prefix tests/e2e
(cd tests/e2e && npx playwright install chromium)

# Cửa sổ 1: MySQL và API
docker run -d --rm --name shopmee-son --tmpfs /var/lib/mysql:rw -p 127.0.0.1:13307:3306 \
  -e MYSQL_ALLOW_EMPTY_PASSWORD=yes -e MYSQL_DATABASE=shopmee_son_tc1 mysql:8.0
docker exec shopmee-son mysqladmin ping -h 127.0.0.1   # chờ đến khi báo alive
source testing/son/r01-r03/env.sh
cd Shopmee && php artisan migrate --force && php artisan db:seed --class=FullTestDataSeeder --force
php artisan storage:link
php -S 127.0.0.1:8080 -t public

# Cửa sổ 2: giao diện
cd shopmee-ui && npm run dev -- --host localhost --port 5173 --strictPort

# Cửa sổ 3: 40 ca và 5 kịch bản
source testing/son/r01-r03/env.sh
node testing/son/r01-r03/run.cjs /tmp/son.json /tmp/anh-son
cd tests/e2e && npx playwright test son-r01-r03 --workers=1
```

Khi tự đăng ký bằng tay, đọc mã OTP trong `Shopmee/storage/logs/laravel.log`. Xong thì chạy `docker stop shopmee-son`.

## Ghi chú

- Biểu mẫu bắt buộc nhập số điện thoại nhưng R01 không nhắc đến. Các ca dùng 0901234567 để không ảnh hưởng kết quả.
- PW-05 chỉ kiểm tra lọc danh mục và từ khóa trống. Tìm theo từ khóa đang vướng BUG-07 nên chưa đưa vào CI.
- TC-036 đạt nhưng không chứng minh ô tìm kiếm hoạt động, vì hiện mọi từ khóa đều ra 12 sản phẩm.
- Quan sát thêm, ngoài 40 ca: gọi GET /api/v1/orders không có header Accept: application/json và không có token thì nhận HTTP 500 thay vì 401.
