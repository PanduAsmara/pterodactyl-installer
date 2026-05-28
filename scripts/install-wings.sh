#!/bin/bash
# ============================================================
# PTERODACTYL WINGS INSTALLER
# Project by PanduAsmara
# ============================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${BLUE}[→] $1${NC}"; }
ok()  { echo -e "${GREEN}[✓] $1${NC}"; }

log "Menginstall Docker..."
curl -sSL https://get.docker.com/ | CHANNEL=stable bash &>/dev/null
systemctl start docker && systemctl enable docker
ok "Docker terinstall"

log "Mendownload Wings..."
mkdir -p /etc/pterodactyl
curl -L -o /usr/local/bin/wings \
    "https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_amd64"
chmod u+x /usr/local/bin/wings
ok "Wings didownload"

log "Membuat Wings service..."
cat > /etc/systemd/system/wings.service << 'EOF'
[Unit]
Description=Pterodactyl Wings Daemon
After=docker.service
Requires=docker.service
PartOf=docker.service
[Service]
User=root
WorkingDirectory=/etc/pterodactyl
LimitNOFILE=4096
PIDFile=/var/run/wings/daemon.pid
ExecStart=/usr/local/bin/wings
Restart=on-failure
StartLimitInterval=180
StartLimitBurst=30
RestartSec=5s
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload && systemctl enable wings
ok "Wings service dibuat"

log "Mengkonfigurasi firewall..."
ufw --force enable &>/dev/null
for port in 22 80 443 8080 2022; do ufw allow ${port}/tcp &>/dev/null; done
ufw allow 25565:25600/tcp &>/dev/null
ufw allow 25565:25600/udp &>/dev/null
ok "Firewall dikonfigurasi"

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║           ✅ WINGS BERHASIL DIINSTALL!                   ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Langkah selanjutnya:                                    ║${NC}"
echo -e "${GREEN}║  1. Buka Panel → Admin → Nodes → Create Node             ║${NC}"
echo -e "${GREEN}║  2. Copy config ke /etc/pterodactyl/config.yml           ║${NC}"
echo -e "${GREEN}║  3. Jalankan: systemctl start wings                      ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
