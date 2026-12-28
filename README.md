# Panduan Dual Boot EndeavourOS (Windows + Linux)

Panduan lengkap instalasi **dual boot EndeavourOS** berdampingan dengan Windows, khusus untuk konfigurasi:
- **RAM**: 20 GB
- **SSD (`Windows-SSD`)**: ~236 GB — dialokasikan **35 GB** untuk root Linux (`/`)
- **HDD (`Data`)**: ~465 GB — dipakai bersama untuk menyimpan data besar, backup, dan arsip *(plus pinjam 5 GB sementara untuk ISO EndeavourOS jika pakai metode tanpa USB)*
- **Tujuan**: Ngoding harian, Docker native, dan banyak tab browser dengan penggunaan RAM & ruang SSD yang efisien

## Ringkasan Alur (Metode Tanpa USB / Grub2Win)

1. Jalankan `prep-windows.ps1` (Admin) → cek BitLocker & matikan Fast Startup.
2. Shrink **SSD `Windows-SSD`** sebesar **35 GB** (`35840` MB) → biarkan **Unallocated**.
3. Shrink **HDD `Data`** sebesar **5 GB** (`5120` MB) → format **FAT32**, label **`EOS_ISO`**.
4. Taruh file ISO di root `EOS_ISO` dan rename jadi **`endeavouros.iso`**.
5. Install **Grub2Win** → tambah entry **Custom** → paste isi `grub2win-endeavouros.cfg`.
6. Restart → matikan **Secure Boot** di BIOS → pilih **`EndeavourOS Live ISO`** → install ke ruang **35 GB** di SSD.
7. Masuk EndeavourOS → jalankan `setup-endeavouros.sh` → reboot → mount HDD `Data`.
8. *(Opsional)* Hapus partisi sementara `EOS_ISO` (5 GB) dan kembalikan ke HDD `Data`.

## Isi Repository

| File | Fungsi |
| :--- | :--- |
| [`prep-windows.ps1`](./prep-windows.ps1) | Cek disk/partisi, ruang kosong, status BitLocker, dan opsi mematikan Fast Startup / Hibernation di Windows |
| [`grub2win-endeavouros.cfg`](./grub2win-endeavouros.cfg) | Custom menu entry **Grub2Win** untuk boot ISO EndeavourOS **tanpa flashdisk USB** |
| [`setup-endeavouros.sh`](./setup-endeavouros.sh) | Script post-install EndeavourOS: update sistem, tool dasar coding, `zram`, `paccache.timer`, Docker opsional, VS Code/Node/Python opsional |
| [`README.md`](./README.md) | Panduan langkah demi langkah dari Windows sampai siap ngoding |

---

## Prasyarat

- **Flashdisk USB** minimal **4 GB** *(opsional — tidak perlu jika memakai Opsi A / Grub2Win)*.
- **Koneksi internet** saat proses instalasi EndeavourOS (mode Online Installer agar bisa langsung memilih KDE Plasma & paket terbaru).
- **Backup data penting** sebelum mengubah ukuran partisi.
- Pastikan laptop terhubung ke **charger**.

---

## Tahap 1: Persiapan di Windows

### 1.1 Jalankan `prep-windows.ps1`
Buka **PowerShell sebagai Administrator**, lalu jalankan:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\Projek\2027\my-linuk\prep-windows.ps1"
```

Script ini akan:
1. Menampilkan daftar disk, partisi, dan ruang kosong tiap drive.
2. Mengecek status **BitLocker**.
   > [!IMPORTANT]
   > Jika BitLocker berstatus `On` / `Encrypted`, **catat recovery key** atau **suspend / matikan BitLocker** terlebih dahulu sebelum shrink partisi atau masuk BIOS.
3. Menawarkan untuk mematikan **Fast Startup & Hibernation** (`powercfg /h off`).
   - Pilih **`y`** (wajib) supaya partisi `Windows-SSD` dan HDD `Data` tidak terkunci *read-only* atau rawan korup saat diakses dari Linux.

### 1.2 Kecilkan Partisi SSD Sebesar 35 GB
1. Tekan `Win + X` → pilih **Disk Management** (atau jalankan `diskmgmt.msc`).
2. Klik kanan partisi **`Windows-SSD`** → pilih **Shrink Volume...**
3. Pada kolom *Enter the amount of space to shrink in MB*, masukkan:
   ```text
   35840
   ```
   *(35 GB = 35 × 1024 MB)*
4. Klik **Shrink**.
5. Biarkan hasil ruang kosong tersebut berstatus **`Unallocated Space`**. **Jangan** dibuat partisi baru atau diformat di Windows.

---

## Tahap 2: Siapkan Media Boot EndeavourOS

Download ISO terbaru dari situs resmi: <https://endeavouros.com>

Kamu bisa pilih **salah satu** metode di bawah ini:

### Opsi A — Tanpa Flashdisk USB (Grub2Win + Partisi ISO FAT32)
1. Buka **Disk Management** (`diskmgmt.msc`).
2. Klik kanan partisi **HDD `Data`** *(lebih aman daripada ambil dari SSD)* → pilih **Shrink Volume...** → masukkan **`5120`** (5 GB).
3. Klik kanan ruang **Unallocated 5 GB** yang baru muncul → **New Simple Volume**:
   - File system: **`FAT32`**
   - Volume label: **`EOS_ISO`**
   - Beri huruf drive (mis. `E:`).
4. Salin file ISO EndeavourOS ke **root** partisi `EOS_ISO` tersebut, lalu **rename** menjadi:
   ```text
   endeavouros.iso
   ```
   *(pastikan lokasinya jadi `E:\endeavouros.iso`, jangan di dalam subfolder)*
5. Download dan install **Grub2Win** di Windows (dari SourceForge / situs resmi Grub2Win).
6. Buka **Grub2Win** → klik **Manage Boot Menu** → **Add A New Entry**:
   - **Type**: **`Custom`** *(Custom Code)*
   - **Title**: `EndeavourOS Live ISO`
   - Klik **Edit Custom Code**, lalu salin seluruh isi file [`grub2win-endeavouros.cfg`](./grub2win-endeavouros.cfg).
7. Simpan → **Apply** → **OK**.

> [!TIP]
> Setelah EndeavourOS berhasil terpasang dan booting normal, kamu bisa menghapus partisi `EOS_ISO` (5 GB) dan mengembalikannya ke HDD `Data` lewat Disk Management.

### Opsi B — Pakai Flashdisk USB (Paling Aman & Sederhana)
- **Rufus** *(Windows)*: pilih ISO EndeavourOS, *Partition scheme* `GPT`, *Target system* `UEFI (non CSM)`. Saat diminta mode tulis, pilih **DD Image mode**.
- **Ventoy** *(paling praktis)*: install Ventoy ke USB, lalu cukup copy file `.iso` ke dalam flashdisk.

---

## Tahap 3: Pengaturan BIOS / UEFI

1. Restart laptop dan masuk ke **BIOS/UEFI** (umumnya tombol `F2`, `F10`, `F12`, `Esc`, atau `Del` tergantung merek laptop).
2. Pastikan pengaturan berikut:
   - **Secure Boot**: **`Disabled`**
   - **Boot Mode**: **`UEFI`**
   - **SATA Mode** *(jika ada opsi)*: **`AHCI`** *(jangan ubah dari RAID/RST ke AHCI secara sembarangan tanpa panduan khusus jika Windows sudah terpasang dengan RST, karena Windows bisa gagal boot)*
3. Simpan perubahan lalu:
   - Jika pakai **Opsi A (Grub2Win)**: biarkan boot normal, lalu di menu **Grub2Win** pilih **`EndeavourOS Live ISO`**.
   - Jika pakai **Opsi B (USB)**: masuk ke **Boot Menu** dan pilih **USB Flashdisk** kamu.

---

## Tahap 4: Instalasi EndeavourOS (Calamares)

1. Setelah masuk ke Live Desktop EndeavourOS, sambungkan ke **Wi-Fi / LAN**.
2. Klik **Start the Installer** → pilih **Online**.
3. Pengaturan utama:
   - **Region & Keyboard**: sesuaikan (mis. `Asia/Jakarta`, keyboard `US`).
   - **Desktop Environment**: pilih **KDE Plasma** *(tampilan modern, halus, dan ringan — RAM idle ± 0.8–1.2 GB)*.
   - **Bootloader**: biarkan default (`systemd-boot` atau `GRUB` — jika ingin deteksi dual boot Windows otomatis yang mudah, `GRUB` + `os-prober` juga nyaman).
4. **Bagian Partisi (paling penting!)**:
   - **Opsi paling aman**: pilih **Install alongside** lalu arahkan slider/ruang ke **Unallocated Space 35 GB** di SSD.
   - **Opsi manual (Manual partitioning)**:
     - Pilih **Unallocated Space 35 GB** di **SSD** → klik **Create**:
       - Size: penuh (~35 GB)
       - File system: **`ext4`** (atau `btrfs`)
       - Mount point: **`/`**
     - Untuk partisi **EFI System Partition (FAT32)** milik Windows yang sudah ada (~100–500 MB): pilih → klik **Edit** → set Mount point ke **`/efi`** (untuk `systemd-boot`) atau **`/boot/efi`** (untuk `GRUB`). **Jangan centang Format!**
     - **Jangan sentuh** partisi `Windows-SSD` maupun HDD `Data`.
5. Buat username & password → cek halaman **Summary** sekali lagi → klik **Install**.
6. Setelah selesai, restart dan **cabut flashdisk USB** saat diminta.

---

## Tahap 5: Post-Install Setup (`setup-endeavouros.sh`)

Setelah berhasil masuk ke desktop EndeavourOS:

1. Salin `setup-endeavouros.sh` (atau `git clone` repo ini) ke folder home kamu.
2. Jalankan di terminal (**jangan pakai `sudo`** di depan script):
   ```bash
   chmod +x setup-endeavouros.sh && ./setup-endeavouros.sh
   ```

Apa saja yang dilakukan script ini:
- Update seluruh sistem (`pacman -Syu`).
- Install tool dasar: `git`, `base-devel`, `curl`, `wget`, `unzip`, `zip`, `ntfs-3g`, `pacman-contrib`, `btop`, `fastfetch`, `zram-generator`.
- Mengaktifkan **`paccache.timer`** untuk membersihkan cache paket lama secara otomatis agar SSD **35 GB** tidak cepat penuh.
- Mengonfigurasi **`zram`** (`/etc/systemd/zram-generator.conf`) sebesar **`ram / 2`** (10 GB kompresi `zstd`) supaya buka banyak tab browser + IDE tetap mulus.
- Prompt interaktif `[y/N]` untuk:
  - **Docker Engine + Docker Compose + Buildx** *(native, tanpa VM/WSL2, jauh lebih ringan dari Docker Desktop di Windows)*
  - **Visual Studio Code** (via `yay`)
  - **Node.js LTS & npm**
  - **Python + pip + virtualenv**
- Menampilkan daftar UUID partisi NTFS untuk membantu setup mount HDD `Data`.

3. **Reboot sekali** setelah script selesai agar grup `docker` dan `zram` aktif penuh.

---

## Tahap 6: Mount Permanen HDD `Data` & Akses File Windows

> [!NOTE]
> File **arsip, backup, media, dokumen besar** cocok disimpan di **HDD `Data`**.
> Untuk **repo coding aktif** (terutama yang memakai `node_modules`, symlink, atau `.git` Linux), simpan di partisi Linux (`~/` di SSD) agar cepat dan bebas masalah permission NTFS.

1. Cek UUID partisi HDD `Data`:
   ```bash
   lsblk -f | grep -E "NAME|ntfs"
   ```
2. Buat folder tujuan mount:
   ```bash
   sudo mkdir -p /mnt/data
   ```
3. Edit `/etc/fstab` (`sudo nano /etc/fstab`), lalu tambahkan baris berikut di paling bawah (ganti `UUID_HDD` dengan UUID asli HDD `Data`):
   ```text
   UUID=UUID_HDD  /mnt/data  ntfs3  defaults,uid=1000,gid=1000,nofail  0  0
   ```
   *(Opsi `nofail` memastikan Linux tetap bisa boot normal meski ada masalah mount.)*
4. Uji tanpa reboot:
   ```bash
   sudo mount -a
   ls -la /mnt/data
   ```

---

## Tahap 7: Tips Menjaga SSD 35 GB & Docker

- **Cek pemakaian disk**:
  ```bash
  df -h /
  ```
- **Bersihkan cache paket manual** (selain auto-clean `paccache.timer`):
  ```bash
  sudo paccache -r
  ```
- **Bersihkan image/container Docker yang tidak terpakai**:
  ```bash
  docker system prune -af
  ```
- **Jika nanti Docker memakan terlalu banyak ruang SSD**, kamu bisa memindahkan `data-root` Docker ke HDD `Data` (catatan: I/O agak lebih pelan dari SSD):
  ```json
  // /etc/docker/daemon.json
  {
    "data-root": "/mnt/data/docker"
  }
  ```
  Lalu restart service: `sudo systemctl restart docker`.

---

## Tahap 8: Troubleshooting Singkat

### Khusus Grub2Win (Tanpa USB)
- **Error `file '/endeavouros.iso' not found`**:
  Pastikan nama file persis **`endeavouros.iso`** (huruf kecil semua, tidak dobel `.iso.iso`) dan ditaruh langsung di **root** partisi FAT32 `EOS_ISO` (bukan di dalam folder).
- **Error `Waiting 30 seconds for device /dev/disk/by-uuid/...` atau `device did not show up`**:
  Biasanya karena partisi `EOS_ISO` bukan FAT32, atau Fast Startup di Windows belum mati. Pastikan formatnya **`FAT32`**, jalankan `powercfg /h off` di PowerShell Admin, lalu **Shut down** penuh.
- **Menu Grub2Win tidak muncul saat restart**:
  Masuk ke BIOS → **Boot Order / Boot Priority** → pastikan **Grub2Win EFI** ada di urutan paling atas (atau pilih lewat Boot Menu `F12`/`F11`/`Esc`), dan pastikan **Secure Boot = Disabled**.
- **Gagal masuk installer karena GPU (layar hitam)**:
  Pada baris `linux (loop)...` di entry Grub2Win, coba ganti `driver=free` menjadi `driver=nonfree` (untuk NVIDIA) atau tambahkan `nomodeset` di ujung baris.

### Umum (Setelah Terpasang)
- **Partisi Windows / HDD hanya *read-only* di Linux**:
  Boot kembali ke Windows, pastikan Fast Startup/Hibernation benar-benar mati (`powercfg /h off` di PowerShell Admin), lalu lakukan **Shut down** penuh (bukan Sleep/Hibernate).
- **Menu Windows tidak muncul saat boot**:
  Pastikan kamu masuk ke Boot Menu UEFI laptop (`F12`/`F11`/`Esc`) untuk memilih *Windows Boot Manager*, atau aktifkan `os-prober` di GRUB lalu jalankan `sudo grub-mkconfig -o /boot/grub/grub.cfg`.
- **Docker meminta `sudo`**:
  Pastikan kamu sudah **reboot / logout-login ulang** setelah script menambahkan user ke grup `docker`. Cek dengan perintah `groups`.
