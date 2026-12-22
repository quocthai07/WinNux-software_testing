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
| 3 | Nguyễn Hoàng Long | 50.01.104.085 | 0 ca thủ công R04–R05, EP+BVA, Bảng QĐ, Chuyển trạng thái, 2 phiên thăm dò, RTM, 3–4 Issues (5 Whys), 5 kịch bản Playwright |
| 4 | Đặng Nhật Tinh | 50.01.104.162 | Hộp trắng 2 hàm PHP (CFG, V(G), MC/DC, vòng lặp), >=20 PHPUnit, coverage >=80%, PR hồi quy CI |

## 3. Cấu trúc quản lý trên GitHub
* **Bảng công việc (Projects):** Theo dõi tiến độ qua 4 trạng thái: `To do` $\rightarrow$ `In progress` $\rightarrow$ `Review` $\rightarrow$ `Done`.
* **Quản lý lỗi (Issues & Labels):** Phân loại khiếm khuyết với các nhãn `bug`, `severity:high`, `severity:low`.

## 4. Hướng dẫn chạy môi trường (3 bước)
```bash
git clone [https://github.com/quocthai07/WinNux-software_testing.git](https://github.com/quocthai07/WinNux-software_testing.git)
cd WinNux-software_testing
docker compose up -d
