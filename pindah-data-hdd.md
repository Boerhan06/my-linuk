# Panduan Mengatasi SSD Linux (35 GB) Penuh & Pindah Data ke HDD (`D:`)

Panduan ini dibuat untuk kondisi partisi kamu saat ini:
- **SSD (`Windows-SSD` + Linux `/`)**: Linux punya **35 GB**
- **HDD `Data` (`D:`, NTFS)**: sisa **~206 GB**
- **HDD `EOS_ISO` (`E:`, FAT32)**: **5 GB** *(sudah tidak dipakai setelah EndeavourOS berhasil terpasang)*

> [!IMPORTANT]
> **Aturan penting NTFS vs `ext4`:**
> - **File biasa** (`Downloads`, `Videos`, `Documents`, `Pictures`, arsip, backup) → **aman** dipindah langsung ke **Disk `D:` (NTFS)** di `/mnt/data`.
> - **Docker (`/var/lib/docker`), `node_modules`, cache aplikasi Linux, atau `/home`** → **JANGAN** ditaruh di NTFS (`D:`) karena Docker (`overlay2`) dan permission/symlink Linux akan error di NTFS. Gunakan **Opsi 2 (partisi `ext4` di HDD)** untuk ini.

---

## 1. Cek Apa yang Paling Makan Ruang di SSD 35 GB (di EndeavourOS)

Buka terminal di EndeavourOS:

```bash
df -h /
sudo du -xh --max-depth=2 / 2>/dev/null | sort -hr | head -n 20
du -xh --max-depth=1 ~ 2>/dev/null | sort -hr | head -n 15
```

---

## 2. Bersihkan Cache & Sampah Aman (Biasanya Langsung Lega 3–10 GB)

```bash
sudo paccache -rk1                  # hapus cache pacman lama (sisakan 1 versi)
yay -Sc --noconfirm                 # bersihkan cache build AUR/yay
sudo journalctl --vacuum-size=100M  # batasi log systemd maksimal 100 MB
rm -rf ~/.cache/thumbnails/*        # bersihkan thumbnail lama
docker system prune -af             # hapus image/container Docker nganggur (jika pakai Docker)
```

Cek lagi sisa ruang:
```bash
df -h /
```

---

## 3. Opsi 1 — Pindah File Biasa ke Disk `D:` (NTFS `/mnt/data`)

### 3.1 Pastikan Disk `D:` sudah ter-mount ke `/mnt/data`
Cek dulu apakah `/mnt/data` sudah ada isinya:
```bash
ls -la /mnt/data
```

Jika belum ter-mount, cek UUID partisi `Data` (~460 GB, NTFS):
```bash
lsblk -f | grep -E "NAME|ntfs"
```
Lalu mount permanen *(ganti `UUID_HDD_DATA`)*:
```bash
sudo mkdir -p /mnt/data
echo 'UUID=UUID_HDD_DATA  /mnt/data  ntfs3  defaults,uid=1000,gid=1000,nofail  0  0' | sudo tee -a /etc/fstab
sudo mount -a
ls -la /mnt/data
```

### 3.2 Pindahkan `Downloads`, `Videos`, `Documents`, `Pictures` + Buat Symlink
Dengan symlink, semua aplikasi (browser, file manager, dll.) otomatis langsung menyimpan ke Disk `D:` tanpa makan SSD 35 GB:

```bash
mkdir -p /mnt/data/LinuxFiles/{Downloads,Videos,Documents,Pictures}

for dir in Downloads Videos Documents Pictures; do
  if [ -d "$HOME/$dir" ] && [ ! -L "$HOME/$dir" ]; then
    mv "$HOME/$dir"/* "/mnt/data/LinuxFiles/$dir/" 2>/dev/null || true
    rmdir "$HOME/$dir" && ln -s "/mnt/data/LinuxFiles/$dir" "$HOME/$dir"
    echo "Berhasil pindah & symlink: ~/$dir -> /mnt/data/LinuxFiles/$dir"
  fi
done
```

---

## 4. Opsi 2 — Buat Partisi `ext4` Khusus Linux di HDD (Untuk Docker, Project Coding, & Data Berat)

Gunakan opsi ini jika yang bikin SSD 35 GB cepat penuh adalah **Docker**, **repo coding (`node_modules`, `.venv`, build cache)**, atau aplikasi besar.

### 4.1 Siapkan Ruang Kosong di HDD (dari Windows — PowerShell Admin)
1. *(Opsional)* Hapus partisi sementara `E:` (`EOS_ISO`, 5 GB) yang sudah tidak diperlukan, lalu potong HDD `D:` misalnya **60 GB** (atau sesuaikan, mis. `80GB`):
   ```powershell
   # Hapus partisi sementara EOS_ISO (5 GB) jika sudah tidak dipakai
   Remove-Partition -DriveLetter E -Confirm:$false

   # Shrink D: sebesar 60 GB (biarkan jadi Unallocated Space)
   $d = Get-Partition -DriveLetter D
   Resize-Partition -DriveLetter D -Size ($d.Size - 60GB)
   ```
   *(Sekarang kamu punya ~65 GB ruang **Unallocated** di HDD.)*

### 4.2 Format `ext4` & Mount Permanen ke `/mnt/linux-hdd` (di EndeavourOS)
1. Buka **KDE Partition Manager** → pilih ruang **Unallocated (~65 GB)** di HDD (`ST500LM021` / `/dev/sda`) → **New**:
   - File system: **`ext4`**
   - Label: **`LINUX_HDD`**
   - Klik **OK** → **Apply**.
2. Cek UUID partisi `LINUX_HDD` yang baru dibuat:
   ```bash
   lsblk -f | grep -E "NAME|LINUX_HDD|ext4"
   ```
3. Mount permanen ke `/mnt/linux-hdd` *(ganti `UUID_EXT4_HDD`)*:
   ```bash
   sudo mkdir -p /mnt/linux-hdd
   echo 'UUID=UUID_EXT4_HDD  /mnt/linux-hdd  ext4  defaults,noatime,nofail  0  2' | sudo tee -a /etc/fstab
   sudo mount -a
   sudo chown -R "$USER:$USER" /mnt/linux-hdd
   df -h /mnt/linux-hdd
   ```

### 4.3 Pindahkan Docker ke `/mnt/linux-hdd/docker` (Biar SSD 35 GB Super Lega!)
```bash
sudo systemctl stop docker docker.socket
sudo mkdir -p /mnt/linux-hdd/docker

# Salin data Docker lama (jika sudah ada)
sudo rsync -aP /var/lib/docker/ /mnt/linux-hdd/docker/

# Arahkan Docker ke lokasi baru
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json >/dev/null <<'EOF'
{
  "data-root": "/mnt/linux-hdd/docker"
}
EOF

sudo systemctl start docker
docker info | grep "Docker Root Dir"
```
Jika `Docker Root Dir` sudah menampilkan **`/mnt/linux-hdd/docker`** dan semua container/image berjalan normal, baru hapus folder lama di SSD:
```bash
sudo rm -rf /var/lib/docker
df -h /
```

### 4.4 Pindahkan Folder Project Coding ke `/mnt/linux-hdd/projects` (Opsional)
```bash
mkdir -p /mnt/linux-hdd/projects
ln -s /mnt/linux-hdd/projects ~/projects
```
*(Sekarang semua project di `~/projects` tersimpan di HDD `ext4` yang lega dengan permission Linux asli, sementara sistem OS + VS Code + browser tetap super kencang di SSD 35 GB.)*
