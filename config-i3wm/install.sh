#!/usr/bin/env bash

set -euo pipefail

# =============================================================================
# install.sh - Pasang konfigurasi i3-wm (hanya symlink, tanpa paket)
# Lokasi: .../dotfiles/config-i3wm/install.sh
# =============================================================================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.config"
LINK_CONFIG="${SCRIPT_DIR}/link-config.sh"

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info()  { printf "%b[INFO]%b  %s\n" "${BLUE}" "${NC}" "$*"; }
ok()    { printf "%b[OK]%b    %s\n" "${GREEN}" "${NC}" "$*"; }
warn()  { printf "%b[WARN]%b  %s\n" "${YELLOW}" "${NC}" "$*"; }
err()   { printf "%b[ERR]%b   %s\n" "${RED}" "${NC}" "$*" >&2; }

# Pastikan paket di README.md sudah terpasang sebelum menjalankan script ini.
# Script ini HANYA menautkan berkas konfigurasi ke ~/.config.

cat <<EOF

${YELLOW}=== Pasang konfigurasi i3-wm (hanya symlink) ===${NC}

Pastikan paket-paket di README.md sudah terpasang terlebih dahulu.

Script ini akan:
  1. Membuat symlink konfigurasi ke ~/.config (i3, polybar, rofi, gtk-3.0, gtk-4.0, picom.conf)
  2. Menyiapkan ~/.xinitrc (exec i3)
  3. Menambahkan auto-start i3 ke profil shell setelah login TTY1

EOF

read -rp "Lanjutkan pemasangan konfigurasi? [y/N] " -n 1 REPLY
echo
if [[ ! "$REPLY" =~ ^[Yy]$ ]]; then
    info "Dibatalkan oleh pengguna."
    exit 0
fi

# -----------------------------------------------------------------------------
# 1. Symlink konfigurasi ke ~/.config
# -----------------------------------------------------------------------------
info "Menautkan konfigurasi ke ${CONFIG_DIR}..."
if [ ! -x "$LINK_CONFIG" ]; then
    chmod +x "$LINK_CONFIG"
fi
bash "$LINK_CONFIG" -f
ok "Symlink konfigurasi selesai."

# -----------------------------------------------------------------------------
# 2. Siapkan ~/.xinitrc
# -----------------------------------------------------------------------------
info "Menyiapkan ${HOME}/.xinitrc..."
echo "exec i3" > ~/.xinitrc
ok "${HOME}/.xinitrc dibuat (exec i3)."

# -----------------------------------------------------------------------------
# 3. Auto-start i3 setelah login TTY1 (sesuai shell yang digunakan)
# -----------------------------------------------------------------------------
SHELL_NAME="$(basename -- "$SHELL")"
case "$SHELL_NAME" in
    zsh)   PROFILE_FILE="${HOME}/.zprofile" ;;
    bash|*) PROFILE_FILE="${HOME}/.bash_profile" ;;
esac

if [ ! -f "$PROFILE_FILE" ]; then
    touch "$PROFILE_FILE"
fi

if ! grep -q 'exec startx' "$PROFILE_FILE"; then
    cat >> "$PROFILE_FILE" <<'EOF'

# Masuk langsung ke i3 setelah login di TTY1
if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" -eq 1 ]; then
  exec startx
fi
EOF
    ok "Auto-start i3 ditambahkan ke ${PROFILE_FILE}."
else
    info "Blok auto-start sudah ada di ${PROFILE_FILE}, dilewati."
fi

# -----------------------------------------------------------------------------
# Selesai
# -----------------------------------------------------------------------------
cat <<EOF

${GREEN}=== Pemasangan konfigurasi selesai ===${NC}

Langkah selanjutnya:
  1. Logout dan login kembali agar profil berlaku.
  2. Login di TTY1 lalu i3 akan mulai otomatis (atau jalankan: startx).
  3. Aktifkan tema Adwaita dengan lxappearance (pilih Adwaita / Adwaita-dark
     dan ikon Adwaita).
  4. Untuk GTK 4 / libadwaita (dark mode):
       gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
  5. Untuk Qt, tambahkan ke /etc/environment:
       QT_QPA_PLATFORMTHEME=qt5ct
