# 🦕 Pterodactyl Panel Installer

<div align="center">

![Banner](https://img.shields.io/badge/🦕_Pterodactyl-Panel_Installer-blue?style=for-the-badge)
![Bash](https://img.shields.io/badge/Bash-Script-green?style=for-the-badge&logo=gnu-bash)
![Codespace](https://img.shields.io/badge/GitHub-Codespace_Ready-black?style=for-the-badge&logo=github)
![Minecraft](https://img.shields.io/badge/Minecraft-Server-brightgreen?style=for-the-badge)
![Version](https://img.shields.io/badge/Version-1.0.0-red?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

**Auto Installer Pterodactyl Panel + Wings + Node**
*Jalankan Minecraft Server dalam hitungan menit — langsung dari GitHub Codespace!*

---

### 🎯 Project by [PanduAsmara](https://github.com/PanduAsmara)

</div>

---

## ✨ Fitur Utama

| Fitur | Keterangan |
|-------|------------|
| 🎛️ Install Pterodactyl Panel | Auto install lengkap dengan database & web server |
| 🦅 Install Wings (Daemon) | Daemon untuk mengelola game server |
| 🖥️ Setup Node | Konfigurasi node untuk Minecraft server |
| ⛏️ Minecraft Java & Bedrock | Support Vanilla, Paper, Spigot, Forge, Fabric |
| 🔒 SSL Otomatis | Let's Encrypt SSL gratis |
| 🐳 Docker Support | Wings berjalan di atas Docker |
| 🎮 GitHub Codespace Ready | Bisa langsung testing di Codespace |
| 📊 Resource Monitor | Pantau CPU, RAM, Disk |
| 🎨 Menu Interaktif | Tampilan menu yang keren |

---

## 💻 Persyaratan

### OS yang Didukung
- ✅ Ubuntu 20.04 / 22.04 LTS
- ✅ Debian 10 / 11 / 12
- ✅ GitHub Codespace (Ubuntu)

### Spesifikasi Minimum
| Komponen | Minimum | Rekomendasi |
|----------|---------|-------------|
| CPU | 1 Core | 2+ Core |
| RAM | 1 GB | 2+ GB |
| Storage | 10 GB | 20+ GB |

---

## 🚀 Cara Penggunaan

### ▶️ Di GitHub Codespace (Paling Mudah!)

1. Klik tombol **"Open in Codespace"** di atas
2. Tunggu Codespace siap
3. Di terminal, jalankan:

```bash
bash codespace-start.sh
```

> Script ini akan otomatis install Minecraft server yang bisa langsung dimainkan!

---

### 🖥️ Di VPS / Server Sendiri

**One-line install:**
```bash
bash <(curl -s https://raw.githubusercontent.com/PanduAsmara/pterodactyl-installer/main/install.sh)
```

**Atau clone manual:**
```bash
git clone https://github.com/PanduAsmara/pterodactyl-installer.git
cd pterodactyl-installer
chmod +x install.sh
sudo bash install.sh
```

---

## 📋 Menu Installer

```
╔══════════════════════════════════════╗
║   🦕 PTERODACTYL PANEL INSTALLER     ║
║         by PanduAsmara               ║
╠══════════════════════════════════════╣
║  [1] 🎛️  Install Pterodactyl Panel   ║
║  [2] 🦅  Install Wings (Daemon)      ║
║  [3] 🚀  Install Panel + Wings       ║
║  [4] 🖥️  Setup Node Minecraft        ║
║  [5] ⛏️  Buat Minecraft Server       ║
║  [6] 🔄  Update Panel                ║
║  [7] 📊  Cek Status                  ║
║  [8] 🗑️  Uninstall                   ║
║  [0] 🚪  Keluar                      ║
╚══════════════════════════════════════╝
```

---

## ⛏️ Minecraft Server di Codespace

Setelah menjalankan `bash codespace-start.sh`:

1. Pilih jenis server (Paper, Vanilla, dll)
2. Pilih versi Minecraft
3. Server otomatis berjalan di port **25565**
4. Gunakan fitur **Port Forwarding** di Codespace untuk connect
5. Buka Minecraft → Multiplayer → Add Server → masukkan URL dari Codespace

---

## 🔧 Troubleshooting

```bash
# Cek status Minecraft server
systemctl status minecraft

# Lihat log server
tail -f /opt/minecraft/logs/latest.log

# Restart server
systemctl restart minecraft

# Cek port
netstat -tlnp | grep 25565
```

---

## 📜 Credit

```
╔═════════════════════════════════════════════════╗
║                                                 ║
║           PTERODACTYL PANEL INSTALLER           ║
║                                                 ║
║     Project by  : PanduAsmara                   ║
║     Version     : 1.0.0                         ║
║     GitHub      : github.com/PanduAsmara        ║
║                                                 ║
║     Special Thanks:                             ║
║     - Pterodactyl Team (pterodactyl.io)         ║
║     - PaperMC Team                              ║
║     - Community Contributors                    ║
║                                                 ║
╚═════════════════════════════════════════════════╝
```

---

<div align="center">

⭐ **Jika project ini membantu, berikan Star!** ⭐

Made with ❤️ by **PanduAsmara**

</div>
