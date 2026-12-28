# Panduan Lanjutan Install EndeavourOS (Checklist Siap Pakai)

Ringkasan langkah praktis setelah:
- `E:\endeavouros.iso` (`3.63 GB`) sudah siap di partisi FAT32 `EOS_ISO`
- **Grub2Win** sudah terpasang di `D:\grub2` dengan entry **`EndeavourOS Live ISO`** (`Custom Code`)
- Fast Startup & `pagefile.sys` sudah dimatikan sementara

---

## 0. Pastikan Dekripsi BitLocker `C:` Sudah 0.0% (Wajib Sebelum Restart)

Buka PowerShell Admin:

```powershell
manage-bde -off C:
```

Cek progresnya tiap 1–2 menit:

```powershell
manage-bde -status C:
```

Tunggu sampai muncul:
- `Conversion Status: Fully Decrypted`
- `Percentage Encrypted: 0.0%`

> Jangan restart sebelum mencapai `0.0%`. Setelah `0.0%`, restart laptop → masuk BIOS (`F2`/`F10`/`F12`/`Esc`/`Del`) → set **Secure Boot = Disabled** → Save & Exit → pilih **`EndeavourOS Live ISO`** di menu Grub2Win.

---

## 1. Di Dalam EndeavourOS Live Desktop

1. **Sambungkan ke Wi-Fi** (ikon jaringan di pojok kanan bawah).
2. Buka **KDE Partition Manager** (atau **GParted**):
   - Pilih partisi **`Windows-SSD`** (~236 GB, NTFS).
   - Klik kanan → **Resize/Move**.
   - Kurangi ukurannya sebesar **`35840` MiB (35 GB)** → klik **Apply**.
   - Biarkan ruang 35 GB tersebut sebagai **Unallocated**, lalu tutup KDE Partition Manager.
3. Klik **`Start the Installer`** (Calamares) → pilih **`Online`**.
4. Pengaturan installer:
   - **Region / Keyboard**: `Asia/Jakarta`, `US`.
   - **Desktop Environment**: **`KDE Plasma`** *(banyak widget, modern, RAM idle ± 0.8–1.2 GB)*.
   - **Partisi**:
     - Cara mudah: pilih **`Install alongside`** → arahkan ke ruang **Unallocated 35 GB** di SSD.
     - Cara manual: buat partisi **`ext4`** mount **`/`** pada 35 GB SSD, dan mount partisi EFI Windows (~100–500 MB FAT32) ke **`/efi`** (systemd-boot) atau **`/boot/efi`** (GRUB) — **JANGAN centang Format!**
   - Buat **username & password** → cek halaman **Summary** → klik **`Install`**.
5. Setelah selesai → **Restart** → pilih **EndeavourOS** di menu boot.

---

## 2. Setelah Masuk EndeavourOS yang Sudah Terpasang

Buka **Terminal**, lalu jalankan:

```bash
git clone https://github.com/Boerhan06/my-linuk.git
cd my-linuk
sed -i 's/\r$//' setup-endeavouros.sh
chmod +x setup-endeavouros.sh
./setup-endeavouros.sh
```

Script ini akan:
- Update sistem (`pacman -Syu`)
- Install tool dasar (`git`, `base-devel`, `ntfs-3g`, `btop`, `fastfetch`, `pacman-contrib`, `zram-generator`)
- Mengaktifkan **`paccache.timer`** (auto-clean cache biar SSD 35 GB tetap lega)
- Mengaktifkan **`zram`** (kompresi RAM `zstd`, 10 GB)
- Menawarkan `[y/N]` untuk install **Docker Engine**, **VS Code**, **Node.js LTS**, dan **Python**

---

## 3. Mount HDD `Data` Secara Otomatis

Cek UUID partisi NTFS:

```bash
lsblk -f | grep -E "NAME|ntfs"
```

Catat **UUID** milik HDD `Data`, lalu jalankan *(ganti `UUID_HDD_KAMU`)*:

```bash
sudo mkdir -p /mnt/data
echo 'UUID=UUID_HDD_KAMU  /mnt/data  ntfs3  defaults,uid=1000,gid=1000,nofail  0  0' | sudo tee -a /etc/fstab
sudo mount -a
ls -la /mnt/data
sudo reboot
```

*(Setelah reboot, cek `df -h /`, `free -h`, dan `docker --version`.)*

---

## 4. Saat Nanti Kembali ke Windows (Cukup Sekali)

1. Nyalakan lagi `pagefile` Windows di **PowerShell Admin**:
   ```powershell
   $cs = Get-CimInstance -ClassName Win32_ComputerSystem
   Set-CimInstance -InputObject $cs -Property @{AutomaticManagedPagefile = $true}
   ```
2. Jika EndeavourOS sudah berjalan normal, partisi sementara **`EOS_ISO` (5 GB)** di HDD boleh dihapus lewat **`diskmgmt.msc`**, lalu klik kanan **`Data` (D:)** → **Extend Volume** untuk menggabungkan 5 GB tersebut kembali.
