<?php

namespace Tests\Unit;

use App\Domain\Cart\CartRules;
use ArrayIterator;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

final class CartRulesTest extends TestCase
{
    public static function quantities(): array
    {
        return [
            'SM-UT-001' => ['2', 10, false],
            'SM-UT-002' => [1.5, 10, false],
            'SM-UT-003' => [-1, 10, false],
            'SM-UT-004' => [0, 10, false],
            'SM-UT-005' => [1, 10, true],
            'SM-UT-006' => [2, 10, true],
            'SM-UT-007' => [9, 10, true],
            'SM-UT-008' => [10, 10, true],
            'SM-UT-009' => [11, 10, false],
            'SM-UT-010' => [1, 0, false],
        ];
    }

    #[DataProvider('quantities')]
    public function test_quantity(mixed $quantity, int $stock, bool $expected): void
    {
        self::assertSame($expected, CartRules::allowsQuantity($quantity, $stock));
    }

    public static function totals(): array
    {
        $a = ['unit_price' => '100000.00', 'quantity' => 2];
        $b = ['unit_price' => '75000.00', 'quantity' => 1];
        $free = ['unit_price' => '0.00', 'quantity' => 3];
        $small = ['unit_price' => '0.10', 'quantity' => 3];

        return [
            'SM-UT-011' => [[], '0.00'],
            'SM-UT-012' => [[$b], '75000.00'],
            'SM-UT-013' => [[$a], '200000.00'],
            'SM-UT-014' => [[$a, $b], '275000.00'],
            'SM-UT-015' => [[$b, $a], '275000.00'],
            'SM-UT-016' => [[$free], '0.00'],
            'SM-UT-017' => [[$a, $free, $b], '275000.00'],
            'SM-UT-018' => [[$small], '0.30'],
            'SM-UT-019' => [[$small, ['unit_price' => '19.99', 'quantity' => 2]], '40.28'],
            'SM-UT-020' => [[['unit_price' => '999999999999.99', 'quantity' => 10]], '9999999999999.90'],
        ];
    }

    #[DataProvider('totals')]
    public function test_total(array $items, string $expected): void
    {
        self::assertSame($expected, CartRules::total($items));
        self::assertSame($expected, CartRules::total(new ArrayIterator($items)));
    }
}
