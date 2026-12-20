# Hộp trắng và PHPUnit cho giỏ hàng (Đặng Nhật Tinh)

| File | Nội dung |
|---|---|
| [Hop-trang.md](Hop-trang.md) | Phân tích hai hàm: mã đánh số nút, CFG, V(G), đường cơ sở, MC/DC, vòng lặp, def-use, kết quả chạy |
| [cfg/](cfg/) | Hai hình CFG, bản `.png` và bản `.drawio` |
| [PHPUnit.md](PHPUnit.md) | Bảng EP/BVA, kết quả chạy và độ bao phủ nhánh của 20 ca kiểm thử đơn vị |
| [5_MinhChung/TV4_Tinh/](../../5_MinhChung/TV4_Tinh/README.md) | Log, ảnh chụp và báo cáo HTML độ bao phủ |
| [CartRulesWhiteBoxTest.php](../../Shopmee/tests/Unit/CartRulesWhiteBoxTest.php) | 9 ca hộp trắng và 2 ca biên 99 (nhóm `known-bug`) |
| [CartRulesEpBvaTest.php](../../Shopmee/tests/Unit/CartRulesEpBvaTest.php) | 11 ca EP/BVA (SM-UT-021 đến 032) và 1 ca biên 99 (nhóm `known-bug`) |

## Chạy lại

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

### 2. Chạy 20 ca của Tinh

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testdox tests/Unit/CartRulesWhiteBoxTest.php tests/Unit/CartRulesEpBvaTest.php
```

Kết quả đúng là `OK (20 tests, 20 assertions)`. Tùy chọn `--testdox` in tên từng ca thay cho dãy dấu chấm.

### 3. Chạy các ca biên 99

Nhóm `known-bug` bị loại khỏi lượt chạy mặc định, nên phải gọi tên nhóm:

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testdox --group known-bug tests/Unit
```

WB-SL-05 đạt, còn WB-SL-06 và SM-UT-027 sẽ báo `Failed asserting that true is identical to false`. Đây là lỗi của hàm: mã hiện tại cho mua 100 sản phẩm, trong khi R04.1 giới hạn ở 99.

### 4. Chạy cả bộ unit test

Đây cũng là lệnh mà GitHub Actions chạy:

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testsuite=Unit
```

### 5. Đo độ bao phủ nhánh

Cài Xdebug một lần. Extension này không bật sẵn mà chỉ nạp khi đo:

```powershell
docker exec shopmee-web sh -c 'test -f "$(php-config --extension-dir)/xdebug.so" || IPE_DONT_ENABLE=1 install-php-extensions xdebug'
```

Đo và xuất báo cáo HTML:

```powershell
docker exec shopmee-web php -d memory_limit=768M -d zend_extension=xdebug -d xdebug.mode=coverage vendor/bin/phpunit --no-configuration --bootstrap vendor/autoload.php --exclude-group known-bug --coverage-filter app/Domain/Cart --path-coverage --coverage-text --coverage-html /tmp/cov-tinh tests/Unit/CartRulesWhiteBoxTest.php tests/Unit/CartRulesEpBvaTest.php
```

Chép báo cáo ra máy và mở bằng trình duyệt:

```powershell
Remove-Item -Recurse -Force "$env:TEMP\cov-tinh" -ErrorAction SilentlyContinue; docker cp shopmee-web:/tmp/cov-tinh "$env:TEMP\cov-tinh"; start "$env:TEMP\cov-tinh\index.html"
```

Dòng tóm tắt phải có `Branches: 100.00% (11/11)`. Trong báo cáo HTML, trang `CartRules.php` tô xanh các dòng đã chạy, còn các trang `_branch` và `_path` liệt kê từng nhánh và từng đường đi.

Trong PowerShell phải viết `-d xdebug.mode=coverage` có dấu cách. Viết liền thành `-dxdebug.mode=coverage` thì PowerShell cắt tham số ở dấu chấm và PHP báo `Could not open input file`.

## Thử sửa sai mã để xem test có bắt được không

1. Trong [CartRules.php](../../Shopmee/app/Domain/Cart/CartRules.php), đổi `$quantity < 1` thành `$quantity < 0`.
2. Chạy lại lệnh ở bước 2. WB-SL-03 (mua 0 sản phẩm) sẽ báo ✘.
3. Trả mã về như cũ:

```powershell
git checkout -- Shopmee/app/Domain/Cart/CartRules.php
```

Có thể thử thêm vài kiểu sửa khác, như đổi `toScale(2)` thành `toScale(1)` hoặc xóa `return false;` trong khối `is_int`, rồi xem ca nào báo lỗi.
