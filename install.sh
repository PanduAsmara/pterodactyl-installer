#!/bin/bash

if [[ "${BASH_SOURCE[0]}" == /dev/fd/* ]] || [[ "${BASH_SOURCE[0]}" == /proc/self/fd/* ]]; then
    TMP_DIR="/opt/pterodactyl-installer"

    rm -rf "$TMP_DIR"

    apt-get update -y >/dev/null 2>&1
    apt-get install -y git curl >/dev/null 2>&1

    git clone https://github.com/PanduAsmara/pterodactyl-installer "$TMP_DIR" >/dev/null 2>&1

    cd "$TMP_DIR" || exit 1

    chmod +x install.sh

    exec bash install.sh
fi

# ============================================================
# PTERODACTYL PANEL INSTALLER - Main Script
# Project by PanduAsmara
# Version: 1.0.0
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'
BOLD='\033[1m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_banner() {
    clear
    echo -e "${CYAN}"
    echo '  ██████╗ ████████╗███████╗██████╗  ██████╗ '
    echo '  ██╔══██╗╚══██╔══╝██╔════╝██╔══██╗██╔═══██╗'
    echo '  ██████╔╝   ██║   █████╗  ██████╔╝██║   ██║'
    echo '  ██╔═══╝    ██║   ██╔══╝  ██╔══██╗██║   ██║'
    echo '  ██║        ██║   ███████╗██║  ██║╚██████╔╝'
    echo '  ╚═╝        ╚═╝   ╚══════╝╚═╝  ╚═╝ ╚═════╝ '
    echo -e "${NC}"
    echo -e "${YELLOW}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║       🦕 PTERODACTYL PANEL INSTALLER v1.0.0              ║${NC}"
    echo -e "${YELLOW}║                by PanduAsmara                            ║${NC}"
    echo -e "${YELLOW}║         github.com/PanduAsmara/pterodactyl-installer      ║${NC}"
    echo -e "${YELLOW}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

check_root() {
    if [[ $EUID -ne 0 ]]; then
        echo -e "${RED}[✗] Script ini harus dijalankan sebagai root!${NC}"
        echo -e "${BLUE}[i] Gunakan: sudo bash install.sh${NC}"
        exit 1
    fi
}

check_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$NAME
        VER=$VERSION_ID
    else
        echo -e "${RED}[✗] OS tidak terdeteksi!${NC}"
        exit 1
    fi
    echo -e "${GREEN}[✓] OS: $OS $VER${NC}"
}

check_internet() {
    echo -e "${BLUE}[→] Memeriksa koneksi internet...${NC}"
    if ! curl -s --max-time 5 https://google.com &>/dev/null; then
        echo -e "${RED}[✗] Tidak ada koneksi internet!${NC}"
        exit 1
    fi
    echo -e "${GREEN}[✓] Koneksi internet OK${NC}"
}

install_deps() {
    echo -e "${BLUE}[→] Mengupdate sistem dan install dependencies...${NC}"
    apt-get update -y &>/dev/null
    apt-get install -y curl wget git unzip tar \
        software-properties-common apt-transport-https \
        ca-certificates gnupg lsb-release ufw \
        screen tmux net-tools &>/dev/null
    echo -e "${GREEN}[✓] Dependencies berhasil diinstall${NC}"
}

# ============================================================
# INSTALL PANEL
# ============================================================
install_panel() {
    print_banner
    echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   🎛️  INSTALL PTERODACTYL PANEL     ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
    echo ""

    read -p "$(echo -e ${YELLOW}Domain/IP Panel: ${NC})" PANEL_DOMAIN
    read -p "$(echo -e ${YELLOW}Email Admin: ${NC})" ADMIN_EMAIL
    read -p "$(echo -e ${YELLOW}Username Admin: ${NC})" ADMIN_USER
    read -s -p "$(echo -e ${YELLOW}Password Admin: ${NC})" ADMIN_PASS
    echo ""
    read -p "$(echo -e ${YELLOW}Nama Admin: ${NC})" ADMIN_NAME
    echo ""

    bash "${SCRIPT_DIR}/scripts/install-panel.sh" \
        "$PANEL_DOMAIN" "$ADMIN_EMAIL" "$ADMIN_USER" "$ADMIN_PASS" "$ADMIN_NAME"
}

# ============================================================
# INSTALL WINGS
# ============================================================
install_wings() {
    print_banner
    echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   🦅  INSTALL PTERODACTYL WINGS     ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
    echo ""
    bash "${SCRIPT_DIR}/scripts/install-wings.sh"
}

# ============================================================
# INSTALL FULL
# ============================================================
install_full() {
    print_banner
    echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   🚀  INSTALL PANEL + WINGS (FULL)  ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${YELLOW}[⚠] Pastikan server memiliki minimal 2GB RAM${NC}"
    read -p "$(echo -e ${YELLOW}Lanjutkan? [y/N]: ${NC})" CONFIRM
    [[ "$CONFIRM" =~ ^[Yy]$ ]] || return
    install_panel
    install_wings
}

# ============================================================
# SETUP NODE
# ============================================================
setup_node() {
    print_banner
    echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   🖥️  SETUP NODE MINECRAFT           ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
    echo ""
    bash "${SCRIPT_DIR}/scripts/install-node.sh"
}

# ============================================================
# MINECRAFT SERVER
# ============================================================
minecraft_server() {
    bash "${SCRIPT_DIR}/scripts/minecraft-setup.sh"
}

# ============================================================
# UPDATE PANEL
# ============================================================
update_panel() {
    print_banner
    echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   🔄  UPDATE PTERODACTYL PANEL      ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
    echo ""

    [ ! -d "/var/www/pterodactyl" ] && echo -e "${RED}[✗] Panel tidak ditemukan!${NC}" && return

    cd /var/www/pterodactyl
    php artisan down
    curl -Lo panel.tar.gz https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz
    tar -xzvf panel.tar.gz
    chmod -R 755 storage/* bootstrap/cache/
    composer install --no-dev --optimize-autoloader --no-interaction
    php artisan migrate --force
    php artisan view:clear && php artisan config:clear
    chown -R www-data:www-data /var/www/pterodactyl/*
    php artisan up
    systemctl restart pteroq
    echo -e "${GREEN}[✓] Panel berhasil diupdate!${NC}"
}

# ============================================================
# STATUS
# ============================================================
check_status() {
    print_banner
    echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   📊  STATUS PTERODACTYL             ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
    echo ""

    for svc in nginx php8.1-fpm mysql redis-server pteroq wings docker; do
        if systemctl is-active --quiet "$svc" 2>/dev/null; then
            echo -e "  ${GREEN}[✓]${NC} $svc: ${GREEN}Running${NC}"
        else
            echo -e "  ${RED}[✗]${NC} $svc: ${RED}Stopped${NC}"
        fi
    done

    echo ""
    echo -e "${BLUE}Resource Usage:${NC}"
    echo -e "  RAM : $(free -h | awk '/^Mem:/ {print $3"/"$2}')"
    echo -e "  Disk: $(df -h / | awk 'NR==2 {print $3"/"$2}')"
}

# ============================================================
# UNINSTALL
# ============================================================
uninstall() {
    print_banner
    echo -e "${RED}╔══════════════════════════════════════╗${NC}"
    echo -e "${RED}║   ⚠️  UNINSTALL PTERODACTYL          ║${NC}"
    echo -e "${RED}╚══════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${RED}[⚠] PERINGATAN: Semua data akan dihapus!${NC}"
    read -p "$(echo -e ${RED}Ketik HAPUS untuk konfirmasi: ${NC})" CONFIRM
    [ "$CONFIRM" != "HAPUS" ] && echo -e "${YELLOW}Dibatalkan.${NC}" && return

    systemctl stop pteroq wings nginx php8.1-fpm 2>/dev/null
    systemctl disable pteroq wings 2>/dev/null
    rm -rf /var/www/pterodactyl /etc/pterodactyl /usr/local/bin/wings
    rm -f /etc/nginx/sites-{available,enabled}/pterodactyl.conf
    rm -f /etc/systemd/system/{pteroq,wings}.service
    systemctl daemon-reload
    echo -e "${GREEN}[✓] Pterodactyl berhasil diuninstall${NC}"
}

# ============================================================
# MAIN MENU
# ============================================================
main_menu() {
    while true; do
        print_banner
        echo -e "${WHITE}${BOLD}Pilih opsi:${NC}"
        echo ""
        echo -e "  ${GREEN}[1]${NC} 🎛️  Install Pterodactyl Panel"
        echo -e "  ${GREEN}[2]${NC} 🦅  Install Wings (Daemon)"
        echo -e "  ${GREEN}[3]${NC} 🚀  Install Panel + Wings (Full)"
        echo -e "  ${GREEN}[4]${NC} 🖥️  Setup Node Minecraft"
        echo -e "  ${GREEN}[5]${NC} ⛏️  Buat Minecraft Server (Standalone)"
        echo -e "  ${GREEN}[6]${NC} 🔄  Update Panel"
        echo -e "  ${GREEN}[7]${NC} 📊  Cek Status"
        echo -e "  ${RED}[8]${NC} 🗑️  Uninstall"
        echo -e "  ${YELLOW}[0]${NC} 🚪  Keluar"
        echo ""
        echo -e "${YELLOW}╔══════════════════════════════════════╗${NC}"
        read -p "$(echo -e ${YELLOW}║ Pilihan [0-8]: ${NC})" CHOICE
        echo -e "${YELLOW}╚══════════════════════════════════════╝${NC}"
        echo ""

        case $CHOICE in
            1) install_panel ;;
            2) install_wings ;;
            3) install_full ;;
            4) setup_node ;;
            5) minecraft_server ;;
            6) update_panel ;;
            7) check_status ;;
            8) uninstall ;;
            0)
                echo -e "${CYAN}Terima kasih! - PanduAsmara${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}[✗] Pilihan tidak valid!${NC}"
                sleep 1
                ;;
        esac

        echo ""
        read -p "$(echo -e ${YELLOW}Tekan Enter untuk kembali ke menu...${NC})"
    done
}

# Entry point
check_root
check_os
check_internet
install_deps
main_menu
