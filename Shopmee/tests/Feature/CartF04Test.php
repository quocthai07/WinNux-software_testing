<?php

namespace Tests\Feature;

use App\Models\Cart;
use App\Models\ProductVariant;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

final class CartF04Test extends TestCase
{
    use RefreshDatabase;

    private const CART = '/api/v1/cart';

    private const PRODUCTS = [
        'SP_A' => [100000, 10],
        'SP_B' => [75000, 1],
        'SP_C' => [40000, 0],
    ];

    public static function cases(): array
    {
        $a = ['SP_A' => 2];
        $both = ['SP_A' => 2, 'SP_B' => 1];

        // Giỏ trước, thao tác, SKU, số lượng, HTTP, giỏ sau, tổng tiền dự tính (đ).
        return [
            'SM-F04-001' => [[], 'add', 'SP_A', 1, 200, ['SP_A' => 1], 100000],
            'SM-F04-002' => [[], 'add', 'SP_A', 2, 200, $a, 200000],
            'SM-F04-003' => [[], 'add', 'SP_A', 9, 200, ['SP_A' => 9], 900000],
            'SM-F04-004' => [[], 'add', 'SP_A', 10, 200, ['SP_A' => 10], 1000000],
            'SM-F04-005' => [[], 'add', 'SP_A', 11, 400, [], 0],
            'SM-F04-006' => [[], 'add', 'SP_C', 1, 400, [], 0],
            'SM-F04-007' => [[], 'add', 'SP_A', 0, 422, [], 0],
            'SM-F04-008' => [[], 'add', 'SP_A', -1, 422, [], 0],
            'SM-F04-009' => [[], 'add', 'SP_A', 1.5, 422, [], 0],
            'SM-F04-010' => [[], 'add', 'SP_A', null, 422, [], 0],
            'SM-F04-011' => [$a, 'add', 'SP_A', 8, 200, ['SP_A' => 10], 1000000],
            'SM-F04-012' => [$a, 'add', 'SP_A', 9, 400, $a, 200000],
            'SM-F04-013' => [$a, 'add', 'SP_B', 1, 200, $both, 275000],
            'SM-F04-014' => [$both, 'update', 'SP_A', 1, 200, ['SP_A' => 1, 'SP_B' => 1], 175000],
            'SM-F04-015' => [$a, 'update', 'SP_A', 10, 200, ['SP_A' => 10], 1000000],
            'SM-F04-016' => [$a, 'update', 'SP_A', 11, 400, $a, 200000],
            'SM-F04-017' => [$a, 'update', 'SP_A', 0, 422, $a, 200000],
            'SM-F04-018' => [$both, 'delete', 'SP_A', null, 200, ['SP_B' => 1], 75000],
            'SM-F04-019' => [$a, 'delete', 'SP_A', null, 200, [], 0],
            'SM-F04-020' => [$both, 'bulk-delete', null, null, 200, [], 0],
        ];
    }

    #[DataProvider('cases')]
    public function test_cart(
        array $before, string $action, ?string $sku, mixed $quantity,
        int $status, array $after, int $total
    ): void {
        $buyer = User::factory()->create();
        $this->actingAs($buyer, 'sanctum');
        $variants = [];
        foreach (self::PRODUCTS as $code => [$price, $stock]) {
            $variants[$code] = ProductVariant::factory()->create([
                'sku' => $code, 'price' => $price, 'stock_quantity' => $stock,
            ]);
        }

        $ids = [];
        if ($before) {
            $cart = Cart::create(['user_id' => $buyer->id]);
            foreach ($before as $code => $qty) {
                $ids[$code] = $cart->items()->create([
                    'product_variant_id' => $variants[$code]->id, 'quantity' => $qty,
                ])->id;
            }
        }

        $response = match ($action) {
            'add' => $this->postJson(self::CART.'/add', [
                'product_variant_id' => $variants[$sku]->id, 'quantity' => $quantity,
            ]),
            'update' => $this->putJson(self::CART.'/update', [
                'cart_item_id' => $ids[$sku], 'quantity' => $quantity,
            ]),
            'delete' => $this->deleteJson(self::CART.'/'.$ids[$sku]),
            'bulk-delete' => $this->postJson(self::CART.'/bulk-delete', ['cart_item_ids' => array_values($ids)]),
        };

        $response->assertStatus($status);
        if ($status === 422) {
            $response->assertJsonValidationErrors('quantity');
        } else {
            $response->assertJsonPath('success', $status === 200);
        }

        $groups = $this->getJson(self::CART)->assertOk()->assertJsonPath('success', true)->json('data');
        if ($after === []) {
            $this->assertSame([], $groups);
        }
        $lines = collect($groups)->pluck('items')->collapse();
        $this->assertCount(count($after), $lines);
        $this->assertDatabaseCount('cart_items', count($after));
        foreach ($lines as $line) {
            $code = $line['sku'];
            $this->assertArrayHasKey($code, $after);
            $this->assertSame($variants[$code]->id, $line['variant_id']);
            $this->assertSame($after[$code], $line['quantity']);
            $this->assertSame(self::PRODUCTS[$code][0], $line['price']);
            $this->assertSame(self::PRODUCTS[$code][1], $line['stock_quantity']);
            $this->assertTrue($line['is_available']);
            $this->assertDatabaseHas('cart_items', [
                'id' => $line['cart_item_id'], 'product_variant_id' => $line['variant_id'],
                'quantity' => $line['quantity'],
            ]);
        }
        $this->assertEqualsCanonicalizing(array_keys($after), $lines->pluck('sku')->all());
        $this->getJson(self::CART.'/count')->assertOk()->assertJsonPath('count', array_sum($after));
        // GET /cart chỉ trả các dòng. Giá trị mong đợi đã tính trước, độc lập với checkout.
        $this->assertSame($total, $lines->sum(fn ($line) => $line['price'] * $line['quantity']));
        foreach ($variants as $code => $variant) {
            $this->assertSame(self::PRODUCTS[$code][1], $variant->fresh()->stock_quantity);
        }
    }
}
