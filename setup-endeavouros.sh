#!/usr/bin/env bash
set -euo pipefail

# Post-install setup untuk EndeavourOS (Dual Boot, 20 GB RAM, 35 GB SSD + HDD Data)
# Jalankan setelah berhasil masuk ke EndeavourOS:
#   chmod +x setup-endeavouros.sh && ./setup-endeavouros.sh

if [[ "${EUID}" -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa (akan minta sudo saat perlu)."
  exit 1
fi

ask() {
  local prompt="$1"
  local reply=""
  read -r -p "${prompt} [y/N]: " reply
  [[ "${reply}" =~ ^[yY]$ ]]
}

echo "=== [1/6] Update sistem EndeavourOS ==="
sudo pacman -Syu --noconfirm

echo "=== [2/6] Install tool dasar coding & dual boot ==="
sudo pacman -S --needed --noconfirm \
  git \
  base-devel \
  curl \
  wget \
  unzip \
  zip \
  ntfs-3g \
  pacman-contrib \
  btop \
  fastfetch \
  zram-generator

echo "=== [3/6] Aktifkan auto-clean cache pacman (biar SSD 35 GB tetap lega) ==="
sudo systemctl enable --now paccache.timer

echo "=== [4/6] Konfigurasi zram (kompresi RAM) ==="
sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
EOF
sudo systemctl daemon-reload
sudo systemctl start /dev/zram0 || true

echo "=== [5/6] Install & aktifkan Docker Engine (native, jauh lebih ringan dari Docker Desktop) ==="
if ask "Install Docker Engine & docker-compose sekarang?"; then
  sudo pacman -S --needed --noconfirm docker docker-compose docker-buildx
  sudo systemctl enable --now docker
  sudo usermod -aG docker "${USER}"
  echo "Docker aktif. Setelah reboot/re-login, docker bisa jalan tanpa sudo."
fi

echo "=== [6/6] Aplikasi opsional ==="
if ask "Install Visual Studio Code (dari AUR via yay)?"; then
  yay -S --needed --noconfirm visual-studio-code-bin
fi

if ask "Install Node.js LTS & npm?"; then
  sudo pacman -S --needed --noconfirm nodejs-lts-iron npm
fi

if ask "Install Python + pip + venv tools?"; then
  sudo pacman -S --needed --noconfirm python python-pip python-virtualenv
fi

echo ""
echo "=== Daftar Partisi NTFS yang Terdeteksi (Windows-SSD / HDD Data) ==="
lsblk -f | grep -E "NAME|ntfs" || true
echo ""
echo "Catatan mount HDD Data otomatis:"
echo "  1. Catat UUID partisi NTFS HDD Data di atas."
echo "  2. Buat folder mount: sudo mkdir -p /mnt/data"
echo "  3. Tambah ke /etc/fstab (ganti UUID_HDD dengan UUID asli):"
echo "     UUID=UUID_HDD  /mnt/data  ntfs3  defaults,uid=1000,gid=1000,nofail  0  0"
echo "  4. Uji tanpa reboot: sudo mount -a"
echo ""
echo "Selesai! Disarankan REBOOT agar grup docker dan zram berjalan penuh."
