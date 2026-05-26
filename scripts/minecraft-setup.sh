#!/bin/bash
# ============================================================
# MINECRAFT SERVER STANDALONE SETUP
# Project by PanduAsmara
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

clear
echo -e "${CYAN}"
echo "╔══════════════════════════════════════════════════════════╗"
echo "║         ⛏️   MINECRAFT SERVER SETUP                      ║"
echo "║                by PanduAsmara                            ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${WHITE}Pilih jenis server:${NC}"
echo ""
echo -e "  ${GREEN}[1]${NC} ⛏️  Vanilla"
echo -e "  ${GREEN}[2]${NC} 📄  Paper ${YELLOW}(Rekomendasi)${NC}"
echo -e "  ${GREEN}[3]${NC} 🔧  Spigot"
echo -e "  ${GREEN}[4]${NC} 📱  Bedrock"
echo -e "  ${RED}[0]${NC} 🚪  Keluar"
echo ""
read -p "Pilihan: " MC_TYPE

case $MC_TYPE in
    1) SERVER_TYPE="vanilla" ;;
    2) SERVER_TYPE="paper" ;;
    3) SERVER_TYPE="spigot" ;;
    4) SERVER_TYPE="bedrock" ;;
    0) exit 0 ;;
    *) echo -e "${RED}Tidak valid!${NC}"; exit 1 ;;
esac

read -p "Nama server [PanduAsmara-MC]: " SERVER_NAME
SERVER_NAME=${SERVER_NAME:-"PanduAsmara-MC"}

if [ "$SERVER_TYPE" != "bedrock" ]; then
    read -p "Versi Minecraft [1.20.4]: " MC_VERSION
    MC_VERSION=${MC_VERSION:-"1.20.4"}
fi

read -p "RAM [2G]: " SERVER_RAM
SERVER_RAM=${SERVER_RAM:-"2G"}

read -p "Port [25565]: " SERVER_PORT
SERVER_PORT=${SERVER_PORT:-25565}

SERVER_DIR="/opt/minecraft/${SERVER_NAME// /-}"
mkdir -p "$SERVER_DIR"

# Install Java
if ! command -v java &>/dev/null; then
    echo -e "${BLUE}[→] Menginstall Java 17...${NC}"
    apt-get install -y openjdk-17-jre-headless &>/dev/null
fi

cd "$SERVER_DIR"

case $SERVER_TYPE in
    "paper")
        echo -e "${BLUE}[→] Mendownload PaperMC ${MC_VERSION}...${NC}"
        BUILD=$(curl -s "https://api.papermc.io/v2/projects/paper/versions/${MC_VERSION}/builds" \
            | python3 -c "import sys,json; d=json.load(sys.stdin); b=d.get('builds',[]); print(b[-1]['build'] if b else '')" 2>/dev/null)
        [ -z "$BUILD" ] && echo -e "${RED}Versi tidak ditemukan!${NC}" && exit 1
        curl -# -L -o server.jar \
            "https://api.papermc.io/v2/projects/paper/versions/${MC_VERSION}/builds/${BUILD}/downloads/paper-${MC_VERSION}-${BUILD}.jar"
        ;;
    "vanilla")
        echo -e "${BLUE}[→] Mendownload Vanilla ${MC_VERSION}...${NC}"
        MANIFEST=$(curl -s "https://launchermeta.mojang.com/mc/game/version_manifest.json")
        VERSION_URL=$(echo "$MANIFEST" | python3 -c "
import sys,json; d=json.load(sys.stdin)
for v in d['versions']:
    if v['id']=='${MC_VERSION}': print(v['url']); break
" 2>/dev/null)
        [ -z "$VERSION_URL" ] && echo -e "${RED}Versi tidak ditemukan!${NC}" && exit 1
        SERVER_URL=$(curl -s "$VERSION_URL" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['downloads']['server']['url'])")
        curl -# -L -o server.jar "$SERVER_URL"
        ;;
    "bedrock")
        echo -e "${BLUE}[→] Mendownload Bedrock Server...${NC}"
        apt-get install -y unzip &>/dev/null
        BEDROCK_URL=$(curl -s -A "Mozilla/5.0" "https://www.minecraft.net/en-us/download/server/bedrock" \
            | grep -o 'https://minecraft.azureedge.net/bin-linux/[^"]*' | head -1)
        [ -z "$BEDROCK_URL" ] && BEDROCK_URL="https://minecraft.azureedge.net/bin-linux/bedrock-server-1.20.81.01.zip"
        curl -# -L -o bedrock-server.zip "$BEDROCK_URL"
        unzip -o bedrock-server.zip && rm bedrock-server.zip
        chmod +x bedrock_server
        ;;
esac

echo "eula=true" > eula.txt

cat > server.properties << PROPEOF
server-port=${SERVER_PORT}
max-players=20
difficulty=normal
gamemode=survival
level-name=world
motd=${SERVER_NAME} - by PanduAsmara
online-mode=false
view-distance=8
PROPEOF

if [ "$SERVER_TYPE" = "bedrock" ]; then
    cat > start.sh << STARTEOF
#!/bin/bash
cd "${SERVER_DIR}"
./bedrock_server
STARTEOF
else
    cat > start.sh << STARTEOF
#!/bin/bash
cd "${SERVER_DIR}"
java -Xms512M -Xmx${SERVER_RAM} -XX:+UseG1GC -jar server.jar nogui
STARTEOF
fi
chmod +x start.sh

cat > /etc/systemd/system/minecraft.service << SVCEOF
[Unit]
Description=Minecraft Server - ${SERVER_NAME}
After=network.target
[Service]
WorkingDirectory=${SERVER_DIR}
ExecStart=/bin/bash ${SERVER_DIR}/start.sh
Restart=on-failure
RestartSec=5s
[Install]
WantedBy=multi-user.target
SVCEOF

systemctl daemon-reload
systemctl enable minecraft
systemctl start minecraft

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║         ✅ MINECRAFT SERVER BERHASIL DIBUAT!             ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Nama : ${SERVER_NAME}${NC}"
echo -e "${GREEN}║  Tipe : ${SERVER_TYPE}${NC}"
echo -e "${GREEN}║  Port : ${SERVER_PORT}${NC}"
echo -e "${GREEN}║  RAM  : ${SERVER_RAM}${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  systemctl start minecraft   → Start server              ║${NC}"
echo -e "${GREEN}║  systemctl stop minecraft    → Stop server               ║${NC}"
echo -e "${GREEN}║  systemctl status minecraft  → Cek status                ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
