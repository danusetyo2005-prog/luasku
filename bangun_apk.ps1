# Membuat APK. Jika ada env.json, kunci API ikut dipakai untuk asisten chat.
$perintah = @('build', 'apk', '--release')
if (Test-Path 'env.json') {
    $perintah += '--dart-define-from-file=env.json'
    Write-Host 'env.json ditemukan: asisten chat akan memakai kunci di dalamnya.'
} else {
    Write-Host 'env.json tidak ada: APK dibuat tanpa kunci (kunci bisa diisi dari dalam aplikasi).'
}
flutter @perintah
Write-Host ''
Write-Host 'Jika berhasil, APK ada di: build\app\outputs\flutter-apk\app-release.apk'
