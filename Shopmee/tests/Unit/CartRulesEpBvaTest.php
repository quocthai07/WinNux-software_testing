<?php

namespace Tests\Unit;

use App\Domain\Cart\CartRules;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\Attributes\Group;
use PHPUnit\Framework\Attributes\TestDox;
use PHPUnit\Framework\TestCase;

final class CartRulesEpBvaTest extends TestCase
{
    public static function quantities(): array
    {
        return [
            'SM-UT-021 EP kiểu null' => [null, 10, false],
            'SM-UT-022 EP kiểu bool' => [true, 10, false],
            'SM-UT-023 BVA tồn kho nhỏ nhất, q = S = 1' => [1, 1, true],
            'SM-UT-024 BVA tồn kho nhỏ nhất, q = S + 1' => [2, 1, false],
            'SM-UT-025 BVA ngay dưới biên 99' => [98, 200, true],
            'SM-UT-026 BVA q = S = 99' => [99, 99, true],
        ];
    }

    #[DataProvider('quantities')]
    #[TestDox('kiemTraSoLuongMua EP/BVA: $_dataName')]
    public function test_kiem_tra_so_luong_mua(mixed $q, int $S, bool $expected): void
    {
        self::assertSame($expected, CartRules::allowsQuantity($q, $S));
    }

    public static function upperBound(): array
    {
        return [
            'SM-UT-027 BVA q = S = 100' => [100, 100, false],
        ];
    }

    #[Group('known-bug')]
    #[DataProvider('upperBound')]
    #[TestDox('kiemTraSoLuongMua biên 99: $_dataName')]
    public function test_kiem_tra_so_luong_mua_bien_99(int $q, int $S, bool $expected): void
    {
        self::assertSame($expected, CartRules::allowsQuantity($q, $S));
    }

    public static function totals(): array
    {
        $line = static fn (string $price, int $qty): array => ['unit_price' => $price, 'quantity' => $qty];

        return [
            'SM-UT-028 BVA đơn giá nhỏ nhất 0.01, q = 1' => [[$line('0.01', 1)], '0.01'],
            'SM-UT-029 BVA đơn giá 0.01, q = 99' => [[$line('0.01', 99)], '0.99'],
            'SM-UT-030 BVA q = 99 với đơn giá thường' => [[$line('10000.00', 99)], '990000.00'],
            'SM-UT-031 EP đơn giá 1 chữ số lẻ' => [[$line('12.5', 2)], '25.00'],
            'SM-UT-032 EP đơn giá không có phần lẻ' => [[$line('15000', 3)], '45000.00'],
        ];
    }

    #[DataProvider('totals')]
    #[TestDox('tinhTongGioHang EP/BVA: $_dataName')]
    public function test_tinh_tong_gio_hang(array $items, string $expected): void
    {
        self::assertSame($expected, CartRules::total($items));
    }
}
