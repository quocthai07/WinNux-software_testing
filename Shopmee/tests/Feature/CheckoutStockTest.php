<?php

namespace Tests\Feature;

use App\Enums\PaymentMethod;
use App\Models\Cart;
use App\Models\OrderItem;
use App\Models\ProductVariant;
use App\Models\User;
use App\Models\UserAddress;
use Illuminate\Foundation\Testing\RefreshDatabase;
use RuntimeException;
use Tests\TestCase;

final class CheckoutStockTest extends TestCase
{
    use RefreshDatabase;

    private function checkoutData(User $buyer, ProductVariant $a, ProductVariant $b): array
    {
        $cart = Cart::create(['user_id' => $buyer->id]);
        $cart->items()->create(['product_variant_id' => $a->id, 'quantity' => 2]);
        $cart->items()->create(['product_variant_id' => $b->id, 'quantity' => 1]);

        return [
            'user_address_id' => UserAddress::factory()->create(['user_id' => $buyer->id])->id,
            'payment_method' => PaymentMethod::COD->value,
        ];
    }

    public function test_cod_debits_stock_and_only_owner_can_cancel_once(): void
    {
        $buyer = User::factory()->create();
        $other = User::factory()->create();
        $a = ProductVariant::factory()->create(['price' => 100000, 'stock_quantity' => 10]);
        $b = ProductVariant::factory()->create(['price' => 75000, 'stock_quantity' => 1]);
        $data = $this->checkoutData($buyer, $a, $b);

        $id = $this->actingAs($buyer, 'sanctum')->postJson('/api/v1/checkout', $data)
            ->assertCreated()->assertJsonPath('data.total_amount', 275000)->json('data.order_id');
        $this->assertDatabaseHas('orders', [
            'id' => $id, 'user_id' => $buyer->id, 'total_amount' => 275000,
            'payment_method' => 'cash_on_delivery', 'status' => 'pending',
        ]);
        $this->assertDatabaseCount('cart_items', 0);
        $this->assertDatabaseCount('order_items', 2);
        foreach ([[$a, 2, 100000], [$b, 1, 75000]] as [$variant, $quantity, $price]) {
            $this->assertDatabaseHas('order_items', [
                'order_id' => $id, 'product_variant_id' => $variant->id,
                'quantity' => $quantity, 'unit_price' => $price,
            ]);
        }

        $cancel = "/api/v1/orders/{$id}/cancel";
        $this->actingAs($other, 'sanctum')->getJson('/api/v1/orders')->assertOk()->assertJsonCount(0, 'data');
        $this->postJson($cancel)->assertNotFound();
        $this->assertDatabaseHas('orders', ['id' => $id, 'status' => 'pending']);
        $this->assertSame([8, 0], [$a->fresh()->stock_quantity, $b->fresh()->stock_quantity]);

        $this->actingAs($buyer, 'sanctum')->postJson($cancel)->assertOk();
        $this->assertDatabaseHas('orders', ['id' => $id, 'status' => 'cancelled']);
        $this->assertSame([10, 1], [$a->fresh()->stock_quantity, $b->fresh()->stock_quantity]);
        $this->postJson($cancel)->assertStatus(400);
        $this->assertSame([10, 1], [$a->fresh()->stock_quantity, $b->fresh()->stock_quantity]);
    }

    public function test_second_detail_write_failure_rolls_back_order_stock_and_cart(): void
    {
        $buyer = User::factory()->create();
        $a = ProductVariant::factory()->create(['price' => 100000, 'stock_quantity' => 10]);
        $b = ProductVariant::factory()->create(['price' => 75000, 'stock_quantity' => 1]);
        $data = $this->checkoutData($buyer, $a, $b);
        $writes = 0;
        OrderItem::creating(function () use (&$writes) {
            if (++$writes === 2) {
                throw new RuntimeException('RR07: simulated second item write failure');
            }
        });

        $this->actingAs($buyer, 'sanctum')->postJson('/api/v1/checkout', $data)
            ->assertStatus(500)->assertJsonPath('success', false);
        $this->assertSame(2, $writes);
        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
        $this->assertDatabaseCount('cart_items', 2);
        $this->assertDatabaseHas('cart_items', ['product_variant_id' => $a->id, 'quantity' => 2]);
        $this->assertDatabaseHas('cart_items', ['product_variant_id' => $b->id, 'quantity' => 1]);
        $this->assertSame([10, 1], [$a->fresh()->stock_quantity, $b->fresh()->stock_quantity]);
    }

    public function test_checkout_uses_only_selected_lines_and_current_price(): void
    {
        $buyer = User::factory()->create();
        $a = ProductVariant::factory()->create(['price' => 100000, 'stock_quantity' => 10]);
        $b = ProductVariant::factory()->create(['price' => 75000, 'stock_quantity' => 1]);
        $data = $this->checkoutData($buyer, $a, $b);
        $a->update(['price' => '99999.95']);
        $cart = Cart::where('user_id', $buyer->id)->firstOrFail();
        $data['cart_item_ids'] = [$cart->items()->where('product_variant_id', $a->id)->firstOrFail()->id];

        $this->actingAs($buyer, 'sanctum')->postJson('/api/v1/checkout', $data)
            ->assertCreated()->assertJsonPath('data.total_amount', 199999.9);
        $this->assertDatabaseHas('orders', ['total_amount' => '199999.90']);
        $this->assertDatabaseCount('order_items', 1);
        $this->assertDatabaseHas('order_items', ['product_variant_id' => $a->id, 'unit_price' => '99999.95']);
        $this->assertDatabaseCount('cart_items', 1);
        $this->assertDatabaseHas('cart_items', ['product_variant_id' => $b->id, 'quantity' => 1]);
        $this->assertSame([8, 1], [$a->fresh()->stock_quantity, $b->fresh()->stock_quantity]);
    }
}
