# Minimal Sway di Debian 13 (Trixie) Netinst

Panduan instalasi **Sway (Wayland)** minimalis di atas **Debian 13 (Trixie) Netinst** untuk penggunaan harian—tanpa Desktop Environment bawaan, memakai `apt install` standar agar dependensi pendukung terpasang lengkap, dan menggunakan `greetd` + `tuigreet` sebagai login manager.

## Daftar Isi

- [Ringkasan Paket](#ringkasan-paket)
- [1. Persiapan Awal](#1-persiapan-awal)
- [2. Update Sistem](#2-update-sistem)
- [3. Instalasi Paket](#3-instalasi-paket)
- [4. Konfigurasi Dasar](#4-konfigurasi-dasar)
- [5. Login Manager (greetd dan tuigreet)](#5-login-manager-greetd-dan-tuigreet)
- [6. Shortcut Dasar](#6-shortcut-dasar)
- [7. Verifikasi dan Troubleshooting](#7-verifikasi-dan-troubleshooting)

---

## Ringkasan Paket

| Komponen | Paket |
| :--- | :--- |
| Window Manager | `sway`, `swaybg`, `swayidle`, `swaylock`, `xwayland` |
| Login Manager | `greetd`, `tuigreet` |
| Status Bar & Launcher | `waybar`, `fuzzel` |
| Terminal & Notifikasi | `foot`, `mako-notifier`, `libnotify-bin` |
| Clipboard & Screenshot | `wl-clipboard`, `cliphist`, `grim`, `slurp` |
| Audio & Media | `pipewire-audio`, `pavucontrol`, `playerctl`, `mpv`, `imv` |
| Jaringan & Portal | `network-manager`, `xdg-desktop-portal-wlr`, `xdg-desktop-portal-gtk` |
| Aplikasi Harian | `firefox-esr`, `thunar`, `gvfs`, `gvfs-backends`, `zathura` |
| Sistem & Font | `brightnessctl`, `upower`, `policykit-1-gnome`, `fonts-noto-core`, `fonts-noto-color-emoji`, `fonts-font-awesome` |

---

## 1. Persiapan Awal

Pada tahap **Software selection (`tasksel`)** saat instalasi Debian 13 Netinst:

- [ ] Nonaktifkan semua Desktop Environment (GNOME, KDE, Xfce, dll.)
- [x] **Standard system utilities**
- [x] **SSH server** *(opsional)*

Jika saat instalasi Anda mengisi password `root`, user biasa belum otomatis masuk grup `sudo`. Login sebagai `root` (`su -`), lalu jalankan:

```bash
apt install -y sudo && usermod -aG sudo $USER
```

Logout dan login kembali, lalu verifikasi akses dengan `sudo -v`.

---

## 2. Update Sistem

Perbarui indeks repositori dan paket dasar:

```bash
sudo apt update && sudo apt full-upgrade -y
```

> **Catatan firmware:** Jika perangkat memerlukan firmware Wi-Fi atau GPU proprietary, pastikan komponen `non-free-firmware` sudah aktif pada `/etc/apt/sources.list` (atau `/etc/apt/sources.list.d/debian.sources` untuk format DEB822). Pada instalasi Netinst Debian 13, komponen ini umumnya aktif secara default.

---

## 3. Instalasi Paket

Instalasi menggunakan `apt install` standar sehingga dependensi yang direkomendasikan masing-masing paket ikut terpasang otomatis.

### 3.1 Core Sway, Login Manager, dan Utilitas Wayland

```bash
sudo apt install -y \
  sway \
  swaybg \
  swayidle \
  swaylock \
  xwayland \
  greetd \
  tuigreet \
  dbus-user-session \
  foot \
  fuzzel \
  waybar \
  mako-notifier \
  libnotify-bin \
  brightnessctl \
  upower \
  grim \
  slurp \
  wl-clipboard \
  cliphist \
  policykit-1-gnome \
  xdg-desktop-portal \
  xdg-desktop-portal-wlr \
  xdg-desktop-portal-gtk \
  xdg-utils \
  xdg-user-dirs \
  fonts-noto-core \
  fonts-noto-color-emoji \
  fonts-font-awesome
```

### 3.2 Audio (PipeWire)

```bash
sudo apt install -y pipewire-audio pavucontrol playerctl
```

### 3.3 Jaringan (NetworkManager)

```bash
sudo apt install -y network-manager
sudo systemctl enable --now NetworkManager
```

### 3.4 Aplikasi Esensial Harian

```bash
sudo apt install -y \
  firefox-esr \
  thunar \
  gvfs \
  gvfs-backends \
  imv \
  mpv \
  zathura \
  curl \
  wget \
  git \
  unzip
```

### 3.5 Paket Opsional

Pasang sesuai kebutuhan perangkat:

```bash
# Bluetooth
sudo apt install -y bluez blueman
sudo systemctl enable --now bluetooth

# Manajer arsip GUI (pendamping Thunar)
sudo apt install -y file-roller thunar-archive-plugin

# Optimasi baterai laptop (hindari jika sudah memakai power-profiles-daemon)
sudo apt install -y tlp
sudo systemctl enable --now tlp

# Dukungan printer
sudo apt install -y cups
```

---

## 4. Konfigurasi Dasar

### 4.1 Jaringan (Khusus Jika Interface Berstatus `unmanaged`)

Jika Wi-Fi dikonfigurasi saat proses Netinst, NetworkManager terkadang menampilkan status *unmanaged* karena interface masih dikelola oleh `/etc/network/interfaces`.

> **Peringatan:** Jika sedang terhubung via SSH, lakukan langkah ini langsung dari TTY lokal agar koneksi tidak terputus.

1. Buka file konfigurasi:
   ```bash
   sudo nano /etc/network/interfaces
   ```
2. Beri tanda `#` pada baris interface Wi-Fi/Ethernet Anda dan sisakan bagian `lo` (loopback) saja.
3. Restart NetworkManager dan periksa status perangkat:
   ```bash
   sudo systemctl restart NetworkManager
   nmcli device status
   ```

Untuk menyambungkan Wi-Fi melalui terminal, jalankan `nmtui` atau:

```bash
nmcli device wifi connect "NAMA_WIFI" password "PASSWORD"
```

### 4.2 Direktori Standar Pengguna

```bash
xdg-user-dirs-update
mkdir -p ~/Pictures/Screenshots
```

### 4.3 Konfigurasi Sway

Salin konfigurasi bawaan ke direktori user:

```bash
mkdir -p ~/.config/sway
cp /etc/sway/config ~/.config/sway/config
```

Buka `~/.config/sway/config` dan lakukan tiga penyesuaian berikut:

1. **Perbarui variabel terminal dan launcher** (ganti baris bawaan):
   ```swayconfig
   set $term foot
   set $menu fuzzel
   ```

2. **Ganti blok `bar { ... }` bawaan** agar menggunakan Waybar:
   ```swayconfig
   bar {
       swaybar_command waybar
   }
   ```

3. **Tambahkan konfigurasi inti** berikut tepat **sebelum** baris `include /etc/sway/config.d/*` (biarkan baris `include` tersebut tetap ada):
   ```swayconfig
   # Autostart layanan sesi
   exec dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=sway
   exec mako
   exec /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1
   exec wl-paste --type text --watch cliphist store
   exec wl-paste --type image --watch cliphist store

   # Audio (WirePlumber)
   bindsym XF86AudioRaiseVolume exec wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
   bindsym XF86AudioLowerVolume exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
   bindsym XF86AudioMute exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
   bindsym XF86AudioMicMute exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

   # Kecerahan layar
   bindsym XF86MonBrightnessUp exec brightnessctl set +5%
   bindsym XF86MonBrightnessDown exec brightnessctl set 5%-

   # Riwayat clipboard
   bindsym $mod+Shift+v exec cliphist list | fuzzel --dmenu | cliphist decode | wl-copy

   # Screenshot area -> simpan ke file & salin ke clipboard
   bindsym Print exec sh -c 'file="$HOME/Pictures/Screenshots/shot_$(date +\%Y-\%m-\%d_\%H-\%M-\%S).png" && grim -g "$(slurp)" "$file" && wl-copy < "$file" && notify-send "Screenshot disimpan" "$file"'
   ```

### 4.4 Konfigurasi `xdg-desktop-portal`

Arahkan *screen sharing* dan *screenshot* ke backend `wlr` sementara dialog pemilih file tetap memakai `gtk`:

```bash
mkdir -p ~/.config/xdg-desktop-portal
cat <<'EOF' > ~/.config/xdg-desktop-portal/sway-portals.conf
[preferred]
default=gtk
org.freedesktop.impl.portal.Screenshot=wlr
org.freedesktop.impl.portal.ScreenCast=wlr
EOF
```

---

## 5. Login Manager (greetd dan tuigreet)

> Jika sebelumnya Anda pernah menambahkan blok auto-start Sway di `~/.profile`, hapus blok tersebut terlebih dahulu agar tidak bentrok dengan `greetd`.

### 5.1 Buat Wrapper Sesi Sway

Wrapper ini memastikan variabel lingkungan Wayland aktif sebelum Sway dan aplikasi turunannya berjalan:

```bash
sudo tee /usr/local/bin/sway-session > /dev/null <<'EOF'
#!/bin/sh
export XDG_CURRENT_DESKTOP=sway
export XDG_SESSION_TYPE=wayland
exec sway
EOF
sudo chmod +x /usr/local/bin/sway-session
```

> **Catatan GPU NVIDIA:** Jika menggunakan driver NVIDIA proprietary, ubah baris terakhir menjadi `exec sway --unsupported-gpu`.

### 5.2 Konfigurasi `/etc/greetd/config.toml`

Buka `/etc/greetd/config.toml` (periksa nilai `user` bawaan Debian; umumnya `_greetd`) dan sesuaikan isinya. Flag `--remember` akan menyimpan username terakhir yang berhasil login:

```toml
[terminal]
vt = 7

[default_session]
command = "tuigreet --time --remember --cmd /usr/local/bin/sway-session"
user = "_greetd"
```

Pastikan direktori cache untuk menyimpan username terakhir tersedia dan dapat ditulis oleh user greeter (ganti `_greetd` bila nilai `user` di config berbeda):

```bash
sudo mkdir -p /var/cache/tuigreet
sudo chown _greetd:_greetd /var/cache/tuigreet
sudo chmod 0755 /var/cache/tuigreet
```

### 5.3 Aktifkan Layanan dan Reboot

```bash
sudo systemctl enable greetd
sudo reboot
```

Setelah reboot, `tuigreet` akan tampil otomatis. Pada login pertama masukkan username dan password; pada login berikutnya username akan terisi otomatis sehingga cukup memasukkan password.

---

## 6. Shortcut Dasar

Secara default, tombol `$mod` pada Sway adalah `Super` (`Mod4`).

| Shortcut | Fungsi |
| :--- | :--- |
| `Super + Enter` | Buka terminal (`foot`) |
| `Super + d` | Buka launcher aplikasi (`fuzzel`) |
| `Super + Shift + v` | Buka riwayat clipboard (`cliphist` + `fuzzel`) |
| `Super + Shift + q` | Tutup jendela aktif |
| `Super + Shift + c` | Reload konfigurasi Sway |
| `Super + Shift + e` | Keluar dari Sway (kembali ke `tuigreet`) |
| `Super + 1..9` | Pindah workspace |
| `Super + f` | Toggle fullscreen |
| `Super + Shift + Space` | Toggle mode floating |
| `Print` | Screenshot area (simpan & salin ke clipboard) |

---

## 7. Verifikasi dan Troubleshooting

- **`greetd` atau `tuigreet` gagal tampil saat boot:**
  Pindah ke TTY lain (misalnya `Ctrl + Alt + F2`), lalu periksa log dan pastikan nilai `user` di `/etc/greetd/config.toml` sesuai dengan user sistem (di Debian umumnya `_greetd`):
  ```bash
  journalctl -u greetd -b
  ```
- **Username tidak diingat oleh `tuigreet`:**
  Pastikan direktori `/var/cache/tuigreet` ada dan dimiliki oleh user yang sama dengan nilai `user` pada `/etc/greetd/config.toml`:
  ```bash
  ls -la /var/cache/tuigreet
  ```
- **Validasi sintaks konfigurasi Sway** (terutama bila muncul peringatan bar merah):
  ```bash
  sway -C
  ```
- **Screen sharing tidak muncul di browser:**
  Pastikan sesi Wayland dan portal aktif di dalam Sway:
  ```bash
  echo $XDG_CURRENT_DESKTOP   # harus tampil: sway
  systemctl --user status xdg-desktop-portal xdg-desktop-portal-wlr
  ```
  Untuk browser berbasis Chromium, jalankan dengan flag `--enable-features=UseOzonePlatform --ozone-platform=wayland`.
- **`brightnessctl` gagal karena izin (`Permission denied`):**
  Tambahkan user ke grup `video`, lalu login ulang:
  ```bash
  sudo usermod -aG video $USER
  ```
- **Ikon di Waybar tampil sebagai kotak:**
  Perbarui cache font lalu restart Waybar:
  ```bash
  fc-cache -fv
  ```
- **Audio tidak keluar:**
  Periksa status layanan user PipeWire:
  ```bash
  systemctl --user status pipewire pipewire-pulse wireplumber
  ```