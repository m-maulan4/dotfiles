# Debian 13 (Trixie) i3-wm Setup (Tanpa DE & DM)

Daftar paket siap pakai untuk penggunaan harian pada Debian 13 netinst tanpa Desktop Environment, dengan greetd + tuigreet sebagai display manager ringan, tanpa paket font dan tanpa browser/viewer, dengan tema Adwaita.

## 1. Core & Session

- **X11 & Window Manager:** `xserver-xorg`, `xinit`, `x11-xserver-utils`, `dbus-x11`, `i3`

- **Terminal & Dasar:** `alacritty`, `git`, `sudo`

- **Login Manager:** `greetd`, `tuigreet`

## 2. Desktop, Tema Adwaita & Integrasi Sistem

- **Launcher, Bar & Tampilan:** `rofi`, `polybar`, `picom`, `feh`

- **Tema Adwaita & Qt:** `lxappearance`, `gnome-themes-extra`, `adwaita-icon-theme`, `qt5ct`, `qt6ct`, `adwaita-qt`, `adwaita-qt6`

- **Audio:** `pipewire`, `pipewire-pulse`, `wireplumber`, `pamixer`, `pavucontrol`, `playerctl`

- **Network & Bluetooth:** `network-manager`, `network-manager-gnome`

- **Auth & Automount:** `mate-polkit`, `gnome-keyring`, `gvfs`, `gvfs-backends`, `udisks2`

## 3. Utilitas Harian

- **File & Archive:** `thunar`, `thunar-archive-plugin`, `unzip`

- **Screenshot & Clipboard:** `flameshot`, `maim`, `xclip`

- **Display, Power & Monitor:** `arandr`, `brightnessctl`, `upower`, `tlp`, `htop`, `xdg-utils`

## Perintah Instalasi (Manual)

Jika `sudo` belum terpasang, masuk ke root dengan `su -`, install `sudo`, lalu tambahkan user ke grup sudo:

```
apt update && apt install -y sudo
usermod -aG sudo <username>

```

Logout dan login kembali sebagai user biasa, lalu jalankan instalasi paket:

```
sudo apt update
sudo apt install \
  xserver-xorg xinit x11-xserver-utils dbus-x11 i3 alacritty git sudo \
  greetd tuigreet \
  rofi polybar picom feh \
  lxappearance gnome-themes-extra adwaita-icon-theme \
  qt5ct qt6ct adwaita-qt adwaita-qt6 \
  pipewire pipewire-pulse wireplumber pamixer pavucontrol playerctl \
  network-manager network-manager-gnome \
  mate-polkit gnome-keyring gvfs gvfs-backends udisks2 \
  thunar thunar-archive-plugin unzip \
  flameshot maim xclip \
  arandr brightnessctl upower tlp htop xdg-utils

```

## Post-Install

### 1. Aktifkan service sistem

```
sudo systemctl enable NetworkManager tlp

```

### 2. Aktifkan greetd + tuigreet

Jalankan `setup-greetd.sh` untuk menulis konfigurasi tuigreet dengan warna dasar ungu, menonaktifkan `getty` di TTY1, dan mengaktifkan greetd:

```
./setup-greetd.sh
```

### 3. Aktivasi Tema Adwaita

- **GTK 2/3 & Ikon:** Jalankan `lxappearance`, pilih `Adwaita` (atau `Adwaita-dark`) dan ikon `Adwaita`.

- **GTK 4 / libadwaita (dark):**

  ```
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'

  ```

- **Qt:** Tambahkan ke `/etc/environment`:

  ```
  QT_QPA_PLATFORMTHEME=qt5ct

  ```

  (Gunakan `qt6ct` sesuai kebutuhan, lalu pilih tema Adwaita di aplikasi `qt5ct`/`qt6ct`.)

### 4. Konfigurasi Git

Atur identitas untuk commit (global, berlaku untuk semua repo):

```
git config --global user.name "Nama Kamu"
git config --global user.email "email@contoh.com"

```

Verifikasi:

```
git config --global --list

```

### 5. Hide GNU GRUB (Boot Langsung)

Sembunyikan menu GRUB dan boot langsung ke sistem (tekkan `Shift`/`Esc` saat boot untuk menampilkan menu bila perlu):

```
sudo nano /etc/default/grub
```

Ubah/tambahkan baris berikut:

```
GRUB_TIMEOUT=0
GRUB_TIMEOUT_STYLE=hidden
GRUB_CMDLINE_LINUX_DEFAULT="quiet"
```

Terapkan perubahan:

```
sudo update-grub
```