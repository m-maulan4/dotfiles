#!/usr/bin/env bash

set -euo pipefail

# Directory tempat script ini berada, mis. .../dotfiles/config-sway
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.config"

FORCE=0
FOLDERS=()

usage() {
    cat <<EOF
Usage: $(basename "$0") [opsi] [folder ...]

Membuat symlink ~/.config/<folder> -> ${SCRIPT_DIR}/<folder>

Opsi:
  -f, --force   Backup/ganti jika ~/.config/<folder> sudah ada
  -h, --help    Tampilkan bantuan

Tanpa argumen folder, semua folder di ${SCRIPT_DIR} akan di-link.
Contoh:
  $(basename "$0") sway
  $(basename "$0")
EOF
}

while (($#)); do
    case "$1" in
        -f|--force)
            FORCE=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "ERROR: opsi tidak dikenal: $1" >&2
            usage >&2
            exit 1
            ;;
        *)
            FOLDERS+=("$1")
            ;;
    esac
    shift
done

# Jika tidak ada folder yang diberikan, ambil semua folder di SCRIPT_DIR
if ((${#FOLDERS[@]} == 0)); then
    for dir in "${SCRIPT_DIR}"/*/; do
        [ -d "$dir" ] || continue
        FOLDERS+=("$(basename "$dir")")
    done
fi

if ((${#FOLDERS[@]} == 0)); then
    echo "ERROR: tidak ada folder yang ditemukan di ${SCRIPT_DIR}" >&2
    exit 1
fi

mkdir -p "$CONFIG_DIR"

for folder in "${FOLDERS[@]}"; do
    SOURCE="${SCRIPT_DIR}/${folder}"
    TARGET="${CONFIG_DIR}/${folder}"

    if [ ! -d "$SOURCE" ]; then
        echo "SKIP: ${SOURCE} tidak ada"
        continue
    fi

    if [ -L "$TARGET" ]; then
        CURRENT="$(readlink -f -- "$TARGET" || true)"
        if [ "$CURRENT" = "$SOURCE" ]; then
            echo "OK: ${TARGET} -> ${SOURCE} (sudah benar)"
            continue
        fi
        if [ "$FORCE" -eq 0 ]; then
            echo "ERROR: ${TARGET} adalah symlink ke ${CURRENT:-<rusak>}" >&2
            echo "       Gunakan -f untuk menggantinya." >&2
            exit 1
        fi
        rm "$TARGET"
    elif [ -e "$TARGET" ]; then
        if [ "$FORCE" -eq 0 ]; then
            echo "ERROR: ${TARGET} sudah ada (bukan symlink)" >&2
            echo "       Gunakan -f untuk membackup dan menggantinya." >&2
            exit 1
        fi
        BACKUP="${TARGET}.bak.$(date +%Y%m%d-%H%M%S)"
        mv "$TARGET" "$BACKUP"
        echo "BACKUP: ${TARGET} -> ${BACKUP}"
    fi

    ln -s "$SOURCE" "$TARGET"
    echo "LINK: ${TARGET} -> ${SOURCE}"
done
