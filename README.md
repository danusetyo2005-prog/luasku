# Luasku: Belajar Luas Gabungan Bangun Datar (Flutter)

Aplikasi Android untuk siswa SMP Kelas 7.
Alur: Splash/Daftar → Materi → Visualisasi → Contoh Soal → Latihan → Kuis → Mini Game → Hasil.
Setiap tahap terkunci sampai tahap sebelumnya selesai.

## Membuka di Visual Studio Code
1. Pasang Flutter SDK (3.22 atau lebih baru) dan Android Studio (untuk Android SDK). Jalankan `flutter doctor` dan perbaiki yang merah.
2. Pasang ekstensi **Flutter** dan **Dart** di VS Code (akan disarankan otomatis saat folder dibuka).
3. Ekstrak folder `luasku_app`, lalu di VS Code pilih File → Open Folder → `luasku_app`.
4. Buka Terminal (Ctrl+`) dan jalankan, berurutan:
   - `flutter create .`  (membuat folder `android/` dan file pendukung; tidak menimpa kode Anda)
   - `flutter pub get`
   - Hapus file `test/widget_test.dart` jika muncul galat.
5. Hubungkan HP (aktifkan USB debugging) atau jalankan emulator, lalu tekan F5 atau jalankan `flutter run`.
6. Buat APK: `flutter build apk --release`
   Hasil: `build/app/outputs/flutter-apk/app-release.apk`

## Struktur
Semua kode berada di dalam `lib/` (wajib agar impor `package:luasku_app/...` berfungsi):
- `lib/main.dart`
- `lib/screens/` (splash, home, materi, visualisasi, contoh_soal, latihan, hasil, asisten)
- `lib/data/` (materi_data, soal_data), `lib/models/` (soal_model)
- `lib/utils/` (app_theme, progress_store, asisten_service), `lib/widgets/` (custom_button, menu_card, shape_diagram)
- `latihan_screen.dart` juga memuat `KuisScreen` dan `GameScreen`.

## Mengubah isi
- KKM: `lib/utils/app_theme.dart` (konstanta `kkm`).
- Materi dan slide: `lib/data/materi_data.dart`. Soal latihan, kuis, game, contoh soal: `lib/data/soal_data.dart`.
- Data siswa tersimpan di perangkat (SharedPreferences), bukan di server.

## Memasang video
Tambahkan paket `video_player` di `pubspec.yaml`, taruh file di `assets/videos/`, daftarkan di bagian `assets:`,
lalu ganti kartu "Video Penjelasan" di `lib/screens/materi_screen.dart` dengan pemutar video.

## Asisten chat "Kak Segi" (app key / kunci API)
Menu 8 di beranda membuka chat. Kode: `lib/screens/asisten_screen.dart` dan `lib/utils/asisten_service.dart`.

### Mengisi kunci API
Pilih salah satu:
1. **Lewat file (disarankan saat uji coba):** salin `env.example.json` menjadi `env.json`, isi kuncinya, lalu jalankan
   `flutter run --dart-define-from-file=env.json` (atau pilih konfigurasi "Luasku + Asisten" lalu F5).
   `env.json` sudah masuk `.gitignore` agar tidak ikut ter-upload.
2. **Lewat perintah:** `flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-xxxx`
3. **Lewat aplikasi:** buka Tanya Kak Segi, ketuk ikon kunci di kanan atas, tempel kunci (disimpan di HP itu saja).

### Izin internet (wajib untuk APK release)
Setelah `flutter create .`, buka `android/app/src/main/AndroidManifest.xml` dan tambahkan baris ini
tepat di atas `<application ...>`:

    <uses-permission android:name="android.permission.INTERNET"/>

### Peringatan keamanan
Kunci API yang ditanam di APK bisa diambil oleh siapa pun yang membongkar APK, dan biaya pemakaian ditanggung pemilik kunci.
Untuk aplikasi yang dibagikan ke banyak siswa, buat server perantara kecil yang menyimpan kunci,
lalu arahkan aplikasi ke server itu: `--dart-define=API_URL=https://server-anda.example/chat`.
Model dapat diganti dengan `--dart-define=API_MODEL=...`.

## Skrip bantu (Windows PowerShell)
- `siapkan_android.ps1`: menambah izin internet, mengganti nama aplikasi menjadi Luasku, dan mengatur memori Gradle untuk RAM 8 GB.
  Jalankan setelah `flutter create`: `powershell -ExecutionPolicy Bypass -File .\siapkan_android.ps1`
- `bangun_apk.ps1`: membuat APK release (memakai `env.json` bila ada): `powershell -ExecutionPolicy Bypass -File .\bangun_apk.ps1`

## Satu perintah untuk semuanya (bisa dilanjutkan)
`powershell -ExecutionPolicy Bypass -File .\jalankan_semua.ps1`
Langkah yang sudah selesai dilewati otomatis. Opsi: `-BangunUlang` (setelah kode diperbaiki), `-Ulang` (dari nol), `-SemuaCPU`.
Hasil ada di folder `HASIL` (`Luasku.apk` dan `Luasku-web.zip`). Log di `log_build.txt`, hasil pemeriksaan kode di `analisis.txt`.
