<?php

// Hỗ trợ kiểm thử R01–R03. Chỉ đọc/ghi tài khoản có email dạng son.*@shopmee.vn, chạy tuần tự.
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

if (PHP_SAPI !== 'cli' || getenv('APP_ENV') !== 'testing' ||
    !preg_match('/^shopmee_(son|long)_tc_?[a-z0-9_]+$/D', (string) getenv('DB_DATABASE'))) {
    fwrite(STDERR, "Can APP_ENV=testing va database thu shopmee_son_tc* hoac shopmee_long_tc_*.\n");
    exit(1);
}
$root = dirname(__DIR__, 3).'/Shopmee';
require $root.'/vendor/autoload.php';
$app = require $root.'/bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();
if (DB::selectOne('SELECT DATABASE() AS db')->db !== getenv('DB_DATABASE')) {
    throw new RuntimeException('Unexpected database.');
}

[$action, $email, $value] = array_pad(array_slice($argv, 1), 3, null);
$own = fn () => DB::table('users')->where('email', 'like', 'son.%@shopmee.vn');
$mine = function () use ($own, $email) {
    return $own()->where('email', $email)->sole();
};

switch ($action) {
    case 'cleanup': // xóa tài khoản do bộ kiểm thử tạo, không đụng dữ liệu của FullTestDataSeeder
        $ids = $own()->pluck('id')->all();
        DB::table('personal_access_tokens')->whereIn('tokenable_id', $ids)->delete();
        DB::table('otp_verifications')->whereIn('user_id', $ids)->delete();
        $out = ['deleted' => $own()->delete()];
        break;
    case 'users': // tra cứu tài khoản theo email, MySQL so sánh không phân biệt hoa thường
        $out = DB::table('users')->where('email', $email)
            ->get(['id', 'name', 'email', 'role', 'status', 'password'])->all();
        break;
    case 'otp': // đặt mã OTP biết trước cho tài khoản vừa đăng ký
        $out = ['updated' => DB::table('otp_verifications')->where('user_id', $mine()->id)
            ->whereNull('used_at')->update(['code_hash' => Hash::make($value)])];
        break;
    case 'status':
        if (!in_array($value, ['active', 'pending', 'blocked'], true)) {
            throw new RuntimeException('Unknown status.');
        }
        $out = ['updated' => DB::table('users')->where('id', $mine()->id)->update(['status' => $value])];
        break;
    case 'order':
        $out = ['status' => DB::table('orders')->where('id', (int) $email)->value('status')];
        break;
    default:
        throw new RuntimeException('Unknown action.');
}
echo json_encode($out, JSON_UNESCAPED_UNICODE);
