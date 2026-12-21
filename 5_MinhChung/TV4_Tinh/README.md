# Minh chứng kiểm thử PHPUnit và độ bao phủ

Đặng Nhật Tinh (50.01.104.162), Nhóm 6

Thư mục lưu minh chứng cho lần chạy ngày 20/12/2026 trong container `shopmee-web`, với PHP 8.2.37, Composer 2.11.4, PHPUnit 11.5.55 và Xdebug 3.5.3. Mỗi file `.txt` chứa đầu ra gốc và lệnh chạy ở dòng đầu. Các ảnh PNG từ 01 đến 05 được dựng lại từ nội dung log để đưa vào tiểu luận; ảnh 06 là ảnh chụp báo cáo HTML. Có thể đối chiếu kết quả trong ảnh với các file log đi kèm.

| Nội dung | Kết quả ghi nhận | Log | Ảnh / Báo cáo |
|---|---|---|---|
| Cài đặt PHPUnit và kiểm tra môi trường | PHPUnit 11.5.55 được cài qua Composer; PHP nạp được Xdebug 3.5.3 | [01_cai-dat-phpunit.txt](01_cai-dat-phpunit.txt) | [Ảnh 01](01_cai-dat-phpunit.png) |
| Chạy bộ 20 ca đã viết | 20/20 đạt: 9 ca hộp trắng và 11 ca EP/BVA chạy mặc định | [02_chay-20-ca.txt](02_chay-20-ca.txt) | [Ảnh 02](02_chay-20-ca.png) |
| Đo độ bao phủ bằng Xdebug trên `app/Domain/Cart` | Nhánh 11/11 (100%), dòng 9/9 (100%), đường đi 6/8 (75%) | [03_do-bao-phu-nhanh.txt](03_do-bao-phu-nhanh.txt) | [Ảnh 03](03_do-bao-phu-nhanh.png) |
| Chạy riêng 3 ca trong nhóm `known-bug` | WB-SL-05 đạt; WB-SL-06 và SM-UT-027 không đạt vì hàm chấp nhận q = 100, trái với R04.1 | [04_known-bug-bien-99.txt](04_known-bug-bien-99.txt) | [Ảnh 04](04_known-bug-bien-99.png) |
| Chạy cả bộ Unit bằng cùng lệnh với CI | 41/41 đạt, 51 phép khẳng định; nhóm `known-bug` không chạy | [05_bo-unit-nhu-ci.txt](05_bo-unit-nhu-ci.txt) | [Ảnh 05](05_bo-unit-nhu-ci.png) |
| Xem chi tiết độ bao phủ của `CartRules.php` | Báo cáo thể hiện các dòng, nhánh và đường đi đã được thực thi | [Log tạo báo cáo](03_do-bao-phu-nhanh.txt) | [Ảnh 06](06_bao-cao-html-CartRules.png), [báo cáo HTML](coverage-html/index.html) |

Cách chọn dữ liệu, bảng EP/BVA và phân tích kết quả nằm trong [PHPUnit.md](../../testing/tinh/PHPUnit.md). Phần CFG, V(G), đường cơ sở, MC/DC và vòng lặp nằm trong [Hop-trang.md](../../testing/tinh/Hop-trang.md).
