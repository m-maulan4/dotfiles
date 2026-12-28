#!/usr/bin/env bash

set -euo pipefail

echo "Updating package list..."
sudo apt update

echo "Installing greetd and tuigreet..."
sudo apt install -y greetd tuigreet

echo "Writing greetd configuration..."

sudo tee /etc/greetd/config.toml >/dev/null <<'EOF'
[terminal]
vt = 1

[default_session]
command = "tuigreet --remember --greeting 'Welcome to Debian 13' --theme 'border=magenta;text=white;prompt=magenta;time=white;action=magenta;button=magenta;container=black;input=white' --cmd startx"
user = "_greetd"
EOF

echo "Enabling greetd service..."
sudo systemctl enable greetd.service

echo "Disabling getty on tty1..."
sudo systemctl disable --now getty@tty1.service

echo "Konfigurasi greetd + tuigreet selesai."
echo "Sistem akan reboot dalam 5 detik..."

sleep 5
sudo systemctl reboot
