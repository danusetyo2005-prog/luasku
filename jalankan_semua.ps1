# jalankan_semua.ps1 - BISA DILANJUTKAN: langkah yang sudah selesai otomatis dilewati.
#
# Cara pakai (Terminal VS Code, di folder luasku_app):
#   Pertama kali / lanjutkan : powershell -ExecutionPolicy Bypass -File .\jalankan_semua.ps1
#   Kode sudah diperbaiki    : powershell -ExecutionPolicy Bypass -File .\jalankan_semua.ps1 -BangunUlang
#   Mulai dari nol           : powershell -ExecutionPolicy Bypass -File .\jalankan_semua.ps1 -Ulang
param(
    [switch]$Ulang,        # mulai dari awal (hapus catatan kemajuan)
    [switch]$BangunUlang,  # kode berubah: periksa kode + buat ulang APK dan web
    [switch]$SemuaCPU      # APK untuk semua jenis HP (lebih besar dan lebih lama)
)

$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot
$catatan = Join-Path $PSScriptRoot '.kemajuan_build.txt'
$mulai = Get-Date
try { Start-Transcript -Path (Join-Path $PSScriptRoot 'log_build.txt') -Append | Out-Null } catch {}

function Selesaikan { try { Stop-Transcript | Out-Null } catch {} }
function Langkah($t) { Write-Host ''; Write-Host "=== $t ===" -ForegroundColor Cyan }
function Info($t) { Write-Host $t -ForegroundColor Gray }
function Gagal($t) {
    Write-Host ''
    Write-Host "BERHENTI: $t" -ForegroundColor Red
    Write-Host 'Tenang: jalankan perintah yang SAMA lagi. Skrip melanjutkan dari langkah ini, langkah yang sudah selesai dilewati.' -ForegroundColor Yellow
    Write-Host 'Kalau masih gagal, kirim isi file log_build.txt (di folder ini) ke asisten.' -ForegroundColor Yellow
    Selesaikan
    exit 1
}
function Sudah($n) { (Test-Path $catatan) -and ((Get-Content $catatan) -contains $n) }
function Tandai($n) { Add-Content -Path $catatan -Value $n }
function Lupakan($daftar) {
    if (Test-Path $catatan) {
        $sisa = @(Get-Content $catatan | Where-Object { $daftar -notcontains $_ })
        if ($sisa.Count -gt 0) { Set-Content -Path $catatan -Value $sisa } else { Remove-Item $catatan -Force }
    }
}

if (-not (Test-Path 'pubspec.yaml')) { Gagal 'File pubspec.yaml tidak ada di folder ini. Buka folder luasku_app yang benar di VS Code.' }

# Pastikan ini benar-benar folder proyek yang lengkap SEBELUM membuat apa pun.
$wajib = @('lib\main.dart', 'lib\screens\home_screen.dart', 'lib\screens\latihan_screen.dart', 'lib\data\soal_data.dart',
           'lib\models\soal_model.dart', 'lib\utils\app_theme.dart', 'lib\widgets\custom_button.dart')
$kurang = @($wajib | Where-Object { -not (Test-Path $_) })
if ($kurang.Count -gt 0) {
    Gagal ("Ini bukan folder proyek yang lengkap: $PSScriptRoot . Berkas tidak ditemukan: " + ($kurang -join ', ') + ". Pastikan Anda membuka folder luasku_app (yang langsung berisi pubspec.yaml dan folder lib berisi data, models, screens, utils, widgets), atau ekstrak ulang luasku_app.zip.")
}
if (-not (Select-String -Path 'lib\main.dart' -Pattern 'LuaskuApp' -Quiet)) {
    Gagal 'lib\main.dart bukan milik Luasku (kemungkinan folder salah atau tertimpa). Ekstrak ulang luasku_app.zip ke folder baru, lalu ulangi.'
}
Info "Folder proyek lengkap: $PSScriptRoot"

if ($Ulang) {
    if (Test-Path $catatan) { Remove-Item $catatan -Force }
    Info 'Mulai dari awal: catatan kemajuan dihapus.'
}
if ($BangunUlang) {
    Lupakan @('analyze', 'apk', 'web')
    Info 'Kode berubah: pemeriksaan kode, APK, dan web akan dibuat ulang.'
}

# ---------------------------------------------------------------
Langkah '0. Memeriksa Flutter dan Android SDK'
flutter --version
if ($LASTEXITCODE -ne 0) { Gagal 'Flutter tidak ditemukan. Tutup lalu buka lagi VS Code, kemudian ulangi.' }

$sdk = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, 'C:\Android\Sdk', (Join-Path $env:LOCALAPPDATA 'Android\Sdk')) |
    Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $sdk) { Gagal 'Android SDK tidak ditemukan. Pasang lewat Android Studio (lihat tutorial), lalu ulangi.' }
Info "Android SDK ditemukan: $sdk"
flutter config --android-sdk "$sdk" | Out-Null

# ---------------------------------------------------------------
Langkah '1/6 Membuat folder Android dan Web'
if ((Sudah 'create') -and (Test-Path 'android') -and (Test-Path 'web')) {
    Info 'Dilewati: sudah selesai sebelumnya.'
} else {
    flutter create --platforms=android,web --org com.sekolahku --project-name luasku_app .
    if ($LASTEXITCODE -ne 0) { Gagal 'flutter create gagal. Pastikan terminal berada di folder yang berisi pubspec.yaml.' }
    if (Test-Path 'test\widget_test.dart') { Remove-Item 'test\widget_test.dart' -Force }
    if (-not (Select-String -Path 'lib\main.dart' -Pattern 'LuaskuApp' -Quiet)) {
        Gagal 'File lib\main.dart tertimpa oleh flutter create. Ekstrak ulang luasku_app.zip ke folder baru, lalu ulangi.'
    }
    Tandai 'create'
}

# ---------------------------------------------------------------
Langkah '2/6 Mengunduh paket (pub get)'
$pkg = '.dart_tool\package_config.json'
if ((Sudah 'pubget') -and (Test-Path $pkg) -and ((Get-Item 'pubspec.yaml').LastWriteTime -le (Get-Item $pkg).LastWriteTime)) {
    Info 'Dilewati: sudah selesai sebelumnya.'
} else {
    flutter pub get
    if ($LASTEXITCODE -ne 0) { Gagal 'flutter pub get gagal. Periksa koneksi internet.' }
    Tandai 'pubget'
}

# ---------------------------------------------------------------
Langkah '3/6 Memeriksa kode (hasil juga disimpan di analisis.txt)'
if (Sudah 'analyze') {
    Info 'Dilewati: sudah lolos sebelumnya.'
} else {
    flutter analyze --no-fatal-infos --no-fatal-warnings 2>&1 | Tee-Object -FilePath 'analisis.txt'
    if ($LASTEXITCODE -ne 0) { Gagal 'Ada galat (error) pada kode. Kirim file analisis.txt ke asisten.' }
    Tandai 'analyze'
}

# ---------------------------------------------------------------
Langkah '4/6 Menyiapkan Android (izin internet, nama aplikasi, memori)'
if (Sudah 'android') {
    Info 'Dilewati: sudah selesai sebelumnya.'
} else {
    & "$PSScriptRoot\siapkan_android.ps1"
    if ($LASTEXITCODE -ne 0) { Gagal 'Penyiapan Android gagal.' }
    Tandai 'android'
}

# ---------------------------------------------------------------
$tambahan = @()
if (Test-Path 'env.json') { $tambahan += '--dart-define-from-file=env.json'; Info 'env.json ditemukan: asisten chat memakai kunci di dalamnya.' }

Langkah '5/6 Membuat APK Android (paling lama, JANGAN ditutup)'
$apk = 'build\app\outputs\flutter-apk\app-release.apk'
if ((Sudah 'apk') -and (Test-Path $apk)) {
    Info 'Dilewati: APK sudah dibuat sebelumnya.'
} else {
    $cpu = if ($SemuaCPU) { @() } else { @('--target-platform', 'android-arm64') }
    flutter build apk --release @cpu @tambahan
    if ($LASTEXITCODE -ne 0) { Gagal 'Pembuatan APK gagal.' }
    Tandai 'apk'
}

# ---------------------------------------------------------------
Langkah '6/6 Membuat versi Web (untuk iPhone, Android lain, laptop)'
if ((Sudah 'web') -and (Test-Path 'build\web\index.html')) {
    Info 'Dilewati: versi web sudah dibuat sebelumnya.'
} else {
    flutter build web --release @tambahan
    if ($LASTEXITCODE -ne 0) { Gagal 'Pembuatan versi web gagal.' }
    Tandai 'web'
}

# ---------------------------------------------------------------
New-Item -ItemType Directory -Force -Path 'HASIL' | Out-Null
Copy-Item $apk 'HASIL\Luasku.apk' -Force
Compress-Archive -Path 'build\web\*' -DestinationPath 'HASIL\Luasku-web.zip' -Force

$menit = [math]::Round(((Get-Date) - $mulai).TotalMinutes, 1)
Write-Host ''
Write-Host "SELESAI dalam $menit menit." -ForegroundColor Green
Write-Host 'Folder HASIL berisi:'
Write-Host '  Luasku.apk      -> pasang di HP Android (Redmi 13C)'
Write-Host '  Luasku-web.zip  -> versi web untuk iPhone, Android lain, dan laptop'
Selesaikan
