#!/usr/bin/env bash
# =============================================================================
# setup-tlp.sh - Konfigurasi TLP: ambang pengisian baterai (BAT0) dan
#                mode performa saat charger (AC) terhubung.
# Lokasi: .../dotfiles/config-i3wm/setup-tlp.sh
#
# Pakai:  ./setup-tlp.sh [START STOP]
#         ./setup-tlp.sh        # ambang bawaan 75 / 80 (%)
#         ./setup-tlp.sh 70 85
# Default 75/80 cocok untuk laptop yang sering dicolok; naikkan STOP ke
# 90-100 bila laptop sering dipakai seharian tanpa charger.
# =============================================================================

set -euo pipefail

CONF="${TLP_CONF:-/etc/tlp.conf}"
START="${1:-75}"
STOP="${2:-80}"

# shortcut: override TLP_CONF hanya untuk tes tanpa mengubah sistem;
# dalam mode itu sudo & systemctl dilewati.
if [[ "$CONF" == /etc/tlp.conf && $EUID -ne 0 ]]; then
    exec sudo -- "$0" "$@"
fi

if ! [[ $START =~ ^[0-9]+$ && $STOP =~ ^[0-9]+$ ]] ||
   (( START > 100 || STOP > 100 || START >= STOP )); then
    echo "ERROR: ambang tidak valid (START=$START STOP=$STOP)." >&2
    echo "       Contoh: $0 75 80   (0<=START<STOP<=100)" >&2
    exit 1
fi

if [[ ! -f "$CONF" ]]; then
    echo "ERROR: $CONF tidak ditemukan, pasang paket tlp dulu." >&2
    exit 1
fi

# Setel KEY=VALUE di $CONF: ganti baris lama (aktif maupun #comment),
# tambah di akhir bila key belum ada. Idempotent.
set_conf() {
    local key=$1 val=$2
    if grep -qE "^#?${key}=" "$CONF"; then
        sed -i -E "s|^#?${key}=.*|${key}=${val}|" "$CONF"
    else
        echo "${key}=${val}" >> "$CONF"
    fi
}

# Backup seluruh config sebelum diubah.
BACKUP="${CONF}.bak.$(date +%Y%m%d-%H%M%S-%N)"
cp "$CONF" "$BACKUP"
echo "[OK] Backup lengkap: $BACKUP"

# Backup config sebelumnya: nilai aktif dari key yang akan ditimpa,
# hanya bila sudah ada (bukan sekadar baris #comment bawaan TLP).
PREV_LINES=$(grep -E '^(START_CHARGE_THRESH_BAT0|STOP_CHARGE_THRESH_BAT0|CPU_SCALING_GOVERNOR_ON_AC|CPU_ENERGY_PERF_POLICY_ON_AC|CPU_BOOST_ON_AC|PLATFORM_PROFILE_ON_AC)=' "$CONF" || true)
if [[ -n "$PREV_LINES" ]]; then
    PREV="${CONF}.prev.$(date +%Y%m%d-%H%M%S-%N)"
    { echo "# Nilai aktif sebelum ditimpa setup-tlp.sh - $(date '+%F %T')"; echo "$PREV_LINES"; } > "$PREV"
    echo "[OK] Backup config sebelumnya: $PREV"
fi

# Ambang pengisian BAT0: mulai cas di START%, berhenti di STOP%
set_conf START_CHARGE_THRESH_BAT0 "$START"
set_conf STOP_CHARGE_THRESH_BAT0 "$STOP"

# Mode performa saat charger terhubung (AC)
set_conf CPU_SCALING_GOVERNOR_ON_AC performance
set_conf CPU_ENERGY_PERF_POLICY_ON_AC performance
set_conf CPU_BOOST_ON_AC 1
# shortcut: diabaikan TLP bila hardware tidak mendukung platform_profile
# (mis. ThinkPad T460p) - governor+EPP di atas tetap berlaku.
set_conf PLATFORM_PROFILE_ON_AC performance

echo "[OK] $CONF diperbarui:"
echo "     START_CHARGE_THRESH_BAT0=$START  STOP_CHARGE_THRESH_BAT0=$STOP"
echo "     AC: governor=performance EPP=performance boost=1 platform_profile=performance"

if [[ "$CONF" == /etc/tlp.conf ]]; then
    if systemctl is-active --quiet power-profiles-daemon; then
        echo "[WARN] power-profiles-daemon aktif dan konflik dengan TLP," >&2
        echo "       nonaktifkan: sudo systemctl disable --now power-profiles-daemon" >&2
    fi
    systemctl enable --now tlp
    systemctl restart tlp

    echo "--- tlp-stat -b ---"
    tlp-stat -b 2>/dev/null | grep -iE 'threshold|baterai|battery' | head -10 || true
    if [[ -r /sys/class/power_supply/BAT0/charge_control_start_threshold ]]; then
        echo "--- ambang di sysfs (BAT0) ---"
        echo "start=$(cat /sys/class/power_supply/BAT0/charge_control_start_threshold) stop=$(cat /sys/class/power_supply/BAT0/charge_control_end_threshold) (%)"
    fi
else
    echo "[INFO] Mode tes (TLP_CONF): systemctl dilewati."
fi
