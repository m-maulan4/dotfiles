#!/bin/bash

set -euo pipefail

CONFIG=/etc/default/grub

if [ "$EUID" -ne 0 ]; then
    echo "Jalankan dengan sudo: sudo $0" >&2
    exit 1
fi

if [ ! -f "$CONFIG" ]; then
    echo "File konfigurasi tidak ditemukan: $CONFIG" >&2
    exit 1
fi

if ! command -v update-grub >/dev/null 2>&1; then
    echo "Perintah update-grub tidak ditemukan; script ini untuk Debian/Ubuntu." >&2
    exit 1
fi

backup="$CONFIG.bak.$(date +%Y%m%d-%H%M%S)"
cp -a "$CONFIG" "$backup"

python3 - "$CONFIG" <<'PY'
import re
import shlex
import sys

path = sys.argv[1]
with open(path, encoding="utf-8") as f:
    lines = f.readlines()

settings = {
    "GRUB_TIMEOUT_STYLE": "hidden",
    "GRUB_TIMEOUT": "0",
}
found = set()
for i, line in enumerate(lines):
    match = re.match(r"^(GRUB_TIMEOUT_STYLE|GRUB_TIMEOUT)\s*=.*$", line)
    if match:
        key = match.group(1)
        lines[i] = f'{key}="{settings[key]}"\n'
        found.add(key)

for key, value in settings.items():
    if key not in found:
        lines.append(f'{key}="{value}"\n')

key = "GRUB_CMDLINE_LINUX_DEFAULT"
for i, line in enumerate(lines):
    match = re.match(r"^GRUB_CMDLINE_LINUX_DEFAULT\s*=\s*(.*?)\s*$", line)
    if match:
        value = match.group(1)
        try:
            args = shlex.split(value)
        except ValueError:
            raise SystemExit(f"Nilai {key} tidak valid; konfigurasi tidak diterapkan.")
        for option in ("quiet", "splash"):
            if option not in args:
                args.append(option)
        lines[i] = f'{key}="{" ".join(args)}"\n'
        break
else:
    lines.append(f'{key}="quiet splash"\n')

with open(path, "w", encoding="utf-8") as f:
    f.writelines(lines)
PY

update-grub
echo "GRUB diperbarui. Backup konfigurasi: $backup"
