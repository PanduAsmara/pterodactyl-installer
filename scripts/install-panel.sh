#!/bin/bash
# ============================================================
# PTERODACTYL PANEL INSTALLER - Panel Script
# Project by PanduAsmara
# ============================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

PANEL_DOMAIN=${1:-"localhost"}
ADMIN_EMAIL=${2:-"admin@example.com"}
ADMIN_USER=${3:-"admin"}
ADMIN_PASS=${4:-"password"}
ADMIN_NAME=${5:-"Admin"}

log() { echo -e "${BLUE}[→] $1${NC}"; }
ok()  { echo -e "${GREEN}[✓] $1${NC}"; }
err() { echo -e "${RED}[✗] $1${NC}"; exit 1; }
warn(){ echo -e "${YELLOW}[⚠] $1${NC}"; }

log "Menginstall PHP 8.1..."
add-apt-repository -y ppa:ondrej/php &>/dev/null 2>&1 || true
apt-get update -y &>/dev/null
apt-get install -y php8.1 php8.1-{cli,gd,mysql,pdo,mbstring,tokenizer,bcmath,xml,fpm,curl,zip} &>/dev/null
ok "PHP 8.1 terinstall"

log "Menginstall MySQL..."
apt-get install -y mysql-server &>/dev/null
systemctl start mysql && systemctl enable mysql
DB_PASS=$(openssl rand -base64 16)
mysql -e "CREATE DATABASE IF NOT EXISTS pterodactyl;"
mysql -e "CREATE USER IF NOT EXISTS 'pterodactyl'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON pterodactyl.* TO 'pterodactyl'@'127.0.0.1' WITH GRANT OPTION;"
mysql -e "FLUSH PRIVILEGES;"
ok "MySQL terinstall"

log "Menginstall Nginx & Redis..."
apt-get install -y nginx redis-server &>/dev/null
systemctl start nginx redis-server
systemctl enable nginx redis-server
ok "Nginx & Redis terinstall"

log "Menginstall Composer..."
curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer &>/dev/null
ok "Composer terinstall"

log "Mendownload Pterodactyl Panel..."
mkdir -p /var/www/pterodactyl && cd /var/www/pterodactyl
curl -Lo panel.tar.gz https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz
tar -xzvf panel.tar.gz &>/dev/null
chmod -R 755 storage/* bootstrap/cache/
ok "Panel didownload"

log "Mengkonfigurasi Panel..."
composer install --no-dev --optimize-autoloader --no-interaction &>/dev/null
cp .env.example .env
php artisan key:generate --force &>/dev/null

php artisan p:environment:setup \
    --author="${ADMIN_EMAIL}" \
    --url="http://${PANEL_DOMAIN}" \
    --timezone="Asia/Jakarta" \
    --cache=redis --session=redis --queue=redis \
    --redis-host=127.0.0.1 --redis-pass=null --redis-port=6379 \
    --no-interaction &>/dev/null || warn "Environment setup partial"

php artisan p:environment:database \
    --host=127.0.0.1 --port=3306 \
    --database=pterodactyl --username=pterodactyl \
    --password="${DB_PASS}" --no-interaction &>/dev/null || warn "DB setup partial"

php artisan migrate --seed --force &>/dev/null

php artisan p:user:make \
    --email="${ADMIN_EMAIL}" --username="${ADMIN_USER}" \
    --name-first="${ADMIN_NAME}" --name-last="Admin" \
    --password="${ADMIN_PASS}" --admin=1 \
    --no-interaction &>/dev/null || warn "User creation partial"

chown -R www-data:www-data /var/www/pterodactyl/*
ok "Panel dikonfigurasi"

log "Mengkonfigurasi Nginx..."
cat > /etc/nginx/sites-available/pterodactyl.conf << NGINXEOF
server {
    listen 80;
    server_name ${PANEL_DOMAIN};
    root /var/www/pterodactyl/public;
    index index.php;
    client_max_body_size 100m;
    client_body_timeout 120s;
    sendfile off;
    location / { try_files \$uri \$uri/ /index.php?\$query_string; }
    location ~ \.php\$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)\$;
        fastcgi_pass unix:/run/php/php8.1-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        fastcgi_param HTTP_PROXY "";
        fastcgi_buffer_size 16k;
        fastcgi_buffers 4 16k;
        fastcgi_connect_timeout 300;
        fastcgi_send_timeout 300;
        fastcgi_read_timeout 300;
    }
    location ~ /\.ht { deny all; }
}
NGINXEOF
ln -sf /etc/nginx/sites-available/pterodactyl.conf /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx
ok "Nginx dikonfigurasi"

log "Mengsetup Queue Worker..."
cat > /etc/systemd/system/pteroq.service << 'SVCEOF'
[Unit]
Description=Pterodactyl Queue Worker
After=redis-server.service
[Service]
User=www-data
Group=www-data
Restart=always
ExecStart=/usr/bin/php /var/www/pterodactyl/artisan queue:work --queue=high,standard,low --sleep=3 --tries=3
StartLimitInterval=180
StartLimitBurst=30
RestartSec=5s
[Install]
WantedBy=multi-user.target
SVCEOF
systemctl daemon-reload && systemctl enable pteroq && systemctl start pteroq
ok "Queue Worker aktif"

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║           ✅ PANEL BERHASIL DIINSTALL!                   ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  URL      : http://${PANEL_DOMAIN}${NC}"
echo -e "${GREEN}║  Username : ${ADMIN_USER}${NC}"
echo -e "${GREEN}║  DB Pass  : ${DB_PASS}${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
