# Debian 13 (Trixie) i3-wm Setup (Tanpa DE & DM)

Daftar paket siap pakai untuk penggunaan harian pada Debian 13 netinst tanpa Desktop Environment, tanpa Display Manager, tanpa paket font, dan tanpa browser/viewer, dengan tema Adwaita.

## 1. Core & Session

* **X11 & Window Manager:** `xserver-xorg`, `xinit`, `x11-xserver-utils`, `dbus-x11`, `i3`

* **Terminal & Dasar:** `alacritty`, `git`, `sudo`

## 2. Desktop, Tema Adwaita & Integrasi Sistem

* **Launcher, Bar & Tampilan:** `rofi`, `polybar`, `picom`, `feh`

* **Tema Adwaita & Qt:** `lxappearance`, `gnome-themes-extra`, `adwaita-icon-theme`, `qt5ct`, `qt6ct`, `adwaita-qt`, `adwaita-qt6`

* **Audio:** `pipewire`, `pipewire-pulse`, `wireplumber`, `pamixer`, `pavucontrol`, `playerctl`

* **Network & Bluetooth:** `network-manager`

* **Auth & Automount:** `mate-polkit`, `gnome-keyring`, `gvfs`, `gvfs-backends`, `udisks2`

## 3. Utilitas Harian

* **File & Archive:** `thunar`, `thunar-archive-plugin`, `file-roller`, `unzip`, `p7zip-full`, `rsync`

* **Screenshot & Clipboard:** `flameshot`, `maim`, `xclip`

* **Display, Power & Monitor:** `arandr`, `brightnessctl`, `acpi`, `upower`, `tlp`, `htop`, `xdg-utils`

## Instalasi Otomatis (disarankan)

Gunakan `install.sh` untuk memasang semua paket, membuat symlink konfigurasi, mengaktifkan layanan, dan menyiapkan auto-start i3:

```
./install.sh
```

Script akan meminta konfirmasi dan memakai `sudo` untuk instalasi paket serta pengaktifan layanan.

---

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
  rofi polybar picom feh \
  lxappearance gnome-themes-extra adwaita-icon-theme qt5ct qt6ct adwaita-qt adwaita-qt6 \
  pipewire pipewire-pulse wireplumber pamixer pavucontrol playerctl \
  network-manager \
  mate-polkit gnome-keyring gvfs gvfs-backends udisks2 \
  thunar thunar-archive-plugin file-roller unzip p7zip-full rsync \
  flameshot maim xclip \
  arandr brightnessctl acpi upower tlp htop xdg-utils

```

*(Catatan: cek ketersediaan `adwaita-qt6` di mirror Trixie lokal jika tidak ditemukan.)*

## Post-Install

### 1. Aktifkan service sistem

```
sudo systemctl enable NetworkManager bluetooth tlp

```

### 2. Start i3 tanpa Display Manager

Buat file `~/.xinitrc`:

```
echo "exec i3" > ~/.xinitrc

```

Agar langsung masuk ke i3 setelah login di TTY1, tambahkan ke `~/.bash_profile` (atau `~/.profile`):

```
if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" -eq 1 ]; then
  exec startx
fi

```

*(Jika menggunakan zsh, taruh blok tersebut di `~/.zprofile`. Untuk masuk manual tanpa auto-start, gunakan `startx`.)*

### 3. Aktivasi Tema Adwaita

* **GTK 2/3 & Ikon:** Jalankan `lxappearance`, pilih `Adwaita` (atau `Adwaita-dark`) dan ikon `Adwaita`.

* **GTK 4 / libadwaita (dark):**

  ```
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
  
  ```

* **Qt:** Tambahkan ke `/etc/environment`:

  ```
  QT_QPA_PLATFORMTHEME=qt5ct
  
  ```

  (Gunakan `qt6ct` sesuai kebutuhan, lalu pilih tema Adwaita di aplikasi `qt5ct`/`qt6ct`.)