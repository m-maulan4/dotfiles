#!/usr/bin/env bash
set -euo pipefail

if [[ ! -r /etc/os-release ]]; then
  echo 'Cannot identify operating system: /etc/os-release is unavailable.' >&2
  exit 1
fi
# shellcheck disable=SC1091
source /etc/os-release
if [[ "${ID:-}" != debian || "${VERSION_ID:-}" != 13 ]]; then
  echo 'This installer supports Debian 13 (Trixie) only.' >&2
  exit 1
fi

if (( EUID == 0 )); then
  sudo_cmd=()
else
  if ! command -v sudo >/dev/null 2>&1; then
    echo 'sudo is required when running as a non-root user.' >&2
    exit 1
  fi
  sudo_cmd=(sudo)
fi

packages=(
  xserver-xorg xinit x11-xserver-utils dbus-x11 i3 alacritty git sudo
  greetd tuigreet
  rofi polybar picom feh
  lxappearance gnome-themes-extra adwaita-icon-theme
  qt5ct qt6ct adwaita-qt adwaita-qt6
  pipewire pipewire-pulse wireplumber pamixer pavucontrol playerctl
  network-manager network-manager-gnome
  mate-polkit gnome-keyring gvfs gvfs-backends udisks2
  thunar thunar-archive-plugin unzip
  flameshot maim xclip
  arandr brightnessctl upower tlp htop xdg-utils
)

"${sudo_cmd[@]}" apt update
"${sudo_cmd[@]}" apt install -y "${packages[@]}"
"${sudo_cmd[@]}" systemctl enable NetworkManager tlp
"${sudo_cmd[@]}" install -m 0644 /dev/stdin /etc/profile.d/system-sbin-path.sh <<'EOF'
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
EOF

echo 'Paket selesai dipasang. PATH global diatur; logout dan login kembali untuk menerapkannya.'
