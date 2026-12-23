# Minh chứng kiểm thử PHPUnit và độ bao phủ

Đặng Nhật Tinh (50.01.104.162), Nhóm 6

Thư mục lưu log và ảnh của ba đợt chạy trong container `shopmee-web` (PHP 8.2.37, Composer 2.11.4, PHPUnit 11.5.55, Xdebug 3.5.3):

- Ngày 20/12/2026: chạy lần đầu, khi chưa sửa BUG-03 (log 01 đến 05).
- Ngày 22/12/2026: chạy hồi quy trước và sau khi sửa BUG-03 (log 07, 08 và ảnh 09, 10).
- Ngày 23/12/2026: chạy lại trên nhánh `main` để chụp màn hình (các ảnh còn lại).

File `.txt` là đầu ra gốc, dòng đầu ghi lệnh đã chạy. File `.png` là ảnh chụp màn hình.

| Nội dung | Kết quả ghi nhận | Log | Ảnh / Báo cáo |
|---|---|---|---|
| Cài đặt PHPUnit và kiểm tra môi trường | PHPUnit 11.5.55 được cài qua Composer; PHP nạp được Xdebug 3.5.3 | [01_cai-dat-phpunit.txt](01_cai-dat-phpunit.txt) | [Ảnh 01](01_cai-dat-phpunit.png) |
| Chạy 20 ca đầu tiên (20/12) | 20/20 đạt: 9 ca hộp trắng và 11 ca EP/BVA | [02_chay-20-ca.txt](02_chay-20-ca.txt) | |
| Chạy đủ 23 ca, gồm cả 3 ca biên 99 (23/12) | 23/23 đạt: 11 ca hộp trắng và 12 ca EP/BVA | | [Ảnh 02](02_chay-23-ca.png) |
| Đo độ bao phủ bằng Xdebug trên `app/Domain/Cart` | Nhánh 11/11 (100%), dòng 9/9 (100%), đường đi 6/8 (75%) | [03_do-bao-phu-nhanh.txt](03_do-bao-phu-nhanh.txt) | [Ảnh 03](03_do-bao-phu-nhanh.png) |
| Chạy riêng 3 ca biên 99 khi chưa sửa lỗi (20/12) | WB-SL-05 đạt; WB-SL-06 và SM-UT-027 không đạt vì hàm chấp nhận q = 100, trái với R04.1 | [04_known-bug-bien-99.txt](04_known-bug-bien-99.txt) | |
| Chạy cả bộ Unit khi chưa sửa lỗi (20/12) | 41/41 đạt, 51 phép khẳng định; 3 ca biên 99 chạy riêng nên không tính | [05_bo-unit-nhu-ci.txt](05_bo-unit-nhu-ci.txt) | |
| Chạy cả bộ Unit sau khi sửa lỗi (23/12) | 44/44 đạt, 54 phép khẳng định | | [Ảnh 05](05_bo-unit-44-ca.png) |
| Xem chi tiết độ bao phủ của `CartRules.php` | Báo cáo thể hiện các dòng, nhánh và đường đi đã được thực thi | | [Ảnh 06](06_bao-cao-html-CartRules.png), [báo cáo HTML](coverage-html/index.html) |
| Bộ hồi quy trước khi sửa BUG-03 (22/12) | Unit 42/44 đạt, `CartTest` 9/12 đạt | [07_hoi-quy-truoc-sua.txt](07_hoi-quy-truoc-sua.txt) | |
| GitHub Actions trước khi sửa BUG-03 (PR #16) | PHPUnit không đạt, Playwright đạt | [Lượt chạy](https://github.com/quocthai07/WinNux-software_testing/actions/runs/51039947865) | [Ảnh 09](09_ci-do-truoc-sua.png) |
| GitHub Actions sau khi sửa BUG-03 (PR #16) | PHPUnit và Playwright đều đạt | [Lượt chạy](https://github.com/quocthai07/WinNux-software_testing/actions/runs/51040780781) | [Ảnh 10](10_ci-do-sang-xanh.png) |
| Bộ hồi quy sau khi sửa BUG-03 (22/12) | Unit 44/44 đạt, `CartTest` 12/12 đạt, nhánh 11/11 | [08_hoi-quy-sau-sua.txt](08_hoi-quy-sau-sua.txt) | [Ảnh 08](08_hoi-quy-sau-sua.png), `CartTest` chạy lại ngày 23/12 |
| PR #16 đã merge, đóng Issue #5 | 9 commit vào `main`, 2 kiểm tra đều đạt | [PR #16](https://github.com/quocthai07/WinNux-software_testing/pull/16) | |

Cách chọn dữ liệu, bảng EP/BVA và phân tích kết quả nằm trong [PHPUnit.md](../PHPUnit.md). Phần CFG, V(G), đường cơ sở, MC/DC và vòng lặp nằm trong [Hop-trang.md](../Hop-trang.md).
