<?php

namespace Tests\Integration;

use App\Enums\PaymentMethod;
use App\Models\Cart;
use App\Models\Order;
use App\Models\ProductVariant;
use App\Models\User;
use App\Models\UserAddress;
use App\Services\OrderService;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * RR12. Run explicitly against the local Compose db with the command in testing/long.
 * Both transactions read the final unit before either transaction decrements stock.
 */
final class LastStockMySqlTest extends TestCase
{
    public function test_two_mysql_sessions_cannot_sell_the_last_unit_twice(): void
    {
        if (! app()->environment('testing') || config('database.default') !== 'mysql'
            || config('database.connections.mysql.host') !== 'db') {
            $this->markTestSkipped('Requires the local Compose MySQL test environment.');
        }

        $schema = 'shopmee_rr12_'.bin2hex(random_bytes(6));
        $admin = DB::connection('mysql');
        $admin->statement("CREATE DATABASE `{$schema}` CHARACTER SET utf8mb4");

        try {
            foreach (['buyer_a', 'buyer_b'] as $connection) {
                config(["database.connections.$connection" => array_replace(
                    config('database.connections.mysql'), ['database' => $schema, 'url' => null]
                )]);
            }
            DB::setDefaultConnection('buyer_a');
            $this->assertSame($schema, DB::selectOne('SELECT DATABASE() AS db')->db);
            $this->assertSame($schema, DB::connection('buyer_b')->selectOne('SELECT DATABASE() AS db')->db);
            $this->artisan('migrate', ['--database' => 'buyer_a'])->assertSuccessful();
            $last = ProductVariant::factory()->create(['sku' => 'SP_B', 'stock_quantity' => 1, 'price' => 75000]);
            $a = User::factory()->create();
            $b = User::factory()->create();
            $first = $this->prepareCart($a, $last);
            $second = $this->prepareCart($b, $last);

            // A has just read stock=1. Commit B on a separate PDO before A resumes.
            $winner = null;
            Order::creating(function (Order $order) use ($a, $b, $second, &$winner) {
                if ($order->user_id !== $a->id) {
                    return;
                }

                $this->assertGreaterThan(0, DB::transactionLevel());
                $this->assertNotSame(DB::connection()->getPdo(), DB::connection('buyer_b')->getPdo());
                DB::setDefaultConnection('buyer_b');
                try {
                    $winner = app(OrderService::class)->processCheckout($b->id, $second);
                } finally {
                    DB::setDefaultConnection('buyer_a');
                }
            });

            $response = $this->actingAs($a, 'sanctum')->postJson('/api/v1/checkout', $first);
            $this->assertNotNull($winner);
            $this->assertFalse($response->isSuccessful());
            $this->assertDatabaseCount('orders', 1);
            $this->assertDatabaseHas('orders', ['user_id' => $b->id, 'total_amount' => 75000]);
            $this->assertDatabaseCount('order_items', 1);
            $this->assertDatabaseHas('order_items', ['order_id' => $winner->id, 'quantity' => 1]);
            $this->assertSame(0, $last->fresh()->stock_quantity);
            $this->assertDatabaseCount('cart_items', 1);
            $this->assertSame(1, Cart::where('user_id', $a->id)->firstOrFail()->items()->count());

            // Log the response separately. C03 has not specified the rejection status.
            fwrite(STDOUT, sprintf("RR12: A HTTP %d, B committed, orders=1, items=1, stock=0, A cart=1\n", $response->status()));
        } finally {
            DB::setDefaultConnection('mysql');
            DB::purge('buyer_a');
            DB::purge('buyer_b');
            $admin->statement("DROP DATABASE `{$schema}`");
        }
    }

    private function prepareCart(User $buyer, ProductVariant $variant): array
    {
        Cart::create(['user_id' => $buyer->id])->items()->create([
            'product_variant_id' => $variant->id, 'quantity' => 1,
        ]);

        return [
            'user_address_id' => UserAddress::factory()->create(['user_id' => $buyer->id])->id,
            'payment_method' => PaymentMethod::COD->value,
        ];
    }
}
