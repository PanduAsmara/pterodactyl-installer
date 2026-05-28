#!/bin/bash
set -e

LOG_FILE="/var/log/pterodactyl-installer.log"
exec > >(tee -a $LOG_FILE) 2>&1

echo "[INFO] Installing Pterodactyl Panel..."

apt update -y
apt install -y software-properties-common curl apt-transport-https ca-certificates gnupg nginx mariadb-server redis-server unzip tar git

add-apt-repository ppa:ondrej/php -y || true
apt update -y

apt install -y php8.1 php8.1-cli php8.1-gd php8.1-mysql php8.1-pdo php8.1-mbstring php8.1-tokenizer php8.1-bcmath php8.1-xml php8.1-fpm php8.1-curl php8.1-zip

curl -sS https://getcomposer.org/installer | php
mv composer.phar /usr/local/bin/composer

mkdir -p /var/www/pterodactyl
cd /var/www/pterodactyl

curl -Lo panel.tar.gz https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz
tar -xzvf panel.tar.gz
chmod -R 755 storage/* bootstrap/cache/

cp .env.example .env

composer install --no-dev --optimize-autoloader

php artisan key:generate --force

read -p "Database Name: " DB_NAME
read -p "Database User: " DB_USER
read -s -p "Database Password: " DB_PASS
echo

mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME};"
mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'127.0.0.1';"
mysql -e "FLUSH PRIVILEGES;"

php artisan p:environment:setup \
    --author="admin@example.com" \
    --url="http://127.0.0.1" \
    --timezone="Asia/Jakarta" \
    --cache="redis" \
    --session="redis" \
    --queue="redis" \
    --redis-host="127.0.0.1" \
    --redis-pass="" \
    --redis-port="6379"

php artisan p:environment:database \
    --host="127.0.0.1" \
    --port="3306" \
    --database="${DB_NAME}" \
    --username="${DB_USER}" \
    --password="${DB_PASS}"

php artisan migrate --seed --force

chown -R www-data:www-data /var/www/pterodactyl

cat > /etc/systemd/system/pteroq.service <<EOF
[Unit]
Description=Pterodactyl Queue Worker
After=redis-server.service

[Service]
User=www-data
Group=www-data
Restart=always
ExecStart=/usr/bin/php /var/www/pterodactyl/artisan queue:work --queue=high,standard,low --sleep=3 --tries=3

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/nginx/sites-available/pterodactyl.conf <<EOF
server {
    listen 80;
    server_name _;

    root /var/www/pterodactyl/public;
    index index.php;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.1-fpm.sock;
    }
}
EOF

ln -sf /etc/nginx/sites-available/pterodactyl.conf /etc/nginx/sites-enabled/pterodactyl.conf

nginx -t

systemctl enable nginx mariadb redis-server php8.1-fpm pteroq
systemctl restart nginx mariadb redis-server php8.1-fpm
systemctl daemon-reload
systemctl restart pteroq

echo "[SUCCESS] Panel installation completed."
