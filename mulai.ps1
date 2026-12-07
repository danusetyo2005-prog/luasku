# mulai.ps1: menyiapkan dan membangun Luasku (web + Android) dengan satu perintah.
# Cara pakai di Terminal VS Code (folder luasku_app):
#   powershell -ExecutionPolicy Bypass -File .\mulai.ps1            (web + APK)
#   powershell -ExecutionPolicy Bypass -File .\mulai.ps1 -HanyaWeb  (web saja, lebih cepat)
param([switch]$HanyaWeb)

Set-Location $PSScriptRoot
function Judul($teks) { Write-Host ''; Write-Host "=== $teks ===" -ForegroundColor Cyan }
function Gagal($teks) {
    Write-Host ''
    Write-Host "GAGAL: $teks" -ForegroundColor Red
    Write-Host 'Salin seluruh tulisan merah di atas lalu kirim ke asisten.'
    exit 1
}

if (-not (Test-Path 'pubspec.yaml')) { Gagal 'Skrip ini harus ada di dalam folder luasku_app (yang berisi pubspec.yaml).' }

Judul 'Langkah 1 dari 6: membuat folder android dan web'
flutter create --platforms=android,web --org com.sekolahku .
if ($LASTEXITCODE -ne 0) { Gagal 'flutter create' }
Remove-Item 'test' -Recurse -Force -ErrorAction SilentlyContinue

Judul 'Langkah 2 dari 6: mengunduh paket'
flutter pub get
if ($LASTEXITCODE -ne 0) { Gagal 'flutter pub get' }

Judul 'Langkah 3 dari 6: memeriksa kode'
flutter analyze --no-fatal-infos --no-fatal-warnings 2>&1 | Tee-Object -FilePath 'analisis.txt'
if ($LASTEXITCODE -ne 0) { Gagal 'Ada galat pada kode. Kirim isi file analisis.txt (15 baris yang diawali error).' }

Judul 'Langkah 4 dari 6: menyiapkan Android dan nama aplikasi web'
& "$PSScriptRoot\siapkan_android.ps1"
foreach ($f in @('web\index.html', 'web\manifest.json')) {
    if (Test-Path $f) {
        $t = Get-Content $f -Raw
        $t = $t -replace 'luasku_app', 'Luasku' -replace 'A new Flutter project\.', 'Belajar luas gabungan bangun datar.'
        [System.IO.File]::WriteAllText((Resolve-Path $f), $t, (New-Object System.Text.UTF8Encoding($false)))
    }
}

Judul 'Langkah 5 dari 6: membuat versi web (untuk iPhone, Android, dan laptop)'
flutter build web --release
if ($LASTEXITCODE -ne 0) { Gagal 'flutter build web' }

if ($HanyaWeb) {
    Judul 'SELESAI (web saja)'
    Write-Host 'Versi web ada di folder: build\web'
    explorer 'build\web'
    exit 0
}

Judul 'Langkah 6 dari 6: membuat APK Android (lama, bisa 30-60 menit, jangan ditutup)'
$arg = @('build', 'apk', '--release')
if (Test-Path 'env.json') { $arg += '--dart-define-from-file=env.json' }
flutter @arg
if ($LASTEXITCODE -ne 0) { Gagal 'flutter build apk' }

Judul 'SELESAI'
Write-Host 'Versi web : build\web'
Write-Host 'APK       : build\app\outputs\flutter-apk\app-release.apk'
explorer 'build\app\outputs\flutter-apk'
explorer 'build\web'
