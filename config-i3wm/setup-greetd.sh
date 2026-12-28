#!/usr/bin/env bash

set -euo pipefail

sudo apt update
sudo apt install -y greetd tuigreet

sudo tee /etc/greetd/config.toml >/dev/null <<'EOF'
[terminal]
vt = 1
[default_session]
command = "tuigreet --greeting "Welcome to Debian 13" --theme 'border=magenta;text=white;prompt=magenta;time=white;action=magenta;button=magenta;container=black;input=white' --cmd startx"
user = "_greetd"
EOF

sudo systemctl enable greetd.service
sudo systemctl disable --now getty@tty1.service

echo "Konfigurasi greetd + tuigreet selesai."
echo "Sistem akan reboot dalam 5 detik..."
sleep 5
sudo systemctl reboot
