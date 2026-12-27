#!/usr/bin/env bash
# Setup zram (Debian/Ubuntu): install package + config, lalu terapkan.
# Usage: sudo ./setup-zram.sh
# Idempotent: aman dijalankan berkali-kali, config lama dibackup hanya jika berubah.
set -euo pipefail

if (( EUID != 0 )); then
  echo "Jalankan dengan sudo: sudo $0" >&2
  exit 1
fi
command -v apt-get >/dev/null || { echo "Hanya untuk Debian/Ubuntu (apt-get tidak ditemukan)." >&2; exit 1; }

echo "==> Install package"
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y systemd-zram-generator util-linux

# Tulis isi stdin ke $1 hanya jika berbeda; backup file lama bila berubah.
write_conf() {
  local file=$1 tmp
  tmp=$(mktemp)
  cat > "$tmp"
  if cmp -s "$tmp" "$file"; then
    echo "unchanged: $file"
  else
    [[ -f $file ]] && cp -a "$file" "$file.bak.$(date +%Y%m%d%H%M%S)"
    install -m 644 "$tmp" "$file"
    echo "updated:   $file"
  fi
  rm -f "$tmp"
}

echo "==> Config zram-generator"
write_conf /etc/systemd/zram-generator.conf <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
EOF

echo "==> Config sysctl"
write_conf /etc/sysctl.d/99-zram.conf <<'EOF'
vm.swappiness = 180
vm.page-cluster = 0
vm.watermark_scale_factor = 100
EOF

echo "==> Terapkan"
sysctl -p /etc/sysctl.d/99-zram.conf
systemctl daemon-reload
# Jika swap sedang dipakai, device tidak bisa di-reset online -> berlaku penuh saat reboot.
systemctl restart systemd-zram-setup@zram0.service \
  || echo "PERINGATAN: zram aktif tidak bisa di-restart online, perubahan zram-generator berlaku setelah reboot."

echo "==> Verifikasi"
printf 'swappiness=%s watermark_scale_factor=%s page-cluster=%s\n' \
  $(cat /proc/sys/vm/swappiness /proc/sys/vm/watermark_scale_factor /proc/sys/vm/page-cluster)
cat /proc/swaps
command -v zramctl >/dev/null && zramctl || true
echo "Selesai. Jika zram-size/algorithm diubah, reboot untuk menerapkannya."
