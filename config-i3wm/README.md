# config-i3wm

Konfigurasi i3wm: i3 + Polybar, tema gelap GTK, DPI 120, dan dropdown
powermenu berbasis Rofi.

## Struktur

```
config-i3wm/
├── i3/config              # konfigurasi i3 (keybinding, autostart, bar)
├── polybar/
│   ├── config.ini         # bar "top" dan semua modul
│   ├── colors.ini         # palet warna bar
│   └── scripts/           # active-window, brightness, network-status, powermenu
├── gtk-3.0/settings.ini   # tema gelap GTK3 (Adwaita + prefer-dark)
├── gtk-4.0/settings.ini   # tema gelap GTK4 (Adwaita + prefer-dark)
└── link-config.sh         # symlink folder ke ~/.config/
```

## Instalasi

```bash
cd config-i3wm
./link-config.sh                # link semua folder ke ~/.config/
./link-config.sh i3 polybar     # folder tertentu saja
./link-config.sh -f             # backup & ganti yang sudah ada
```

Script membuat symlink `~/.config/<folder>` ke folder di repo ini; folder
lama di-backup sebagai `~/.config/<folder>.bak.<timestamp>`.