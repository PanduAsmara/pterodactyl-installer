#!/bin/bash
# ============================================================
# CODESPACE MINECRAFT SERVER STARTER
# Jalankan Minecraft Server langsung di GitHub Codespace!
# Project by PanduAsmara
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

clear
echo -e "${CYAN}"
cat << 'BANNER'

  ██████╗ ████████╗███████╗██████╗  ██████╗ 
  ██╔══██╗╚══██╔══╝██╔════╝██╔══██╗██╔═══██╗
  ██████╔╝   ██║   █████╗  ██████╔╝██║   ██║
  ██╔═══╝    ██║   ██╔══╝  ██╔══██╗██║   ██║
  ██║        ██║   ███████╗██║  ██║╚██████╔╝
  ╚═╝        ╚═╝   ╚══════╝╚═╝  ╚═╝ ╚═════╝ 

BANNER
echo -e "${NC}"
echo -e "${YELLOW}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║  ⛏️   MINECRAFT SERVER - GITHUB CODESPACE EDITION        ║${NC}"
echo -e "${YELLOW}║              🦕 Project by PanduAsmara                   ║${NC}"
echo -e "${YELLOW}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

# ============================================================
# CHECK JAVA
# ============================================================
check_java() {
    if ! command -v java &>/dev/null; then
        echo -e "${YELLOW}[⚠] Java tidak ditemukan. Menginstall Java 17...${NC}"
        apt-get update -qq 2>/dev/null || sudo apt-get update -qq 2>/dev/null
        apt-get install -y openjdk-17-jre-headless 2>/dev/null || \
            sudo apt-get install -y openjdk-17-jre-headless 2>/dev/null
    fi
    JAVA_VER=$(java -version 2>&1 | head -1)
    echo -e "${GREEN}[✓] Java: ${JAVA_VER}${NC}"
}

# ============================================================
# MENU PILIH SERVER
# ============================================================
show_menu() {
    echo -e "${WHITE}${BOLD}Pilih jenis Minecraft Server:${NC}"
    echo ""
    echo -e "  ${GREEN}[1]${NC} ⛏️  Vanilla  - Official Minecraft (Stable)"
    echo -e "  ${GREEN}[2]${NC} 📄  Paper   - High Performance + Plugin Support ${YELLOW}(Rekomendasi)${NC}"
    echo -e "  ${GREEN}[3]${NC} 🔧  Spigot  - Plugin Support"
    echo -e "  ${GREEN}[4]${NC} 🧱  Forge   - Mod Support"
    echo -e "  ${GREEN}[5]${NC} 🧵  Fabric  - Lightweight Mod Support"
    echo -e "  ${GREEN}[6]${NC} 📱  Bedrock - Mobile & Console Support"
    echo -e "  ${RED}[0]${NC} 🚪  Keluar"
    echo ""
    read -p "$(echo -e ${CYAN}Pilihan [0-6]: ${NC})" MC_CHOICE
}

# ============================================================
# DOWNLOAD PAPER
# ============================================================
download_paper() {
    local version=$1
    local dir=$2
    echo -e "${BLUE}[→] Mengambil build terbaru PaperMC ${version}...${NC}"
    
    BUILD=$(curl -s "https://api.papermc.io/v2/projects/paper/versions/${version}/builds" \
        | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    builds = data.get('builds', [])
    if builds:
        print(builds[-1]['build'])
except:
    pass
" 2>/dev/null)

    if [ -z "$BUILD" ]; then
        echo -e "${RED}[✗] Versi ${version} tidak tersedia di PaperMC!${NC}"
        return 1
    fi

    JAR_NAME="paper-${version}-${BUILD}.jar"
    URL="https://api.papermc.io/v2/projects/paper/versions/${version}/builds/${BUILD}/downloads/${JAR_NAME}"
    
    echo -e "${BLUE}[→] Mendownload ${JAR_NAME}...${NC}"
    curl -# -L -o "${dir}/server.jar" "$URL"
    echo -e "${GREEN}[✓] PaperMC ${version} build ${BUILD} berhasil didownload!${NC}"
}

# ============================================================
# DOWNLOAD VANILLA
# ============================================================
download_vanilla() {
    local version=$1
    local dir=$2
    echo -e "${BLUE}[→] Mengambil info Minecraft Vanilla ${version}...${NC}"

    MANIFEST=$(curl -s "https://launchermeta.mojang.com/mc/game/version_manifest.json")
    
    if [ "$version" = "latest" ]; then
        version=$(echo "$MANIFEST" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(data['latest']['release'])
")
        echo -e "${BLUE}[→] Versi terbaru: ${version}${NC}"
    fi

    VERSION_URL=$(echo "$MANIFEST" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for v in data['versions']:
    if v['id'] == '${version}':
        print(v['url'])
        break
" 2>/dev/null)

    if [ -z "$VERSION_URL" ]; then
        echo -e "${RED}[✗] Versi ${version} tidak ditemukan!${NC}"
        return 1
    fi

    SERVER_URL=$(curl -s "$VERSION_URL" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(data['downloads']['server']['url'])
")

    echo -e "${BLUE}[→] Mendownload Minecraft Vanilla ${version}...${NC}"
    curl -# -L -o "${dir}/server.jar" "$SERVER_URL"
    echo -e "${GREEN}[✓] Minecraft Vanilla ${version} berhasil didownload!${NC}"
}

# ============================================================
# DOWNLOAD BEDROCK
# ============================================================
download_bedrock() {
    local dir=$1
    echo -e "${BLUE}[→] Mendownload Minecraft Bedrock Server...${NC}"
    
    # Install unzip jika belum ada
    command -v unzip &>/dev/null || apt-get install -y unzip -qq 2>/dev/null || sudo apt-get install -y unzip -qq 2>/dev/null

    BEDROCK_URL=$(curl -s -A "Mozilla/5.0" "https://www.minecraft.net/en-us/download/server/bedrock" \
        | grep -o 'https://minecraft.azureedge.net/bin-linux/[^"]*' | head -1)

    if [ -z "$BEDROCK_URL" ]; then
        # Fallback URL
        BEDROCK_URL="https://minecraft.azureedge.net/bin-linux/bedrock-server-1.20.81.01.zip"
        echo -e "${YELLOW}[⚠] Menggunakan URL fallback Bedrock...${NC}"
    fi

    curl -# -L -o "${dir}/bedrock-server.zip" "$BEDROCK_URL"
    cd "$dir" && unzip -o bedrock-server.zip && rm bedrock-server.zip
    chmod +x bedrock_server
    echo -e "${GREEN}[✓] Minecraft Bedrock berhasil didownload!${NC}"
}

# ============================================================
# SETUP SERVER
# ============================================================
setup_server() {
    local server_type=$1
    local mc_version=$2
    local server_dir=$3
    local server_ram=$4
    local server_port=$5
    local server_name=$6

    mkdir -p "$server_dir"

    # Download server
    case $server_type in
        "paper")
            download_paper "$mc_version" "$server_dir" || return 1
            ;;
        "vanilla")
            download_vanilla "$mc_version" "$server_dir" || return 1
            ;;
        "bedrock")
            download_bedrock "$server_dir" || return 1
            ;;
        "spigot"|"forge"|"fabric")
            echo -e "${YELLOW}[⚠] ${server_type} perlu build manual. Menggunakan Paper sebagai alternatif...${NC}"
            download_paper "$mc_version" "$server_dir" || return 1
            ;;
    esac

    # Create EULA
    echo "eula=true" > "${server_dir}/eula.txt"

    # Create server.properties
    cat > "${server_dir}/server.properties" << PROPEOF
#Minecraft server properties - PanduAsmara
server-port=${server_port}
max-players=20
difficulty=normal
gamemode=survival
level-name=world
motd=\u00A7b${server_name} \u00A77| \u00A7aPowered by PanduAsmara
online-mode=false
view-distance=8
simulation-distance=6
spawn-protection=16
PROPEOF

    # Create start script
    if [ "$server_type" = "bedrock" ]; then
        cat > "${server_dir}/start.sh" << STARTEOF
#!/bin/bash
cd "${server_dir}"
./bedrock_server
STARTEOF
    else
        cat > "${server_dir}/start.sh" << STARTEOF
#!/bin/bash
cd "${server_dir}"
java -Xms512M -Xmx${server_ram} \\
  -XX:+UseG1GC \\
  -XX:+ParallelRefProcEnabled \\
  -XX:MaxGCPauseMillis=200 \\
  -XX:+UnlockExperimentalVMOptions \\
  -XX:+DisableExplicitGC \\
  -XX:+AlwaysPreTouch \\
  -XX:G1NewSizePercent=30 \\
  -XX:G1MaxNewSizePercent=40 \\
  -XX:G1HeapRegionSize=8M \\
  -XX:G1ReservePercent=20 \\
  -XX:G1HeapWastePercent=5 \\
  -XX:G1MixedGCCountTarget=4 \\
  -XX:InitiatingHeapOccupancyPercent=15 \\
  -XX:G1MixedGCLiveThresholdPercent=90 \\
  -XX:G1RSetUpdatingPauseTimePercent=5 \\
  -XX:SurvivorRatio=32 \\
  -XX:+PerfDisableSharedMem \\
  -XX:MaxTenuringThreshold=1 \\
  -Dusing.aikars.flags=https://mcflags.emc.gs \\
  -Daikars.new.flags=true \\
  -jar server.jar nogui
STARTEOF
    fi
    chmod +x "${server_dir}/start.sh"
}

# ============================================================
# START SERVER
# ============================================================
start_server() {
    local server_dir=$1
    local server_name=$2
    local server_port=$3
    local server_type=$4

    echo ""
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║              🚀 MENJALANKAN SERVER...                    ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Cek apakah screen tersedia
    if command -v screen &>/dev/null; then
        screen -dmS minecraft bash "${server_dir}/start.sh"
        echo -e "${GREEN}[✓] Server berjalan di background (screen session: minecraft)${NC}"
        echo ""
        echo -e "${WHITE}Perintah berguna:${NC}"
        echo -e "  ${CYAN}screen -r minecraft${NC}     → Masuk ke konsol server"
        echo -e "  ${CYAN}Ctrl+A lalu D${NC}           → Keluar dari konsol (server tetap jalan)"
        echo -e "  ${CYAN}screen -ls${NC}              → Lihat semua session"
    else
        echo -e "${YELLOW}[⚠] Screen tidak tersedia. Menjalankan di foreground...${NC}"
        echo -e "${YELLOW}    Tekan Ctrl+C untuk stop server${NC}"
        echo ""
        bash "${server_dir}/start.sh"
        return
    fi

    echo ""
    echo -e "${YELLOW}[⏳] Menunggu server startup (30 detik)...${NC}"
    sleep 10

    # Cek apakah server sudah running
    for i in {1..6}; do
        if screen -list | grep -q "minecraft"; then
            echo -e "${GREEN}[✓] Server masih berjalan... (${i}0s)${NC}"
        fi
        sleep 5
    done

    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║           ✅ SERVER BERHASIL DIJALANKAN!                 ║${NC}"
    echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
    echo -e "${GREEN}║  Nama    : ${server_name}${NC}"
    echo -e "${GREEN}║  Port    : ${server_port}${NC}"
    echo -e "${GREEN}║  Tipe    : ${server_type}${NC}"
    echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
    echo -e "${GREEN}║  📌 Cara Connect di Codespace:                          ║${NC}"
    echo -e "${GREEN}║  1. Klik tab 'PORTS' di VS Code                         ║${NC}"
    echo -e "${GREEN}║  2. Cari port ${server_port}                                   ║${NC}"
    echo -e "${GREEN}║  3. Klik kanan → 'Set Port Visibility' → Public          ║${NC}"
    echo -e "${GREEN}║  4. Copy forwarded address                               ║${NC}"
    echo -e "${GREEN}║  5. Buka Minecraft → Multiplayer → Add Server            ║${NC}"
    echo -e "${GREEN}║  6. Paste address (hapus https://, ganti : dengan :)     ║${NC}"
    echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
    echo -e "${GREEN}║  💡 Tips: Gunakan Minecraft versi yang sama dengan       ║${NC}"
    echo -e "${GREEN}║     server, atau aktifkan 'online-mode=false'            ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}Masuk ke konsol server: ${WHITE}screen -r minecraft${NC}"
    echo ""
}

# ============================================================
# MAIN
# ============================================================
main() {
    check_java
    echo ""
    show_menu

    case $MC_CHOICE in
        1) SERVER_TYPE="vanilla" ;;
        2) SERVER_TYPE="paper" ;;
        3) SERVER_TYPE="spigot" ;;
        4) SERVER_TYPE="forge" ;;
        5) SERVER_TYPE="fabric" ;;
        6) SERVER_TYPE="bedrock" ;;
        0) echo -e "${CYAN}Sampai jumpa! - PanduAsmara${NC}"; exit 0 ;;
        *) echo -e "${RED}Pilihan tidak valid!${NC}"; exit 1 ;;
    esac

    echo ""
    if [ "$SERVER_TYPE" != "bedrock" ]; then
        read -p "$(echo -e ${CYAN}Versi Minecraft [contoh: 1.20.4, tekan Enter untuk latest]: ${NC})" MC_VERSION
        MC_VERSION=${MC_VERSION:-"1.20.4"}
    fi

    read -p "$(echo -e ${CYAN}Nama server [default: PanduAsmara-MC]: ${NC})" SERVER_NAME
    SERVER_NAME=${SERVER_NAME:-"PanduAsmara-MC"}

    read -p "$(echo -e ${CYAN}RAM untuk server [default: 1G]: ${NC})" SERVER_RAM
    SERVER_RAM=${SERVER_RAM:-"1G"}

    read -p "$(echo -e ${CYAN}Port server [default: 25565]: ${NC})" SERVER_PORT
    SERVER_PORT=${SERVER_PORT:-25565}

    SERVER_DIR="/tmp/minecraft-${SERVER_NAME// /-}"

    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║              📋 KONFIGURASI SERVER                       ║${NC}"
    echo -e "${BLUE}╠══════════════════════════════════════════════════════════╣${NC}"
    echo -e "${BLUE}║  Tipe    : ${SERVER_TYPE}${NC}"
    echo -e "${BLUE}║  Versi   : ${MC_VERSION:-latest}${NC}"
    echo -e "${BLUE}║  Nama    : ${SERVER_NAME}${NC}"
    echo -e "${BLUE}║  RAM     : ${SERVER_RAM}${NC}"
    echo -e "${BLUE}║  Port    : ${SERVER_PORT}${NC}"
    echo -e "${BLUE}║  Direktori: ${SERVER_DIR}${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    read -p "$(echo -e ${YELLOW}Lanjutkan? [Y/n]: ${NC})" CONFIRM
    CONFIRM=${CONFIRM:-Y}

    if [[ "$CONFIRM" =~ ^[Nn]$ ]]; then
        echo -e "${YELLOW}Dibatalkan.${NC}"
        exit 0
    fi

    echo ""
    setup_server "$SERVER_TYPE" "$MC_VERSION" "$SERVER_DIR" "$SERVER_RAM" "$SERVER_PORT" "$SERVER_NAME"

    if [ $? -eq 0 ]; then
        start_server "$SERVER_DIR" "$SERVER_NAME" "$SERVER_PORT" "$SERVER_TYPE"
    else
        echo -e "${RED}[✗] Setup server gagal!${NC}"
        exit 1
    fi
}

main
