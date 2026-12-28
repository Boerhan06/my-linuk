# Persiapan Dual Boot Windows -> EndeavourOS (Read-Only + Disable Fast Startup)
# Jalankan di PowerShell (Run as Administrator jika ingin mematikan Fast Startup / Hibernation)

Write-Host "=== 1. Info Disk & Partisi Saat Ini ===" -ForegroundColor Cyan
Get-Disk | Select-Object Number, FriendlyName, MediaType, @{Name="SizeGB";Expression={[math]::Round($_.Size/1GB,2)}}, PartitionStyle | Format-Table -AutoSize
Get-Partition | Select-Object DiskNumber, PartitionNumber, DriveLetter, Type, @{Name="SizeGB";Expression={[math]::Round($_.Size/1GB,2)}} | Format-Table -AutoSize

Write-Host "=== 2. Info Ruang Kosong Volume ===" -ForegroundColor Cyan
Get-Volume | Where-Object { $_.DriveLetter } | Select-Object DriveLetter, FileSystemLabel, FileSystem, @{Name="FreeGB";Expression={[math]::Round($_.SizeRemaining/1GB,2)}}, @{Name="TotalGB";Expression={[math]::Round($_.Size/1GB,2)}} | Format-Table -AutoSize

Write-Host "=== 3. Status BitLocker (kalau aktif, wajib catat recovery key / suspend dulu) ===" -ForegroundColor Cyan
try {
    Get-BitLockerVolume | Select-Object MountPoint, ProtectionStatus, VolumeStatus | Format-Table -AutoSize
} catch {
    Write-Host "BitLocker cmdlet tidak tersedia / butuh Run as Administrator." -ForegroundColor Yellow
}

Write-Host ""
$ans = Read-Host "Matikan Fast Startup / Hibernation sekarang? (wajib agar NTFS aman diakses Linux) [y/N]"
if ($ans -match "^[yY]$") {
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "Gagal: buka PowerShell dengan 'Run as Administrator' untuk menjalankan powercfg." -ForegroundColor Red
    } else {
        powercfg /h off
        Write-Host "Selesai: Hibernation & Fast Startup dimatikan (powercfg /h off)." -ForegroundColor Green
    }
} else {
    Write-Host "Dilewati. Nanti jalankan manual sebagai Admin: powercfg /h off" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Langkah Berikutnya ===" -ForegroundColor Cyan
Write-Host "1. Buka 'diskmgmt.msc' -> klik kanan partisi Windows-SSD -> Shrink Volume -> masukkan 35840 (35 GB)."
Write-Host "   Biarkan hasilnya sebagai 'Unallocated Space' (jangan diformat di Windows)."
Write-Host "2. Download ISO EndeavourOS dari: https://endeavouros.com"
Write-Host "3. Flash ISO ke flashdisk pakai Rufus (mode DD) atau Ventoy."
Write-Host "4. Restart -> masuk BIOS -> matikan Secure Boot (dan pastikan SATA mode AHCI) -> boot dari USB."
Write-Host "5. Di installer Calamares, pilih 'Install alongside' atau 'Manual partitioning' ke ruang 35 GB tadi."
