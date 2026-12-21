<?php

// Chỉ dùng với một bản FullTestDataSeeder riêng cho phiên kiểm thử, chạy tuần tự.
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

if (!$app->environment('testing') || $app->configurationIsCached()) {
    throw new RuntimeException('Use APP_ENV=testing without a cached configuration.');
}

function ensureSeed(bool $valid, string $reason): void
{
    if (!$valid) {
        throw new RuntimeException('FullTestDataSeeder: '.$reason);
    }
}

$input = json_decode(stream_get_contents(STDIN), true, flags: JSON_THROW_ON_ERROR);
$action = $argv[1] ?? '';
$buyer = DB::table('users')->where('email', 'khach3@shopmee.vn')->sole();
$other = DB::table('users')->where('email', 'khach2@shopmee.vn')->sole();
$uid = $buyer->id;
$cartId = DB::table('carts')->where('user_id', $uid)->sole()->id;
$orders = fn () => DB::table('orders')->where('user_id', $uid);
$items = fn () => DB::table('cart_items')->where('cart_id', $cartId);
$addresses = fn () => DB::table('user_addresses')->where('user_id', $uid);
$otherOrders = fn () => DB::table('orders')->where('user_id', $other->id)->orderBy('id')->pluck('id')->all();

if ($action === 'setup') {
    // Không tạo thêm shop, tài khoản, địa chỉ hay SKU. Kiểm tra đúng dữ liệu gốc trước khi ghi.
    ensureSeed(!$orders()->exists() && !$items()->exists(), 'khach3 must start with an empty cart and no orders.');
    $address = $addresses()->sole();
    $seller = DB::table('users')->where('email', 'seller1@shopmee.vn')->sole();
    $out = [
        'uid' => $uid, 'email' => $buyer->email, 'other' => $other->email, 'seller' => $seller->email,
        'otherOrders' => $otherOrders(), 'cart' => $cartId, 'address' => $address->id,
        'addressData' => (array) $address, 'rows' => [], 'variants' => [],
    ];
    ensureSeed(count($out['otherOrders']) === 2 && $address->is_default, 'unexpected order history or address.');
    foreach (['A', 'B'] as $key) {
        $expected = $input['catalog'][$key];
        $variant = DB::table('product_variants')->where('sku', $expected['sku'])->sole();
        $product = DB::table('products')->find($variant->product_id);
        $owner = DB::table('shops')->where('id', $product->shop_id)->value('owner_id');
        ensureSeed($owner === $seller->id && $product->status === 'active', 'wrong seller or product status.');
        ensureSeed($variant->stock_quantity === $expected['stock'] && (float) $variant->price === (float) $expected['price'],
            'unexpected stock or price for '.$variant->sku);
        $out['variants'][$key] = $variant->id;
        $out['products'][$key] = $product->id;
        $out['names'][$key] = $product->name;
        $out['stock'][$key] = $variant->stock_quantity;
    }
    DB::transaction(function () use ($input, $cartId, &$out) {
        foreach ($out['variants'] as $key => $id) {
            $qty = $input[$key] ?? 0;
            if ($qty > 0) {
                $out['rows'][$key] = DB::table('cart_items')->insertGetId([
                    'cart_id' => $cartId, 'product_variant_id' => $id, 'quantity' => $qty,
                ]);
            }
        }
    });
} else {
    ensureSeed($input['uid'] === $uid && $input['cart'] === $cartId, 'database identity changed.');
    ensureSeed($addresses()->where('id', $input['address'])->exists(), 'missing seed address.');
    if ($action === 'read') {
        $cart = $stock = [];
        foreach ($input['variants'] as $key => $id) {
            $stock[$key] = DB::table('product_variants')->where('id', $id)->value('stock_quantity');
            $cart[$key] = $items()->where('product_variant_id', $id)->pluck('quantity')->all();
        }
        $saved = $orders()->orderBy('id')->get(['id','status','payment_status','payment_method','total_amount','user_address_id']);
        foreach ($saved as $order) {
            $order->items = DB::table('order_items')->where('order_id', $order->id)
                ->get(['product_variant_id','quantity','unit_price']);
        }
        $out = [
            'cart' => $cart, 'cartLines' => $items()->count(), 'stock' => $stock, 'orders' => $saved,
            'otherOrders' => $otherOrders(),
            'baseAddressIntact' => (array) $addresses()->where('id', $input['address'])->first() === $input['addressData'],
            'newAddresses' => $addresses()->where('id', '<>', $input['address'])->get(['receiver_phone','specific_address']),
        ];
    } elseif ($action === 'restore') {
        // khach3 chưa có đơn hay dòng giỏ trước ca. Giữ nguyên 7 đơn và 4 địa chỉ gốc.
        DB::transaction(function () use ($input, $orders, $items, $addresses) {
            $ids = $orders()->pluck('id');
            if ($ids->isNotEmpty()) {
                DB::table('order_items')->whereIn('order_id', $ids)->delete();
                $orders()->whereIn('id', $ids)->delete();
            }
            $items()->whereIn('product_variant_id', $input['variants'])->delete();
            $addresses()->where('id', '<>', $input['address'])->delete();
            foreach ($input['variants'] as $key => $id) {
                DB::table('product_variants')->where('id', $id)->where('stock_quantity', '<>', $input['stock'][$key])
                    ->update(['stock_quantity' => $input['stock'][$key]]);
            }
        });
        $out = ['restored' => true];
    } else {
        throw new RuntimeException('Use setup, read or restore.');
    }
}
echo json_encode($out, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
