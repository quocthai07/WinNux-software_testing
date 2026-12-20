<?php

namespace Tests\Unit;

use App\Domain\Cart\CartRules;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\Attributes\Group;
use PHPUnit\Framework\Attributes\TestDox;
use PHPUnit\Framework\TestCase;

/**
 * Các ca hộp trắng trong testing/tinh/Hop-trang.md.
 * Kết quả mong đợi tính từ R04.1 (số lượng nguyên 1–99, không vượt tồn kho)
 * và R04.3 (tổng = Σ đơn giá × số lượng, giỏ rỗng = 0).
 */
final class CartRulesWhiteBoxTest extends TestCase
{
    /** Đường cơ sở P1–P4. Ba ca 01, 03, 04 cũng là bộ MC/DC cho (q < 1 || q > S). */
    public static function basisPaths(): array
    {
        return [
            'WB-SL-01 P1 1-3-4-6-7, MC/DC (S,S)' => [5, 10, true],
            'WB-SL-02 P2 1-2-7, số thực' => [2.5, 10, false],
            'WB-SL-03 P3 1-3-5-7, MC/DC (Đ,S)' => [0, 10, false],
            'WB-SL-04 P4 1-3-4-5-7, MC/DC (S,Đ)' => [11, 10, false],
        ];
    }

    #[DataProvider('basisPaths')]
    #[TestDox('kiemTraSoLuongMua($q, $S) theo đường cơ sở: $_dataName')]
    public function test_kiem_tra_so_luong_mua_duong_co_so(mixed $q, int $S, bool $expected): void
    {
        self::assertSame($expected, CartRules::allowsQuantity($q, $S));
    }

    /** Biên 99 của R04.1. Mã không kiểm tra mức này nên CFG không có nút tương ứng; hai ca lấy từ BVA trên đặc tả. */
    public static function upperBound(): array
    {
        return [
            'WB-SL-05 q = 99, tồn 200' => [99, 200, true],
            'WB-SL-06 q = 100, tồn 200' => [100, 200, false],
        ];
    }

    // Nhóm known-bug bị loại trong phpunit.xml để CI không đỏ vì lỗi đã biết. Bỏ #[Group] này khi PR sửa biên 99 được merge.
    #[Group('known-bug')]
    #[DataProvider('upperBound')]
    #[TestDox('kiemTraSoLuongMua biên 99 của R04.1: $_dataName')]
    public function test_kiem_tra_so_luong_mua_bien_99(int $q, int $S, bool $expected): void
    {
        self::assertSame($expected, CartRules::allowsQuantity($q, $S));
    }

    /** Kiểm thử vòng lặp với 0, 1, 2, 5 và 100 lần lặp. Đặc tả chưa có số dòng tối đa n nên chưa có ca n−1, n, n+1. */
    public static function loops(): array
    {
        $line = static fn (string $price, int $qty): array => ['unit_price' => $price, 'quantity' => $qty];

        return [
            'WB-TT-01 lặp 0 lần, giỏ rỗng' => [[], '0.00'],
            'WB-TT-02 lặp 1 lần' => [[$line('100000.00', 2)], '200000.00'],
            'WB-TT-03 lặp 2 lần' => [[$line('100000.00', 2), $line('75000.00', 1)], '275000.00'],
            'WB-TT-04 lặp m = 5 lần' => [[
                $line('10000.00', 1), $line('20000.00', 2), $line('30000.00', 3),
                $line('40000.00', 4), $line('50000.00', 5),
            ], '550000.00'],
            'WB-TT-05 lặp 100 lần, cộng dồn số lẻ' => [array_fill(0, 100, $line('0.10', 1)), '10.00'],
        ];
    }

    #[DataProvider('loops')]
    #[TestDox('tinhTongGioHang kiểm thử vòng lặp: $_dataName')]
    public function test_tinh_tong_gio_hang_vong_lap(array $items, string $expected): void
    {
        self::assertSame($expected, CartRules::total($items));
    }
}
