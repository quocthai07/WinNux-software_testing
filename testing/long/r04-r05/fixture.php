<?php

// Dữ liệu giả độc lập. Chạy từ CLI trên database tạm, không dùng tài khoản của shop.
use App\Enums\UserRole;
use App\Models\Cart;
use App\Models\Product;
use App\Models\ProductVariant;
use App\Models\Shop;
use App\Models\User;
use App\Models\UserAddress;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\DB;

if (PHP_SAPI !== 'cli' || getenv('APP_ENV') !== 'testing' ||
    !preg_match('/^shopmee_long_tc_[a-z0-9]+$/D', (string) getenv('DB_DATABASE'))) {
    exit("Requires APP_ENV=testing and a dedicated shopmee_long_tc_* database.\n");
}
$root = dirname(__DIR__, 3).'/Shopmee';
require $root.'/vendor/autoload.php';
$app = require $root.'/bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();
if (DB::connection()->getDriverName() !== 'mysql'
    || DB::selectOne('SELECT DATABASE() AS db')->db !== getenv('DB_DATABASE')
    || !in_array(config('database.connections.mysql.host'), ['127.0.0.1', 'localhost', 'db'], true)) {
    throw new RuntimeException('Unexpected database.');
}

$input = json_decode(stream_get_contents(STDIN), true, flags: JSON_THROW_ON_ERROR);
$out = [];
if ($argv[1] === 'setup') {
    $run = bin2hex(random_bytes(5));
    $out = DB::transaction(function () use ($run, $input) {
        $seller = User::factory()->create(['role' => UserRole::Seller, 'email' => "shop-$run@example.test"]);
        $shop = Shop::factory()->create(['owner_id' => $seller->id, 'name' => 'Shop kiểm thử']);
        $cases = [];
        foreach ($input as $id => $config) {
            $buyer = User::factory()->create(['email' => "tc$id-$run@example.test", 'name' => "Khách TC-$id"]);
            $addr = null;
            if ($config['address'] ?? true) {
                $addr = UserAddress::factory()->create([
                    'user_id' => $buyer->id, 'receiver_name' => 'Khách thử', 'receiver_phone' => '0901234567',
                    'province' => 'TP HCM', 'district' => 'Quận 5', 'ward' => 'Phường 4',
                    'specific_address' => '12 Đường Mẫu', 'is_default' => true,
                ]);
            }
            $cart = Cart::create(['user_id' => $buyer->id]);
            $cases[$id] = ['email' => $buyer->email, 'seller' => $seller->email, 'address' => $addr?->id,
                'cart' => $cart->id, 'variants' => [], 'rows' => []];
            foreach (['A' => 100000, 'B' => 75000] as $code => $price) {
                $product = Product::factory()->create(['shop_id' => $shop->id, 'name' => "SP_$code TC-$id"]);
                $variant = ProductVariant::factory()->create([
                    'product_id' => $product->id, 'variant_name' => "SP_$code", 'sku' => "$run-$id-$code",
                    'price' => $price, 'stock_quantity' => $code === 'A' ? ($config['stock'] ?? 10) : 1,
                ]);
                $cases[$id]['variants'][$code] = $variant->id;
                $cases[$id]['products'][$code] = $product->id;
                if ($config[$code] ?? 0) {
                    $cases[$id]['rows'][$code] = $cart->items()->create([
                        'product_variant_id' => $variant->id, 'quantity' => $config[$code],
                    ])->id;
                }
            }
        }

        return $cases;
    });
} elseif ($argv[1] === 'read') {
    foreach ($input as $id => $case) {
        $uid = DB::table('carts')->where('id', $case['cart'])->value('user_id');
        $stock = $cart = [];
        foreach ($case['variants'] as $code => $variant) {
            $stock[$code] = DB::table('product_variants')->where('id', $variant)->value('stock_quantity');
            $cart[$code] = DB::table('cart_items')->where('cart_id', $case['cart'])
                ->where('product_variant_id', $variant)->pluck('quantity')->all();
        }
        $orders = DB::table('orders')->where('user_id', $uid)->orderBy('id')
            ->get(['id', 'status', 'payment_status', 'payment_method', 'total_amount', 'user_address_id']);
        foreach ($orders as $order) {
            $order->items = DB::table('order_items')->where('order_id', $order->id)
                ->get(['product_variant_id', 'quantity', 'unit_price']);
        }
        $out[$id] = ['cart' => $cart, 'stock' => $stock, 'orders' => $orders, 'addresses' =>
            DB::table('user_addresses')->where('user_id', $uid)->get(['receiver_phone', 'specific_address'])];
    }
} else {
    throw new RuntimeException('Use setup or read.');
}
echo json_encode($out, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
