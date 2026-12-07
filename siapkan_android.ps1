# Menyiapkan bagian Android: izin internet, nama aplikasi, dan pengaturan memori Gradle.
# Aman dijalankan berulang kali (hanya mengubah file bila memang perlu).
$ErrorActionPreference = 'Stop'

$manifest = 'android\app\src\main\AndroidManifest.xml'
$gradle   = 'android\gradle.properties'

if (-not (Test-Path $manifest)) {
    Write-Host 'Folder android belum ada. Jalankan dulu: flutter create --platforms=android,web --org com.sekolahku .'
    exit 1
}

# 1) Izin internet + nama aplikasi
$asli = Get-Content $manifest -Raw
$teks = $asli
if ($teks -notmatch 'android.permission.INTERNET') {
    $ganti = '<uses-permission android:name="android.permission.INTERNET"/>' + "`r`n    " + '$1'
    $teks = $teks -replace '(<application)', $ganti
    Write-Host 'Izin INTERNET ditambahkan.'
} else {
    Write-Host 'Izin INTERNET sudah ada.'
}
$teks = $teks -replace 'android:label="[^"]*"', 'android:label="Luasku"'
if ($teks -ne $asli) {
    [System.IO.File]::WriteAllText((Resolve-Path $manifest), $teks, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host 'AndroidManifest.xml diperbarui (nama aplikasi: Luasku).'
} else {
    Write-Host 'AndroidManifest.xml sudah benar.'
}

# 2) Memori Gradle untuk laptop RAM 8 GB (Celeron)
if (Test-Path $gradle) {
    $baris = Get-Content $gradle | Where-Object {
        $_ -notmatch '^org\.gradle\.jvmargs=' -and
        $_ -notmatch '^org\.gradle\.workers\.max=' -and
        $_ -notmatch '^org\.gradle\.parallel='
    }
    $baris += 'org.gradle.jvmargs=-Xmx3G -XX:MaxMetaspaceSize=1G'
    $baris += 'org.gradle.workers.max=2'
    $baris += 'org.gradle.parallel=false'
    Set-Content $gradle $baris -Encoding ASCII
    Write-Host 'Pengaturan memori Gradle diatur.'
} else {
    Write-Host 'gradle.properties tidak ditemukan, lewati pengaturan memori.'
}
