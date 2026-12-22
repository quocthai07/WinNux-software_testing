# Hộp trắng và PHPUnit cho hai hàm giỏ hàng

Đặng Nhật Tinh (50.01.104.162), Nhóm 6

Đã phân tích hộp trắng và viết kiểm thử đơn vị cho hai hàm kiểm tra số lượng mua và tính tổng giỏ hàng. Nội dung gồm đánh số nút, vẽ CFG, tính V(G), lập đường cơ sở, thiết kế ca MC/DC và kiểm thử vòng lặp. Bộ kiểm thử được bổ sung dữ liệu EP/BVA và thực thi bằng PHPUnit.

Trong lần chạy ngày 20/12/2026, 20 ca chạy mặc định đều đạt. Ba ca biên 99 chạy riêng có 1 ca đạt và 2 ca không đạt. Ngày 22/12, sau khi sửa BUG-03, cả 23 ca đều đạt. Báo cáo Xdebug ghi nhận độ bao phủ nhánh 11/11 (100%) cho hai hàm. Mã kiểm thử, phần phân tích và minh chứng nằm ở các file dưới đây.

| File | Nội dung |
|---|---|
| [Hop-trang.md](Hop-trang.md) | Phân tích hai hàm: mã đánh số nút, CFG, V(G), đường cơ sở, MC/DC, vòng lặp, def-use, kết quả chạy |
| [cfg/](cfg/) | Hai hình CFG, bản `.png` và bản `.drawio` |
| [PHPUnit.md](PHPUnit.md) | Bảng EP/BVA, kết quả chạy và độ bao phủ nhánh của 20 ca kiểm thử đơn vị |
| [Hoi-quy.md](Hoi-quy.md) | Kiểm thử hồi quy khi sửa BUG-03: phần mã đã sửa, bảng trước và sau |
| [minh-chung/](minh-chung/README.md) | Log, ảnh chụp và báo cáo HTML độ bao phủ |
| [CartRulesWhiteBoxTest.php](../../Shopmee/tests/Unit/CartRulesWhiteBoxTest.php) | 9 ca hộp trắng và 2 ca biên 99 |
| [CartRulesEpBvaTest.php](../../Shopmee/tests/Unit/CartRulesEpBvaTest.php) | 11 ca EP/BVA (SM-UT-021 đến 032) và 1 ca biên 99 |

## Các lệnh chạy lại

Các lệnh dưới đây chạy trong PowerShell, tại thư mục gốc của repo (thư mục có `docker-compose.yml`).

### 1. Bật môi trường

```powershell
docker desktop start
```

```powershell
docker compose up -d
```

Lần đầu Composer cần vài phút để cài thư viện. Container sẵn sàng khi log có dòng `apache2 -D FOREGROUND`:

```powershell
docker logs --tail 3 shopmee-web
```

### 2. Chạy bộ 23 ca đã viết

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testdox tests/Unit/CartRulesWhiteBoxTest.php tests/Unit/CartRulesEpBvaTest.php
```

Kết quả là `OK (23 tests, 23 assertions)`. [Log ngày 20/12](minh-chung/02_chay-20-ca.txt) chỉ có 20 ca vì lúc đó 3 ca biên 99 chạy riêng. Tùy chọn `--testdox` hiển thị tên từng ca để đối chiếu với bảng phân tích.

### 3. Chạy bộ hồi quy của BUG-03

Ba ca biên 99 giờ chạy cùng bộ Unit. Sáu ca gọi API nằm trong `CartTest`:

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testdox tests/Feature/CartTest.php
```

Kết quả là `OK (12 tests, 33 assertions)`. Bảng trước và sau khi sửa nằm trong [Hoi-quy.md](Hoi-quy.md).

### 4. Chạy cả bộ unit test

Lệnh chạy cả bộ Unit, cùng lệnh với GitHub Actions:

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testsuite=Unit
```

Kết quả trong [log sau khi sửa](minh-chung/08_hoi-quy-sau-sua.txt) là `OK (44 tests, 54 assertions)`, gồm cả các ca đã có của Long và ca mẫu của Laravel.

### 5. Đo độ bao phủ nhánh

Độ bao phủ nhánh của hai hàm được đo bằng Xdebug. Extension này được cài một lần và chỉ nạp khi đo:

```powershell
docker exec shopmee-web sh -c 'test -f "$(php-config --extension-dir)/xdebug.so" || IPE_DONT_ENABLE=1 install-php-extensions xdebug'
```

Đo và xuất báo cáo HTML:

```powershell
docker exec shopmee-web php -d memory_limit=768M -d zend_extension=xdebug -d xdebug.mode=coverage vendor/bin/phpunit --no-configuration --bootstrap vendor/autoload.php --coverage-filter app/Domain/Cart --path-coverage --coverage-text --coverage-html /tmp/cov-tinh tests/Unit/CartRulesWhiteBoxTest.php tests/Unit/CartRulesEpBvaTest.php
```

Chép báo cáo ra máy và mở bằng trình duyệt:

```powershell
Remove-Item -Recurse -Force "$env:TEMP\cov-tinh" -ErrorAction SilentlyContinue; docker cp shopmee-web:/tmp/cov-tinh "$env:TEMP\cov-tinh"; start "$env:TEMP\cov-tinh\index.html"
```

Trong [log đo độ bao phủ](minh-chung/03_do-bao-phu-nhanh.txt), kết quả là `Branches: 100.00% (11/11)`. [Báo cáo HTML](minh-chung/coverage-html/index.html) lưu chi tiết các dòng, nhánh và đường đi đã thực thi. Các trang `_branch` và `_path` thể hiện chi tiết từng nhánh và từng đường đi.

Trong PowerShell phải viết `-d xdebug.mode=coverage` có dấu cách. Viết liền thành `-dxdebug.mode=coverage` thì PowerShell cắt tham số ở dấu chấm và PHP báo `Could not open input file`.
