#!/bin/bash
# ============================================================
# PTERODACTYL NODE SETUP
# Project by PanduAsmara
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()  { echo -e "${BLUE}[→] $1${NC}"; }
ok()   { echo -e "${GREEN}[✓] $1${NC}"; }
warn() { echo -e "${YELLOW}[⚠] $1${NC}"; }

if [ ! -f "/usr/local/bin/wings" ]; then
    warn "Wings belum terinstall. Menginstall Wings..."
    bash "$(dirname "$0")/install-wings.sh"
fi

echo ""
log "Panduan setup Node:"
echo ""
echo "  1. Buka Panel Pterodactyl di browser"
echo "  2. Login sebagai admin"
echo "  3. Admin → Nodes → Create New Node"
echo "  4. Isi:"
echo "     - Name: Nama node (contoh: Node-1)"
echo "     - FQDN: IP atau domain server"
echo "     - Communicate over SSL: No (jika pakai IP)"
echo "     - Total Memory & Disk: sesuai server"
echo "  5. Klik Create Node"
echo "  6. Tab Configuration → Copy config"
echo ""

read -p "$(echo -e ${YELLOW}Sudah punya config dari Panel? [y/N]: ${NC})" HAS_CONFIG

if [[ "$HAS_CONFIG" =~ ^[Yy]$ ]]; then
    mkdir -p /etc/pterodactyl
    echo -e "${BLUE}Paste config YAML (tekan Ctrl+D setelah selesai):${NC}"
    cat > /etc/pterodactyl/config.yml
    ok "Config disimpan ke /etc/pterodactyl/config.yml"
    systemctl restart wings && ok "Wings direstart"
else
    warn "Jalankan script ini lagi setelah mendapat config dari Panel"
fi

log "Mengkonfigurasi firewall untuk Minecraft..."
ufw --force enable &>/dev/null
for port in 22 80 443 8080 2022; do ufw allow ${port}/tcp &>/dev/null; done
ufw allow 25565:25600/tcp &>/dev/null
ufw allow 25565:25600/udp &>/dev/null
ok "Port Minecraft 25565-25600 dibuka"

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║           ✅ NODE BERHASIL DISETUP!                      ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Langkah selanjutnya:                                    ║${NC}"
echo -e "${GREEN}║  1. Panel → Nodes → [Node] → Allocation                  ║${NC}"
echo -e "${GREEN}║  2. Tambah port range: 25565-25600                       ║${NC}"
echo -e "${GREEN}║  3. Buat server Minecraft baru di Panel                  ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
