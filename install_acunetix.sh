#!/usr/bin/env bash
set -euo pipefail

echo "Acunetix Automatic script Running....."

REPO_URL="https://github.com/krishnenduash/Acunetix-v24.10.git"
REPO_DIR="Acunetix-v24.10"
CONFIG_URL="https://raw.githubusercontent.com/krishnenduash/Acunetix-v24.10/refs/heads/main/config.sh"
INSTALLER_NAME="acunetix_24.10.241106172_x64.sh"
INSTALLER_URL="https://github.com/krishnenduash/Acunetix/releases/download/v24/${INSTALLER_NAME}"

SCANNER_DIR="/home/acunetix/.acunetix/v_241106172/scanner"
LICENSE_DIR="/home/acunetix/.acunetix/data/license"

echo "[1/7] Running config script..."
wget -qO- "$CONFIG_URL" | sudo sh

echo "[2/7] Cloning or updating repository..."
if [ -d "$REPO_DIR/.git" ]; then
    echo "Repository already exists, pulling latest changes..."
    git -C "$REPO_DIR" pull --ff-only || true
else
    git clone "$REPO_URL" "$REPO_DIR"
fi

cd "$REPO_DIR"

echo "[3/7] Checking installer archive..."
if [ -s "$INSTALLER_NAME" ]; then
    echo "$INSTALLER_NAME already exists, skipping download."
else
    echo "Downloading $INSTALLER_NAME..."
    wget -c "$INSTALLER_URL"
fi

echo "[4/7] Installing Acunetix..."
sudo bash "$INSTALLER_NAME"

echo "[5/7] Stopping Acunetix service..."
sudo systemctl stop acunetix

echo "[6/7] Replacing wvsc binary..."
sudo cp wvsc "$SCANNER_DIR/wvsc"
sudo chown acunetix:acunetix "$SCANNER_DIR/wvsc"
sudo chmod +x "$SCANNER_DIR/wvsc"

echo "[7/7] Applying license files..."
sudo mkdir -p "$LICENSE_DIR"

sudo chattr -i "$LICENSE_DIR/license_info.json" 2>/dev/null || true
sudo chattr -i "$LICENSE_DIR/wa_data.dat" 2>/dev/null || true

sudo rm -f "$LICENSE_DIR"/*
sudo cp license_info.json wa_data.dat "$LICENSE_DIR/"
sudo chown acunetix:acunetix "$LICENSE_DIR/license_info.json" "$LICENSE_DIR/wa_data.dat"
sudo chmod 444 "$LICENSE_DIR/license_info.json" "$LICENSE_DIR/wa_data.dat"
sudo chattr +i "$LICENSE_DIR/license_info.json" "$LICENSE_DIR/wa_data.dat"

echo "Starting Acunetix service..."
sudo systemctl start acunetix

echo "Done."