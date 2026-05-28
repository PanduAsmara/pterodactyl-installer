#!/bin/bash
set -e

echo "[INFO] Preparing Codespaces environment..."

sudo apt update -y
sudo apt install -y docker.io curl git nano

sudo systemctl start docker || true
sudo systemctl enable docker || true

echo "[SUCCESS] Codespace ready."
