# Debian 13 (Trixie) i3-wm Setup (Tanpa DE & DM)

Daftar paket siap pakai untuk penggunaan harian pada Debian 13 netinst tanpa Desktop Environment, dengan greetd + tuigreet sebagai display manager ringan, tanpa paket font dan tanpa browser/viewer, dengan tema Adwaita.

## 1. Core & Session

- **X11 & Window Manager:** `xserver-xorg`, `xinit`, `x11-xserver-utils`, `dbus-x11`, `i3`

- **Terminal & Dasar:** `alacritty`, `git`, `sudo`

- **Login Manager:** `greetd`, `tuigreet`

## 2. Desktop, Tema Adwaita & Integrasi Sistem

- **Launcher, Bar & Tampilan:** `rofi`, `polybar`, `picom`, `feh`

- **Tema Adwaita & Qt:** `lxappearance`, `gnome-themes-extra`, `adwaita-icon-theme`, `qt5ct`, `qt6ct`, `adwaita-qt`, `adwaita-qt6`

- **Audio:** `pipewire`, `pipewire-pulse`, `wireplumber`, `pamixer`, `pavucontrol`, `playerctl`, `easyeffects`, `calf-plugins`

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
  pipewire pipewire-pulse wireplumber pamixer pavucontrol playerctl easyeffects calf-plugins \
  network-manager network-manager-gnome \
  mate-polkit gnome-keyring gvfs gvfs-backends udisks2 \
  thunar thunar-archive-plugin unzip \
  flameshot maim xclip \
  arandr brightnessctl upower tlp htop xdg-utils

```

## Post-Install

### 1. Berpindah ke NetworkManager & aktifkan service

Interface di `/etc/network/interfaces` secara default *unmanaged* oleh NM, jadi backup konfigurasi lama, sisakan `lo`, pasang drop-in `managed=true`, aktifkan NM sebelum mematikan layanan lama, lalu masukkan user ke grup `netdev`:

```bash
sudo cp /etc/network/interfaces /etc/network/interfaces.bak
sudo tee /etc/network/interfaces > /dev/null <<'EOF'
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback
EOF

sudo mkdir -p /etc/NetworkManager/conf.d
printf '[ifupdown]\nmanaged=true\n' | sudo tee /etc/NetworkManager/conf.d/10-managed-ifupdown.conf

sudo systemctl enable --now NetworkManager
for svc in networking dhcpcd systemd-networkd; do
  systemctl is-enabled "$svc" >/dev/null 2>&1 && sudo systemctl disable --now "$svc" || true
done

sudo usermod -aG netdev "$USER"   # logout/login ulang
sudo systemctl enable --now tlp
nmcli device status               # tray nm-applet sudah autostart via i3/config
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

#### VS Code (`settings.json`)

Tambahkan konfigurasi berikut ke `~/.config/Code/User/settings.json` (gabungkan dengan pengaturan yang sudah ada):

```jsonc
{
  "git.enableSmartCommit": true,
  "git.inputValidationLength": 72,
  "git.inputValidationSubjectLength": 50,
  "git.confirmSync": true,
  "github.copilot.chat.commitMessageGeneration.instructions": [
    {
      "text": "Follow Conventional Commits strictly: <type>(<scope>): <description>."
    },
    {
      "text": "Allowed types: feat, fix, docs, style, refactor, perf, test, chore, ci, build."
    },
    {
      "text": "Use lowercase for type and scope, imperative mood, no trailing period, and keep subject under 50 characters."
    },
    {
      "text": "Add a concise bulleted body explaining what and why if changes span multiple files."
    }
  ]
}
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

### 6 Migrasi ifupdown ke NetworkManager — Debian 13

**1. Backup**
```bash
sudo cp -a /etc/network/interfaces /root/interfaces.bak-ifupdown
sudo cp -a /etc/NetworkManager/NetworkManager.conf /root/NetworkManager.conf.bak
sudo cp -a /etc/resolv.conf /root/resolv.conf.bak
```

**2. Buat profil NM untuk Ethernet** (jangan di-`up` dulu, device masih *unmanaged*)
```bash
sudo nmcli connection add type ethernet ifname enp0s31f6 con-name wired-enp0s31f6 \
  ipv4.method auto ipv6.method auto autoconnect yes
```

**3. Ubah `/etc/NetworkManager/NetworkManager.conf`** menjadi hanya:
```ini
[main]
plugins=keyfile
```
Hapus baris `managed=false` dan section `[ifupdown]`.

**4. Matikan ifupdown**
```bash
sudo systemctl disable --now networking.service
```

**5. Restart NetworkManager**
```bash
sudo systemctl restart NetworkManager
```

**6. (Opsional) Hubungkan WiFi**
```bash
nmcli device wifi connect <SSID> password '<password>'
```

**7. Uji reboot, lalu bersih-bersih (opsional)**
```bash
sudo reboot          # setelah login, ulangi verifikasi di bawah
sudo apt purge ifupdown
```

## Verifikasi Berhasil

```bash
nmcli device status   # enp0s31f6 harus "connected", bukan "unmanaged"
ip route              # default via gateway terisi
cat /etc/resolv.conf  # sekarang ditulis NM
ping -c2 debian.org   # harus berhasil
```

## Rollback

Restore 3 file backup Langkah 1, lalu:
```bash
sudo systemctl enable --now networking.service
sudo systemctl restart NetworkManager
```
