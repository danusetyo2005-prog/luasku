# Backend OpenAI untuk Luasku

Backend menyimpan `OPENAI_API_KEY` dan menyediakan endpoint `POST /api/chat`.

## Menjalankan lokal

1. Pasang Node.js LTS.
2. Buka terminal pada folder `server`.
3. Jalankan:

   ```bash
   npm install
   copy .env.example .env
   ```

   Pada PowerShell, perintah `copy` juga bisa digunakan. Buka `.env`, lalu isi `OPENAI_API_KEY`.
4. Jalankan backend:

   ```bash
   npm run dev
   ```

5. Pastikan `http://localhost:3000/health` menampilkan `{"status":"ok",...}`.

## Menghubungkan Flutter

Jalankan dari folder utama proyek.

- Android Emulator: `flutter run --dart-define=CHAT_API_URL=http://10.0.2.2:3000/api/chat`
- iOS Simulator: `flutter run --dart-define=CHAT_API_URL=http://localhost:3000/api/chat`
- HP fisik: gunakan IP LAN komputer, misalnya `http://192.168.1.10:3000/api/chat` (HP dan komputer harus satu jaringan).
- Web: gunakan URL backend yang dapat diakses browser dan atur `CORS_ORIGIN`.

Untuk APK release, gunakan URL backend HTTPS publik:

```bash
flutter build apk --release --dart-define=CHAT_API_URL=https://domain-backend-kamu.example/api/chat
```

Jangan memasukkan `OPENAI_API_KEY` ke `--dart-define`, Flutter, `env.json`, atau Git.

## Catatan keamanan login

Aplikasi Luasku saat ini memakai profil lokal (nama, kelas, sekolah) yang disimpan
di perangkat melalui SharedPreferences. Tombol Chat AI dan layar Chat AI memeriksa
status profil tersebut, sehingga akses melalui antarmuka aplikasi dibatasi ke
halaman Pembelajaran dan Latihan.

Profil lokal bukan autentikasi akun yang diverifikasi server. Endpoint backend ini
belum memverifikasi identitas siswa. Jika aplikasi akan dipublikasikan untuk banyak
pengguna, tambahkan autentikasi server (misalnya Firebase Authentication) dan
verifikasi ID token pada endpoint `/api/chat`, serta batasi CORS dan tambahkan
proteksi abuse sesuai kebutuhan deployment.
