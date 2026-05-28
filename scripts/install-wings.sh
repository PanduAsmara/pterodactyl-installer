#!/bin/bash
set -e

echo "[INFO] Installing Wings..."

apt update -y
apt install -y curl tar unzip docker.io

systemctl enable docker
systemctl start docker

mkdir -p /etc/pterodactyl

curl -L -o /usr/local/bin/wings https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_amd64
chmod u+x /usr/local/bin/wings

cat > /etc/systemd/system/wings.service <<EOF
[Unit]
Description=Pterodactyl Wings Daemon
After=docker.service
Requires=docker.service

[Service]
User=root
WorkingDirectory=/etc/pterodactyl
LimitNOFILE=4096
ExecStart=/usr/local/bin/wings
Restart=on-failure
StartLimitInterval=180
StartLimitBurst=30
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF

echo
echo "======================================="
echo "Paste node configuration from panel:"
echo "Admin -> Nodes -> Configuration"
echo "======================================="
echo

nano /etc/pterodactyl/config.yml

systemctl daemon-reload
systemctl enable wings
systemctl restart wings

echo "[SUCCESS] Wings installed."
