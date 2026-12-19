<?php

namespace Database\Seeders;

use App\Enums\OrderStatus;
use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use App\Enums\Purpose;
use App\Enums\ShopStatus;
use App\Enums\UserRole;
use App\Enums\UserStatus;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class FullTestDataSeeder extends Seeder
{
    private function pickEnum(string $enumClass, array $preferred, int $fallbackIndex = 0): string
    {
        $cases = $enumClass::cases();
        foreach ($preferred as $name) {
            foreach ($cases as $case) {
                if (strcasecmp($case->name, $name) === 0 || strcasecmp((string) $case->value, $name) === 0) {
                    return (string) $case->value;
                }
            }
        }
        return (string) $cases[min($fallbackIndex, count($cases) - 1)]->value;
    }

    public function run(): void
    {
        $now = now();
        $pass = Hash::make('12345678');

        $roleAdmin    = $this->pickEnum(UserRole::class, ['Admin'], 0);
        $roleSeller   = $this->pickEnum(UserRole::class, ['Seller', 'Vendor', 'ShopOwner', 'Merchant'], 1);
        $roleCustomer = $this->pickEnum(UserRole::class, ['Customer', 'User', 'Buyer', 'Client'], count(UserRole::cases()) - 1);
        $userActive   = $this->pickEnum(UserStatus::class, ['Active', 'Verified'], 0);

        $shopActive   = $this->pickEnum(ShopStatus::class, ['Active', 'Approved'], 0);
        $shopPending  = $this->pickEnum(ShopStatus::class, ['Pending'], 0);

        $productActive = enum_exists(\App\Enums\ProductStatus::class)
            ? $this->pickEnum(\App\Enums\ProductStatus::class, ['Active', 'Approved', 'Published'], 0)
            : 'active';

        $payCod       = $this->pickEnum(PaymentMethod::class, ['COD', 'Cod', 'CashOnDelivery', 'Cash'], 0);
        $payPending   = $this->pickEnum(PaymentStatus::class, ['Pending', 'Unpaid'], 0);
        $payPaid      = $this->pickEnum(PaymentStatus::class, ['Paid', 'Completed', 'Success'], count(PaymentStatus::cases()) - 1);
        $otpPurpose   = $this->pickEnum(Purpose::class, ['Register', 'VerifyEmail', 'Login', 'ResetPassword'], 0);

        // 1. USERS (6 tài khoản: 1 Admin, 2 Seller, 3 Customer)
        $usersData = [
            ['email' => 'admin@admin.com',    'name' => 'Administrator',    'phone' => '0987654321', 'role' => $roleAdmin],
            ['email' => 'seller1@shopmee.vn', 'name' => 'Nguyễn Minh Khôi', 'phone' => '0901111111', 'role' => $roleSeller],
            ['email' => 'seller2@shopmee.vn', 'name' => 'Phạm Thu Hà',      'phone' => '0902222222', 'role' => $roleSeller],
            ['email' => 'khach1@shopmee.vn',  'name' => 'Nguyễn Văn An',    'phone' => '0911111111', 'role' => $roleCustomer],
            ['email' => 'khach2@shopmee.vn',  'name' => 'Trần Thị Bình',    'phone' => '0922222222', 'role' => $roleCustomer],
            ['email' => 'khach3@shopmee.vn',  'name' => 'Lê Minh Châu',     'phone' => '0933333333', 'role' => $roleCustomer],
        ];

        $userIds = [];
        foreach ($usersData as $u) {
            $existing = DB::table('users')->where('email', $u['email'])->first();
            if ($existing) {
                $userIds[$u['email']] = $existing->id;
            } else {
                $id = (string) Str::uuid();
                DB::table('users')->insert([
                    'id'         => $id,
                    'name'       => $u['name'],
                    'email'      => $u['email'],
                    'password'   => $pass,
                    'phone'      => $u['phone'],
                    'role'       => $u['role'],
                    'status'     => $userActive,
                    'created_at' => $now,
                    'updated_at' => $now,
                ]);
                $userIds[$u['email']] = $id;
            }
        }

        // 2. SHOPS (3 cửa hàng)
        $shopTechId = DB::table('shops')->insertGetId([
            'owner_id'    => $userIds['seller1@shopmee.vn'],
            'name'        => 'ShopMee Tech Official',
            'description' => 'Chuyên điện thoại, laptop và phụ kiện công nghệ chính hãng.',
            'logo_url'    => 'products/sp1.jpg',
            'status'      => $shopActive,
            'created_at'  => $now,
            'updated_at'  => $now,
        ]);

        $shopFashionId = DB::table('shops')->insertGetId([
            'owner_id'    => $userIds['seller2@shopmee.vn'],
            'name'        => 'ShopMee Fashion Store',
            'description' => 'Thời trang nam nữ trẻ trung, năng động cho sinh viên.',
            'logo_url'    => 'products/sp7.jpg',
            'status'      => $shopActive,
            'created_at'  => $now,
            'updated_at'  => $now,
        ]);

        DB::table('shops')->insert([
            'owner_id'    => $userIds['seller2@shopmee.vn'],
            'name'        => 'ShopMee Gia Dụng Mới',
            'description' => 'Cửa hàng gia dụng thông minh đang chờ duyệt.',
            'logo_url'    => 'products/sp11.jpg',
            'status'      => $shopPending,
            'created_at'  => $now,
            'updated_at'  => $now,
        ]);

        // 3. CATEGORIES (5 danh mục)
        $catNames = [
            'cat_phone'   => 'Điện thoại & Phụ kiện',
            'cat_laptop'  => 'Laptop & Văn phòng',
            'cat_men'     => 'Thời trang Nam',
            'cat_women'   => 'Thời trang Nữ',
            'cat_home'    => 'Đồ gia dụng thông minh',
        ];
        $catIds = [];
        foreach ($catNames as $key => $name) {
            $catIds[$key] = DB::table('categories')->insertGetId([
                'name'       => $name,
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }

        // 4. PRODUCTS (12 sản phẩm) + 5. PRODUCT_VARIANTS (18 biến thể đủ biên tồn kho) + 6. PRODUCT_IMAGES
        $catalog = [
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_phone'],
                'name' => 'Tai nghe Bluetooth ShopMee Pro',
                'desc' => 'Chống ồn chủ động ANC, pin 30 giờ, sạc nhanh Type-C.',
                'variants' => [
                    ['sku' => 'TN-PRO-DEN',   'name' => 'Màu Đen',   'price' => 590000,  'stock' => 50],
                    ['sku' => 'TN-PRO-TRANG', 'name' => 'Màu Trắng', 'price' => 590000,  'stock' => 5],   // Biên tồn kho thấp (5)
                ],
            ],
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_phone'],
                'name' => 'Cáp sạc nhanh Type-C 100W 2m',
                'desc' => 'Dây bọc dù siêu bền, hỗ trợ sạc nhanh PD 100W.',
                'variants' => [
                    ['sku' => 'CAP-100W-2M', 'name' => 'Đen 2m', 'price' => 120000, 'stock' => 120],     // Biên tồn kho > 99 (test giới hạn mua 99)
                ],
            ],
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_phone'],
                'name' => 'Sạc dự phòng 20000mAh Slim',
                'desc' => 'Dung lượng lớn 20000mAh, hiển thị LED phần trăm pin.',
                'variants' => [
                    ['sku' => 'SDP-20K-XAM', 'name' => 'Xám Bạc', 'price' => 450000, 'stock' => 0],      // Biên hết hàng (stock = 0)
                    ['sku' => 'SDP-20K-DEN', 'name' => 'Đen Nhám', 'price' => 450000, 'stock' => 1],     // Biên tồn kho = 1
                ],
            ],
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_laptop'],
                'name' => 'Bàn phím cơ không dây 75%',
                'desc' => 'Switch êm ái, hỗ trợ 3 chế độ kết nối Bluetooth/2.4G/USB.',
                'variants' => [
                    ['sku' => 'BP-75-RED',   'name' => 'Red Switch',   'price' => 1250000, 'stock' => 30],
                    ['sku' => 'BP-75-BROWN', 'name' => 'Brown Switch', 'price' => 1290000, 'stock' => 15],
                ],
            ],
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_laptop'],
                'name' => 'Chuột công thái học Silent',
                'desc' => 'Nhấn không tiếng ồn, DPI điều chỉnh 800-3200.',
                'variants' => [
                    ['sku' => 'CHUOT-SIL-DEN', 'name' => 'Đen', 'price' => 320000, 'stock' => 99],       // Biên tồn kho đúng 99
                ],
            ],
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_laptop'],
                'name' => 'Giá đỡ Laptop hợp kim nhôm',
                'desc' => 'Gấp gọn tiện lợi, 6 nấc điều chỉnh độ cao chống mỏi cổ.',
                'variants' => [
                    ['sku' => 'GD-NHOM-BAC', 'name' => 'Màu Bạc', 'price' => 185000, 'stock' => 40],
                ],
            ],
            [
                'shop' => $shopFashionId, 'cat' => $catIds['cat_men'],
                'name' => 'Áo thun Cotton Basic Nam',
                'desc' => 'Chất liệu 100% cotton thoáng mát, co giãn 4 chiều.',
                'variants' => [
                    ['sku' => 'AT-NAM-M', 'name' => 'Size M - Trắng', 'price' => 150000, 'stock' => 60],
                    ['sku' => 'AT-NAM-L', 'name' => 'Size L - Đen',   'price' => 150000, 'stock' => 45],
                ],
            ],
            [
                'shop' => $shopFashionId, 'cat' => $catIds['cat_men'],
                'name' => 'Quần Jean Slimfit Nam',
                'desc' => 'Form dáng gọn gàng, vải denim ít phai màu.',
                'variants' => [
                    ['sku' => 'QJ-NAM-30', 'name' => 'Size 30 - Xanh đậm', 'price' => 420000, 'stock' => 25],
                ],
            ],
            [
                'shop' => $shopFashionId, 'cat' => $catIds['cat_women'],
                'name' => 'Áo sơ mi Linen Nữ công sở',
                'desc' => 'Chất vải linen mềm mại, thấm hút mồ hôi tốt.',
                'variants' => [
                    ['sku' => 'SM-NU-S', 'name' => 'Size S - Kem',  'price' => 280000, 'stock' => 35],
                    ['sku' => 'SM-NU-M', 'name' => 'Size M - Xanh', 'price' => 280000, 'stock' => 20],
                ],
            ],
            [
                'shop' => $shopFashionId, 'cat' => $catIds['cat_women'],
                'name' => 'Túi Tote Canvas in chữ',
                'desc' => 'Đựng vừa laptop 15.6 inch, có khóa kéo chắc chắn.',
                'variants' => [
                    ['sku' => 'TOTE-KEM', 'name' => 'Màu Kem', 'price' => 110000, 'stock' => 80],
                ],
            ],
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_home'],
                'name' => 'Bình giữ nhiệt Inox 304 500ml',
                'desc' => 'Giữ nóng 8 giờ, giữ lạnh 12 giờ, nắp chống rò rỉ.',
                'variants' => [
                    ['sku' => 'BGN-500-XANH', 'name' => 'Xanh Navy', 'price' => 210000, 'stock' => 40],
                    ['sku' => 'BGN-500-HONG', 'name' => 'Hồng Pastel', 'price' => 210000, 'stock' => 12],
                ],
            ],
            [
                'shop' => $shopTechId, 'cat' => $catIds['cat_home'],
                'name' => 'Đèn bàn học chống cận LED',
                'desc' => '3 chế độ ánh sáng, điều chỉnh cảm ứng, tiết kiệm điện.',
                'variants' => [
                    ['sku' => 'DEN-LED-TRANG', 'name' => 'Trắng 10W', 'price' => 260000, 'stock' => 18],
                ],
            ],
        ];

        $productIds = [];
        $variantMap = []; // sku => ['id', 'product_id', 'price', 'name']

        foreach ($catalog as $idx => $item) {
            $pid = DB::table('products')->insertGetId([
                'shop_id'     => $item['shop'],
                'category_id' => $item['cat'],
                'name'        => $item['name'],
                'description' => $item['desc'],
                'status'      => $productActive,
                'admin_note'  => 'Đã kiểm duyệt cho bộ dữ liệu kiểm thử',
                'created_at'  => $now,
                'updated_at'  => $now,
            ]);
            $productIds[] = $pid;

            DB::table('product_images')->insert([
             'product_id' => $pid,
             'image'      => 'products/sp' . ($idx + 1) . '.jpg',
             'created_at' => $now,
             'updated_at' => $now,
            ]);

            foreach ($item['variants'] as $v) {
                $vid = DB::table('product_variants')->insertGetId([
                    'product_id'     => $pid,
                    'sku'            => $v['sku'],
                    'variant_name'   => $v['name'],
                    'price'          => $v['price'],
                    'stock_quantity' => $v['stock'],
                    'created_at'     => $now,
                    'updated_at'     => $now,
                ]);
                $variantMap[$v['sku']] = [
                    'id'         => $vid,
                    'product_id' => $pid,
                    'price'      => $v['price'],
                    'name'       => $v['name'],
                ];
            }
        }

        // 7. USER_ADDRESSES (4 địa chỉ)
        $addrAn1 = DB::table('user_addresses')->insertGetId([
            'user_id'          => $userIds['khach1@shopmee.vn'],
            'receiver_name'    => 'Nguyễn Văn An',
            'receiver_phone'   => '0911111111',
            'province'         => 'TP. Hồ Chí Minh',
            'district'         => 'Quận 5',
            'ward'             => 'Phường 4',
            'specific_address' => '280 An Dương Vương',
            'is_default'       => true,
            'created_at'       => $now,
            'updated_at'       => $now,
        ]);

        DB::table('user_addresses')->insert([
            'user_id'          => $userIds['khach1@shopmee.vn'],
            'receiver_name'    => 'Nguyễn Văn An (Công ty)',
            'receiver_phone'   => '0911111112',
            'province'         => 'TP. Hồ Chí Minh',
            'district'         => 'Quận 1',
            'ward'             => 'Phường Bến Nghé',
            'specific_address' => '15 Lê Lợi',
            'is_default'       => false,
            'created_at'       => $now,
            'updated_at'       => $now,
        ]);

        $addrBinh = DB::table('user_addresses')->insertGetId([
            'user_id'          => $userIds['khach2@shopmee.vn'],
            'receiver_name'    => 'Trần Thị Bình',
            'receiver_phone'   => '0922222222',
            'province'         => 'TP. Hồ Chí Minh',
            'district'         => 'Quận Bình Thạnh',
            'ward'             => 'Phường 25',
            'specific_address' => '72 Điện Biên Phủ',
            'is_default'       => true,
            'created_at'       => $now,
            'updated_at'       => $now,
        ]);

        DB::table('user_addresses')->insert([
            'user_id'          => $userIds['khach3@shopmee.vn'],
            'receiver_name'    => 'Lê Minh Châu',
            'receiver_phone'   => '0933333333',
            'province'         => 'TP. Hồ Chí Minh',
            'district'         => 'TP. Thủ Đức',
            'ward'             => 'Phường Linh Trung',
            'specific_address' => '100 Võ Văn Ngân',
            'is_default'       => true,
            'created_at'       => $now,
            'updated_at'       => $now,
        ]);

        // 8. CARTS & 9. CART_ITEMS
        $cartAnId = DB::table('carts')->insertGetId([
            'user_id'    => $userIds['khach1@shopmee.vn'],
            'created_at' => $now,
            'updated_at' => $now,
        ]);
        DB::table('cart_items')->insert([
            ['cart_id' => $cartAnId, 'product_variant_id' => $variantMap['TN-PRO-DEN']['id'], 'description' => 'Giao giờ hành chính', 'quantity' => 2],
            ['cart_id' => $cartAnId, 'product_variant_id' => $variantMap['AT-NAM-M']['id'],   'description' => null,                  'quantity' => 1],
        ]);

        $cartBinhId = DB::table('carts')->insertGetId([
            'user_id'    => $userIds['khach2@shopmee.vn'],
            'created_at' => $now,
            'updated_at' => $now,
        ]);
        DB::table('cart_items')->insert([
            ['cart_id' => $cartBinhId, 'product_variant_id' => $variantMap['SM-NU-S']['id'], 'description' => null, 'quantity' => 1],
        ]);

        // Giỏ hàng rỗng cho khach3 (dùng test đặt hàng giỏ rỗng)
        DB::table('carts')->insert([
            'user_id'    => $userIds['khach3@shopmee.vn'],
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        // 10. ORDERS & 11. ORDER_ITEMS (tạo đủ mỗi trạng thái trong OrderStatus)
        $orderSamples = [
            ['sku' => 'TN-PRO-DEN',  'qty' => 1, 'user' => 'khach1@shopmee.vn', 'addr' => $addrAn1],
            ['sku' => 'BP-75-RED',   'qty' => 1, 'user' => 'khach1@shopmee.vn', 'addr' => $addrAn1],
            ['sku' => 'AT-NAM-M',    'qty' => 2, 'user' => 'khach1@shopmee.vn', 'addr' => $addrAn1],
            ['sku' => 'BGN-500-XANH','qty' => 1, 'user' => 'khach2@shopmee.vn', 'addr' => $addrBinh],
            ['sku' => 'TOTE-KEM',    'qty' => 3, 'user' => 'khach2@shopmee.vn', 'addr' => $addrBinh],
        ];

        $createdOrders = [];
        foreach (OrderStatus::cases() as $i => $statusCase) {
            $sample = $orderSamples[$i % count($orderSamples)];
            $v      = $variantMap[$sample['sku']];
            $total  = $v['price'] * $sample['qty'];
            $isDone = stripos($statusCase->name, 'deliver') !== false || stripos($statusCase->name, 'complet') !== false;

            $orderId = DB::table('orders')->insertGetId([
                'user_id'         => $userIds[$sample['user']],
                'user_address_id' => $sample['addr'],
                'total_amount'    => $total,
                'description'     => 'Đơn hàng mẫu trạng thái ' . $statusCase->value,
                'status'          => $statusCase->value,
                'payment_status'  => $isDone ? $payPaid : $payPending,
                'payment_method'  => $payCod,
                'created_at'      => $now->copy()->subDays(5 - $i),
                'updated_at'      => $now,
            ]);

            DB::table('order_items')->insert([
                'order_id'           => $orderId,
                'product_variant_id' => $v['id'],
                'description'        => $v['name'],
                'quantity'           => $sample['qty'],
                'unit_price'         => $v['price'],
            ]);

            $createdOrders[] = [
                'order_id'     => $orderId,
                'user_id'      => $userIds[$sample['user']],
                'product_id'   => $v['product_id'],
                'variant_name' => $v['name'],
            ];
        }

        // 12. PRODUCT_REVIEWS (4 đánh giá mẫu)
        $comments = [
            'Sản phẩm đẹp, đóng gói cẩn thận, giao hàng rất nhanh!',
            'Đúng mô tả, chất lượng ổn trong tầm giá.',
            'Hài lòng, sẽ ủng hộ shop lần sau.',
            'Chất lượng tốt, nhân viên tư vấn nhiệt tình.',
        ];
        foreach (array_slice($createdOrders, 0, 4) as $i => $ord) {
            DB::table('product_reviews')->insert([
                'user_id'      => $ord['user_id'],
                'order_id'     => $ord['order_id'],
                'product_id'   => $ord['product_id'],
                'variant_name' => $ord['variant_name'],
                'rating'       => ($i % 2 === 0) ? 5 : 4,
                'comment'      => $comments[$i],
                'image'        => null,
                'created_at'   => $now,
                'updated_at'   => $now,
            ]);
        }

        // 13. OTP_VERIFICATIONS (2 bản ghi mẫu: 1 còn hạn, 1 đã dùng)
        DB::table('otp_verifications')->insert([
            [
                'user_id'       => $userIds['khach1@shopmee.vn'],
                'code_hash'     => hash('sha256', '123456'),
                'purpose'       => $otpPurpose,
                'created_at'    => $now,
                'expires_at'    => $now->copy()->addMinutes(15),
                'used_at'       => null,
                'attempt_count' => 0,
            ],
            [
                'user_id'       => $userIds['khach2@shopmee.vn'],
                'code_hash'     => hash('sha256', '654321'),
                'purpose'       => $otpPurpose,
                'created_at'    => $now->copy()->subHour(),
                'expires_at'    => $now->copy()->subMinutes(45),
                'used_at'       => $now->copy()->subMinutes(50),
                'attempt_count' => 1,
            ],
        ]);
    }
}