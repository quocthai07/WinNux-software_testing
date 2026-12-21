# [BUG-L02] Sổ địa chỉ chấp nhận số điện thoại sai độ dài hoặc có chữ

**TC-061, TC-063, TC-064 / R05.1** · Severity **Medium** · Priority **P2** · [Issue #6](https://github.com/quocthai07/WinNux-software_testing/issues/6)

Ngày 21/12/2026, Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46. Kiểm thử lại trên mã ứng dụng 479e9e7 với FullTestDataSeeder.php. Tái hiện 2/2 lần theo điều kiện đã nêu. Các đường dẫn API tương đối với /api/v1. Issue ban đầu lưu bằng chứng của lượt thử trước khi chuyển seed.

## Các bước tái hiện

1. Đăng nhập khach3, có 1 địa chỉ mặc định.
2. POST /addresses/add theo địa chỉ gốc, thay SĐT bằng 090123456, 09012345678 hoặc 09012A4567 ở các ca độc lập.
3. GET /addresses, đối chiếu MySQL.

## Kết quả mong đợi

Từ chối từng giá trị sai, chỉ giữ địa chỉ gốc. SĐT hợp lệ phải có đúng 10 chữ số.

## Kết quả thực tế

Mỗi ca trả HTTP 201. Địa chỉ cũ còn nguyên và một địa chỉ mới chứa SĐT sai được lưu. Tổng 2 địa chỉ.

## Minh chứng

```text
TC-061    090123456      HTTP 201    2 địa chỉ sau khi thêm
TC-062    0901234567     HTTP 201    2 địa chỉ, số mới hợp lệ (đối chứng)
TC-063    09012345678    HTTP 201    2 địa chỉ sau khi thêm
TC-064    09012A4567     HTTP 201    2 địa chỉ sau khi thêm
```

Địa chỉ gốc của khach3 tại 100 Võ Văn Ngân được giữ nguyên trong cả bốn ca. Chỉ thay SĐT khi thêm địa chỉ mới.

Tra mã ca trong [lượt đầu](results.json) và [lượt lặp](results-repeat.json). Phần `log` ghi phản hồi HTTP. Phần `database` ghi dữ liệu sau thao tác.

## 5 Whys

1. Sổ địa chỉ lưu cả giá trị 9, 11 ký tự và có chữ.
2. Dịch vụ ghi nguyên receiver_phone đã xác thực.
3. Ba giá trị đều qua StoreAddressRequest.
4. Trường này chỉ bắt buộc là chuỗi tối đa 20 ký tự.
5. Quy tắc đúng 10 chữ số chưa có trong kiểm tra dữ liệu phía máy chủ.

Phân tích kỹ thuật cần được người sửa xác nhận trong Shopmee/app/Http/Requests/Api/V1/StoreAddressRequest.php.

## Đề xuất sửa và kiểm tra lại

Kiểm tra đúng 10 chữ số trên API thêm và sửa, giữ số 0 đầu. Chạy lại TC-061 đến TC-064.

Chưa có kết quả kiểm thử xác nhận sau sửa.
