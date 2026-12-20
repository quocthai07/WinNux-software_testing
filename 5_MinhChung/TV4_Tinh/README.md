# Minh chứng TV4, Đặng Nhật Tinh: kiểm thử đơn vị PHPUnit

Chạy ngày 20/12/2026 trong container `shopmee-web` (PHP 8.2.37, Composer 2.11.4, PHPUnit 11.5.55, Xdebug 3.5.3). Mỗi file `.txt` là đầu ra gốc của lệnh ghi ở dòng đầu file. Ảnh `.png` cùng tên được dựng lại từ chính file `.txt` đó để dán vào tiểu luận.

| File | Nội dung |
|---|---|
| [01_cai-dat-phpunit](01_cai-dat-phpunit.png) | PHPUnit 11.5.55 được cài qua Composer (`require-dev` trong `composer.json`). PHP nạp được Xdebug 3.5.3 |
| [02_chay-20-ca](02_chay-20-ca.png) | 20 ca của Tinh (WB-SL-01 đến 04, WB-TT-01 đến 05, SM-UT-021 đến 032), 20/20 đạt |
| [03_do-bao-phu-nhanh](03_do-bao-phu-nhanh.png) | Độ bao phủ do Xdebug đo trên `app/Domain/Cart`: nhánh 11/11 (100%), dòng 9/9 (100%) |
| [04_known-bug-bien-99](04_known-bug-bien-99.png) | Nhóm `known-bug`: WB-SL-06 và SM-UT-027 không đạt vì hàm chấp nhận q = 100, trái với R04.1 |
| [05_bo-unit-nhu-ci](05_bo-unit-nhu-ci.png) | Cả bộ Unit, cùng lệnh với GitHub Actions: 41/41 đạt |
| [06_bao-cao-html-CartRules](06_bao-cao-html-CartRules.png) | Ảnh chụp báo cáo HTML của php-code-coverage cho `CartRules.php` |
| [coverage-html/](coverage-html/index.html) | Báo cáo HTML đầy đủ, mở `index.html` bằng trình duyệt. Các trang `_branch` và `_path` liệt kê từng nhánh và đường đi |

Phân tích và bảng ca kiểm thử: [testing/tinh/PHPUnit.md](../../testing/tinh/PHPUnit.md).
