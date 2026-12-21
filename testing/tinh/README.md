# Hộp trắng và PHPUnit cho hai hàm giỏ hàng

Đặng Nhật Tinh (50.01.104.162), Nhóm 6

Đã phân tích hộp trắng và viết kiểm thử đơn vị cho hai hàm kiểm tra số lượng mua và tính tổng giỏ hàng. Nội dung gồm đánh số nút, vẽ CFG, tính V(G), lập đường cơ sở, thiết kế ca MC/DC và kiểm thử vòng lặp. Bộ kiểm thử được bổ sung dữ liệu EP/BVA và thực thi bằng PHPUnit.

Trong lần chạy ngày 20/12/2026, 20 ca chạy mặc định đều đạt. Ba ca biên 99 chạy riêng có 1 ca đạt và 2 ca không đạt. Báo cáo Xdebug ghi nhận độ bao phủ nhánh 11/11 (100%) cho hai hàm. Mã kiểm thử, phần phân tích và minh chứng nằm ở các file dưới đây.

| File | Nội dung |
|---|---|
| [Hop-trang.md](Hop-trang.md) | Phân tích hai hàm: mã đánh số nút, CFG, V(G), đường cơ sở, MC/DC, vòng lặp, def-use, kết quả chạy |
| [cfg/](cfg/) | Hai hình CFG, bản `.png` và bản `.drawio` |
| [PHPUnit.md](PHPUnit.md) | Bảng EP/BVA, kết quả chạy và độ bao phủ nhánh của 20 ca kiểm thử đơn vị |
| [5_MinhChung/TV4_Tinh/](../../5_MinhChung/TV4_Tinh/README.md) | Log, ảnh chụp và báo cáo HTML độ bao phủ |
| [CartRulesWhiteBoxTest.php](../../Shopmee/tests/Unit/CartRulesWhiteBoxTest.php) | 9 ca hộp trắng và 2 ca biên 99 (nhóm `known-bug`) |
| [CartRulesEpBvaTest.php](../../Shopmee/tests/Unit/CartRulesEpBvaTest.php) | 11 ca EP/BVA (SM-UT-021 đến 032) và 1 ca biên 99 (nhóm `known-bug`) |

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

### 2. Chạy bộ 20 ca đã viết

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testdox tests/Unit/CartRulesWhiteBoxTest.php tests/Unit/CartRulesEpBvaTest.php
```

[Log chạy 20 ca](../../5_MinhChung/TV4_Tinh/02_chay-20-ca.txt) ghi nhận `OK (20 tests, 20 assertions)`. Tùy chọn `--testdox` hiển thị tên từng ca để đối chiếu với bảng phân tích.

### 3. Chạy các ca biên 99

Các ca biên 99 nằm trong nhóm `known-bug`, được loại khỏi lượt chạy mặc định trong `phpunit.xml`. Lệnh chạy riêng nhóm này:

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testdox --group known-bug tests/Unit
```

Trong [log biên 99](../../5_MinhChung/TV4_Tinh/04_known-bug-bien-99.txt), WB-SL-05 đạt, còn WB-SL-06 và SM-UT-027 báo `Failed asserting that true is identical to false`. Hàm chấp nhận số lượng 100 trong khi kết quả mong đợi theo R04.1 là từ chối. Chi tiết kết quả và câu hỏi cần chốt về giới hạn 99 nằm trong [phần phân tích hộp trắng](Hop-trang.md#5-câu-hỏi-làm-rõ-và-giới-hạn).

### 4. Chạy cả bộ unit test

Lệnh chạy cả bộ Unit, cùng lệnh với GitHub Actions:

```powershell
docker exec shopmee-web php vendor/bin/phpunit --testsuite=Unit
```

Kết quả trong [log bộ Unit](../../5_MinhChung/TV4_Tinh/05_bo-unit-nhu-ci.txt) là `OK (41 tests, 51 assertions)`, gồm cả các ca đã có của Long và ca mẫu của Laravel.

### 5. Đo độ bao phủ nhánh

Độ bao phủ nhánh của hai hàm được đo bằng Xdebug. Extension này được cài một lần và chỉ nạp khi đo:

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

Trong [log đo độ bao phủ](../../5_MinhChung/TV4_Tinh/03_do-bao-phu-nhanh.txt), kết quả là `Branches: 100.00% (11/11)`. [Báo cáo HTML](../../5_MinhChung/TV4_Tinh/coverage-html/index.html) lưu chi tiết các dòng, nhánh và đường đi đã thực thi. Các trang `_branch` và `_path` thể hiện chi tiết từng nhánh và từng đường đi.

Trong PowerShell phải viết `-d xdebug.mode=coverage` có dấu cách. Viết liền thành `-dxdebug.mode=coverage` thì PowerShell cắt tham số ở dấu chấm và PHP báo `Could not open input file`.
