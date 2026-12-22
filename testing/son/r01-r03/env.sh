# Dùng: source testing/son/r01-r03/env.sh (ở mọi cửa sổ, trước khi chạy lệnh PHP hoặc Node)
export APP_ENV=testing APP_DEBUG=false APP_URL=http://localhost:8080
export DB_CONNECTION=mysql DB_HOST=127.0.0.1 DB_PORT=13307 DB_DATABASE=shopmee_son_tc1 DB_USERNAME=root DB_PASSWORD= DB_URL=
export SESSION_DRIVER=array CACHE_STORE=array QUEUE_CONNECTION=sync BCRYPT_ROUNDS=4
export MAIL_MAILER=log LOG_CHANNEL=single # mã OTP nằm trong Shopmee/storage/logs/laravel.log
