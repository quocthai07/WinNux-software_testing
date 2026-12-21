# [BUG-L02] Sổ địa chỉ chấp nhận số điện thoại sai độ dài hoặc có chữ

**TC-061, TC-063, TC-064 / R05.1** · Severity **Medium** · Priority **P2** · New

Kiểm thử ngày 21/12/2026 trên Windows, Laravel 12.62, PHP 8.2.12, MySQL 8.0.46, dữ liệu giả. Mã nguồn 4a11060. Đường dẫn API tương đối với /api/v1. Tái hiện 2/2 lần theo điều kiện đã nêu.

## Các bước tái hiện

1. Đăng nhập tài khoản có sổ địa chỉ trống.
2. POST /addresses/add lần lượt với 090123456, 09012345678 và 09012A4567 trên ba tài khoản thử.
3. Đọc GET /addresses.

## Kết quả mong đợi

Từ chối cả ba giá trị. Chỉ lưu SĐT có đúng 10 chữ số.

## Kết quả thực tế

Cả ba lần trả HTTP 201. Đọc lại API và MySQL đều thấy SĐT sai đã lưu.

## Minh chứng

```text
TC-061    090123456      HTTP 201    1 địa chỉ đã lưu
TC-062    0901234567     HTTP 201    1 địa chỉ hợp lệ (đối chứng)
TC-063    09012345678    HTTP 201    1 địa chỉ đã lưu
TC-064    09012A4567     HTTP 201    1 địa chỉ đã lưu
```

Giữ nguyên các trường còn lại như mẫu trong `cases.mjs` với địa chỉ 12 Đường Mẫu, Phường 4, Quận 5, TP HCM. Đối chiếu SĐT bằng chuỗi để giữ số 0 đầu.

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
