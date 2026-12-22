<?php

namespace App\Domain\Cart;

use Brick\Math\BigDecimal;

final class CartRules
{
    /** R04.1: số lượng tối đa của một biến thể trong giỏ. */
    public const MAX_QUANTITY = 99;

    /** Check the final quantity of one variant, including any units already in the cart. */
    public static function allowsQuantity(mixed $quantity, int $stock): bool
    {
        if (! is_int($quantity)) {
            return false;
        }

        if ($quantity < 1 || $quantity > min($stock, self::MAX_QUANTITY)) {
            return false;
        }

        return true;
    }

    /** @param iterable<array{unit_price: numeric-string, quantity: int}> $items */
    public static function total(iterable $items): string
    {
        $total = BigDecimal::zero();
        foreach ($items as $item) {
            $total = $total->plus(BigDecimal::of($item['unit_price'])->multipliedBy($item['quantity']));
        }

        return (string) $total->toScale(2);
    }
}
