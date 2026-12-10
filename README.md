# Luasku — Aplikasi Pembelajaran Flutter

Aplikasi pembelajaran luas gabungan bangun datar untuk siswa SMP kelas 7.

Alur utama: Splash/Login profil lokal → Beranda → Materi/Pembelajaran → Visualisasi → Contoh Soal → Latihan Modul 1–3 → Kuis → Mini Game → Hasil.

## 1. Persiapan Flutter

1. Pasang Flutter SDK dan Android Studio.
2. Buka folder utama `luasku_app` di VS Code.
3. Jalankan:

   ```bash
   flutter pub get
   flutter run
   ```

Dependensi Flutter tetap menggunakan `http` untuk komunikasi dengan backend dan `shared_preferences` untuk menyimpan profil/progres lokal. Tidak perlu memasang SDK OpenAI di Flutter.

## 2. Migrasi Chat AI ke OpenAI

Chat AI sekarang menggunakan OpenAI Responses API melalui backend Node.js. API key hanya disimpan di backend, bukan di aplikasi Flutter.

### Menjalankan backend

1. Pasang Node.js LTS.
2. Buka terminal pada folder `server`.
3. Jalankan:

   ```bash
   npm install
   copy .env.example .env
   ```

4. Isi `OPENAI_API_KEY` pada `server/.env`.
5. Jalankan:

   ```bash
   npm run dev
   ```

6. Tes alamat `http://localhost:3000/health`.

Detail backend ada di `server/README.md`.

### Jalankan Flutter dan hubungkan ke backend

Dari folder utama proyek:

- Android Emulator:

  ```bash
  flutter run --dart-define=CHAT_API_URL=http://10.0.2.2:3000/api/chat
  ```

- HP Android fisik: ganti `10.0.2.2` dengan IP lokal komputer, misalnya `192.168.1.10`, dan pastikan HP serta komputer berada pada jaringan Wi-Fi yang sama.
- Web: gunakan alamat backend yang bisa dijangkau browser dan atur `CORS_ORIGIN` pada backend.
- APK release: gunakan URL backend HTTPS yang sudah di-deploy:

  ```bash
  flutter build apk --release --dart-define=CHAT_API_URL=https://domain-backend-kamu.example/api/chat
  ```

Jika ingin memakai konfigurasi VS Code atau skrip build, salin `env.example.json` menjadi `env.json`; file itu hanya berisi `CHAT_API_URL`, bukan API key. Jangan gunakan `OPENAI_API_KEY` sebagai `--dart-define` dan jangan simpan key dalam file Flutter.

## 3. Aturan akses Chat AI

- Chat AI hanya tersedia ketika profil siswa sudah login.
- Tombol Chat AI hanya dipasang di halaman **Materi/Pembelajaran** dan **Latihan Soal**.
- Halaman Latihan Soal memiliki pemilih Modul 1, Modul 2, dan Modul 3; tombol Chat AI tersedia pada ketiga modul.
- Chat AI dihapus dari menu beranda.
- Chat AI tidak dipasang pada Visualisasi, Contoh Soal, Kuis, Mini Game, maupun Hasil Belajar.
- Layar Chat AI juga memeriksa status login dan asal navigasi yang diizinkan.

## 4. File penting

- `lib/utils/asisten_service.dart`: mengirim riwayat chat ke backend.
- `lib/screens/asisten_screen.dart`: antarmuka percakapan Kak Segi.
- `lib/widgets/chat_ai_button.dart`: tombol akses dari halaman yang diizinkan.
- `lib/screens/materi_screen.dart`: halaman Pembelajaran.
- `lib/screens/latihan_screen.dart`: Latihan Modul 1–3, Kuis, dan Game.
- `lib/screens/home_screen.dart`: navigasi beranda tanpa menu Chat AI.
- `server/src/server.js`: endpoint backend dan pemanggilan OpenAI Responses API.
- `server/.env.example`: contoh konfigurasi backend.

## 5. Catatan login dan deployment

Login saat ini masih berupa profil lokal nama/kelas/sekolah yang disimpan dengan SharedPreferences. Perubahan ini membatasi akses Chat AI pada antarmuka aplikasi, tetapi profil lokal belum dapat diverifikasi oleh backend sebagai identitas yang aman.

Untuk aplikasi yang akan dipakai publik, tambahkan autentikasi server (misalnya Firebase Authentication), kirim ID token dari Flutter, dan verifikasi token tersebut pada backend sebelum memproses permintaan AI. Batasi juga CORS, rate limit, dan penggunaan API sesuai deployment.

## 6. Build APK

Setelah backend tersedia melalui HTTPS:

```bash
flutter build apk --release --dart-define=CHAT_API_URL=https://domain-backend-kamu.example/api/chat
```

Hasil APK berada di `build/app/outputs/flutter-apk/app-release.apk`.
