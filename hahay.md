
### A. Di Windows — Buka PowerShell **Run as Administrator**

**1. Cek disk, partisi, & BitLocker:**
```powershell
powershell -ExecutionPolicy Bypass -File "d:\Projek\2027\my-linuk\prep-windows.ps1"
```
*(Kalau BitLocker `On`, catat recovery key atau matikan dulu. Kalau ditanya matikan Fast Startup, ketik `y`.)*

**2. Pastikan Fast Startup / Hibernation benar-benar mati:**
```powershell
powercfg /h off
```

**3. Shrink `Windows-SSD` 35 GB (biar jadi Unallocated buat Linux):**
```powershell
$p = Get-Partition -DriveLetter C
$newSize = $p.Size - 35GB
Resize-Partition -DriveLetter C -Size $newSize
```
*(Ganti `C` kalau `Windows-SSD` kamu bukan drive `C`. Cek dulu lewat hasil langkah 1.)*

**4. Shrink HDD `Data` 5 GB + bikin partisi `FAT32` label `EOS_ISO`:**
```powershell
$d = Get-Partition -DriveLetter D
Resize-Partition -DriveLetter D -Size ($d.Size - 5GB)
New-Partition -DiskNumber $d.DiskNumber -UseMaximumSize -AssignDriveLetter | Format-Volume -FileSystem FAT32 -NewFileSystemLabel "EOS_ISO" -Confirm:$false
```
*(Ganti `D` kalau HDD `Data` kamu bukan drive `D`. Cek huruf drive barunya, misal `E`.)*

**5. Copy file ISO EndeavourOS ke `E:\endeavouros.iso`:**
```powershell
Copy-Item "C:\Users\$env:USERNAME\Downloads\EndeavourOS*.iso" "E:\endeavouros.iso"
Test-Path "E:\endeavouros.iso"
```
*(Ganti `E:` kalau huruf drive `EOS_ISO` kamu beda. Harus muncul `True`.)*

---

### B. Setting Grub2Win & Install *(GUI — gak bisa lewat script)*
1. Install & buka **Grub2Win** → **Manage Boot Menu** → **Add A New Entry** → **Type: `Custom`** → **Title: `EndeavourOS Live ISO`** → klik **Edit Custom Code**.
2. Copas isi file [grub2win-endeavouros.cfg](file:///d:/Projek/2027/my-linuk/grub2win-endeavouros.cfg) *(bisa langsung copas ke clipboard pakai perintah ini di PowerShell)*:
   ```powershell
   Get-Content "d:\Projek\2027\my-linuk\grub2win-endeavouros.cfg" | Set-Clipboard
   ```
3. Simpan → **Apply** → **OK**.
4. **Restart** → masuk **BIOS** → matikan **Secure Boot** → di menu **Grub2Win** pilih **`EndeavourOS Live ISO`**.
5. Di installer **Calamares**: pilih **Online** → **KDE Plasma** → arahkan ke **Unallocated Space 35 GB** di SSD → **Install** → **Restart**.

---

### C. Setelah Masuk EndeavourOS — Buka Terminal

**1. Clone repo & jalankan setup otomatis:**
```bash
git clone https://github.com/Boerhan06/my-linuk.git
cd my-linuk
sed -i 's/\r$//' setup-endeavouros.sh
chmod +x setup-endeavouros.sh
./setup-endeavouros.sh
```
*(Akan minta password `sudo`, lalu tanya `[y/N]` buat Docker, VS Code, Node.js, Python.)*

**2. Mount otomatis HDD `Data`:**
```bash
lsblk -f | grep -E "NAME|ntfs"
```
Lihat **UUID** milik HDD `Data`, lalu jalankan *(ganti `UUID_HDD_KAMU`)*:
```bash
sudo mkdir -p /mnt/data
echo 'UUID=UUID_HDD_KAMU  /mnt/data  ntfs3  defaults,uid=1000,gid=1000,nofail  0  0' | sudo tee -a /etc/fstab
sudo mount -a
ls -la /mnt/data
```

**3. Reboot sekali biar `docker` & `zram` aktif penuh:**
```bash
sudo reboot
```

---

### D. Cek Setelah Reboot (opsional)
```bash
df -h /          # cek sisa ruang SSD 35 GB
free -h          # cek RAM & zram
docker --version # cek Docker native jalan tanpa sudo
```

Kalau sudah aman, partisi sementara **`EOS_ISO` (5 GB)** di HDD boleh dihapus lewat Disk Management Windows dan digabung balik ke HDD `Data`.