import 'package:luasku_app/models/soal_model.dart';

const Soal _urut = Soal(
  pertanyaan: 'Jelaskan ke temanmu: bagaimana urutan langkah yang benar?',
  pilihan: true,
  opsi: [
    'Pisah bangun → cari sisi yang hilang → hitung tiap luas → jumlahkan',
    'Jumlahkan semua angka di gambar → kalikan',
    'Hitung keliling → bagi dua',
  ],
  jawaban: 0,
  pembahasan: 'Betul. Pisah dulu, cari sisi yang hilang, hitung tiap luas, lalu jumlahkan.',
);

/// Latihan bertahap per modul (indeks 0 = Modul 1).
const List<List<Soal>> latihanModul = [
  [
    Soal(pertanyaan: 'Bangun apa saja yang menyusun gambar ini?', pilihan: true, opsi: ['Persegi panjang + segitiga', 'Dua persegi', 'Trapesium + persegi'], jawaban: 0, pembahasan: 'Bagian bawah persegi panjang, bagian atas segitiga.'),
    Soal(pertanyaan: 'Cek Rumus: mana rumus luas segitiga?', pilihan: true, opsi: ['a × t', '½ × a × t', '½ × (a + b) × t'], jawaban: 1, pembahasan: 'Segitiga = ½ × alas × tinggi.'),
    Soal(pertanyaan: 'Luas persegi panjang (cm²)?', jawaban: 40, petunjuk: ['Rumus: p × l.', 'Panjang 10, lebar 4.'], pembahasan: '10 × 4 = 40 cm².'),
    Soal(pertanyaan: 'Luas segitiga (cm²)?', jawaban: 15, petunjuk: ['Rumus: ½ × a × t.', '½ × 10 × 3.'], pembahasan: '½ × 10 × 3 = 15 cm².'),
    Soal(pertanyaan: 'Luas gabungan (cm²)?', jawaban: 55, petunjuk: ['Jumlahkan dua luas tadi.', '40 + 15.'], pembahasan: '40 + 15 = 55 cm².'),
    _urut,
  ],
  [
    Soal(pertanyaan: 'Cek Rumus: mana rumus luas trapesium?', pilihan: true, opsi: ['½ × a × t', '½ × (a + b) × t', 'a × t'], jawaban: 1, pembahasan: 'Trapesium = ½ × jumlah sisi sejajar × tinggi.'),
    Soal(pertanyaan: 'Tinggi trapesium (cm)?', jawaban: 3, petunjuk: ['Tinggi total dikurangi tinggi persegi panjang.', '7 − 4.'], pembahasan: '7 − 4 = 3 cm.'),
    Soal(pertanyaan: 'Luas persegi panjang (cm²)?', jawaban: 48, petunjuk: ['Rumus: p × l.', '12 × 4.'], pembahasan: '12 × 4 = 48 cm².'),
    Soal(pertanyaan: 'Luas trapesium (cm²)?', jawaban: 27, petunjuk: ['½ × (12 + 6) × 3.', 'Hitung 12 + 6 dulu, yaitu 18.'], pembahasan: '½ × 18 × 3 = 27 cm².'),
    Soal(pertanyaan: 'Luas gabungan (cm²)?', jawaban: 75, petunjuk: ['48 + 27.'], pembahasan: '48 + 27 = 75 cm².'),
    _urut,
  ],
  [
    Soal(pertanyaan: 'Bangun apa saja yang menyusun denah ini?', pilihan: true, opsi: ['Dua persegi panjang', 'Persegi panjang + segitiga', 'Trapesium + persegi'], jawaban: 0, pembahasan: 'Denah berbentuk L tersusun dari dua persegi panjang.'),
    Soal(pertanyaan: 'Cek Rumus: mana rumus luas persegi panjang?', pilihan: true, opsi: ['p × l', '½ × a × t', '½ × (a + b) × t'], jawaban: 0, pembahasan: 'Persegi panjang = panjang × lebar.'),
    Soal(pertanyaan: 'Tinggi bagian atas (m)?', jawaban: 3, petunjuk: ['Tinggi total dikurangi tinggi bagian bawah.', '6 − 3.'], pembahasan: '6 − 3 = 3 m.'),
    Soal(pertanyaan: 'Luas bagian bawah (m²)?', jawaban: 27, petunjuk: ['Rumus: p × l.', '9 × 3.'], pembahasan: '9 × 3 = 27 m².'),
    Soal(pertanyaan: 'Luas bagian atas (m²)?', jawaban: 12, petunjuk: ['Rumus: p × l.', 'Lebar 4, tinggi 3.'], pembahasan: '4 × 3 = 12 m².'),
    Soal(pertanyaan: 'Luas seluruh ruang (m²)?', jawaban: 39, petunjuk: ['Jumlahkan dua luas tadi.', '27 + 12.'], pembahasan: '27 + 12 = 39 m².'),
    Soal(pertanyaan: 'Satuan yang tepat untuk luas?', pilihan: true, opsi: ['m', 'm²', 'm³'], jawaban: 1, pembahasan: 'Luas memakai satuan persegi, yaitu m².'),
    _urut,
  ],
];

/// Kuis sehari-hari: 5 soal pilihan ganda dengan pembahasan.
const List<Soal> soalKuis = [
  Soal(pertanyaan: 'Kamar Rani berbentuk L: bagian 4 m × 3 m dan bagian 2 m × 2 m. Berapa luas lantainya?', pilihan: true, opsi: ['14 m²', '16 m²', '18 m²', '20 m²'], jawaban: 1, pembahasan: '12 + 4 = 16 m².'),
  Soal(pertanyaan: 'Taman sekolah: persegi panjang 10 m × 6 m dan segitiga di atasnya (alas 10 m, tinggi 4 m). Berapa luasnya?', pilihan: true, opsi: ['70 m²', '64 m²', '80 m²', '100 m²'], jawaban: 2, pembahasan: '60 + ½ × 10 × 4 = 60 + 20 = 80 m².'),
  Soal(pertanyaan: 'Dinding depan rumah: persegi panjang 8 m × 3 m dan segitiga di atasnya (alas 8 m, tinggi 2 m). Berapa luasnya?', pilihan: true, opsi: ['28 m²', '40 m²', '48 m²', '32 m²'], jawaban: 3, pembahasan: '24 + ½ × 8 × 2 = 24 + 8 = 32 m².'),
  Soal(pertanyaan: 'Halaman: persegi panjang 12 m × 5 m dan trapesium (sisi sejajar 12 m dan 8 m, tinggi 4 m). Berapa luasnya?', pilihan: true, opsi: ['80 m²', '100 m²', '120 m²', '92 m²'], jawaban: 1, pembahasan: '60 + ½ × (12 + 8) × 4 = 60 + 40 = 100 m².'),
  Soal(pertanyaan: 'Papan mading: persegi panjang 7 dm × 4 dm dan segitiga siku-siku (alas 4 dm, tinggi 3 dm). Berapa luasnya?', pilihan: true, opsi: ['34 dm²', '30 dm²', '40 dm²', '28 dm²'], jawaban: 0, pembahasan: '28 + ½ × 4 × 3 = 28 + 6 = 34 dm².'),
];

/// Game "Arsitek Cilik": 10 soal bergambar kehidupan sehari-hari.
final List<SoalGame> soalGame = [
  SoalGame(judul: '🏠 Dinding depan rumah', keterangan: 'Dinding depan rumah Budi. Lebar 8 m, tinggi dinding 3 m, tinggi bagian segitiga 2 m.', bentuk: BentukGabungan.otomatis('house', [8, 3, 2], emoji: ['🚪', '🪟']), poin: 10,
      soal: const Soal(pertanyaan: 'Bangun apa yang menyusun dinding ini?', pilihan: true, opsi: ['Persegi panjang + segitiga', 'Dua persegi', 'Trapesium + persegi'], jawaban: 0, pembahasan: '')),
  SoalGame(judul: '🌳 Taman sekolah', keterangan: 'Taman sekolah. Lebar 12 m. Tinggi total 8 m. Tinggi persegi panjang 5 m.', bentuk: BentukGabungan.otomatis('house', [12, 5, 3], tak: 't', emoji: ['🌳', '🌷']), poin: 10,
      soal: const Soal(pertanyaan: 'Tinggi bagian segitiga (m)?', jawaban: 3, pembahasan: '')),
  SoalGame(judul: '🛏️ Kamar tidur', keterangan: 'Denah kamar tidur Sari. Bagian bawah 5 × 3 m. Bagian atas lebar 3 m. Tinggi total 5 m.', bentuk: BentukGabungan.otomatis('L', [5, 3, 3, 2], tak: 'h2', emoji: ['🛏️', '📚']), poin: 10,
      soal: const Soal(pertanyaan: 'Tinggi bagian atas (m)?', jawaban: 2, pembahasan: '')),
  SoalGame(judul: '🏊 Kolam renang anak', keterangan: 'Kolam renang anak. Bagian bawah 10 × 4 m. Trapesium dengan sisi sejajar 10 m dan 6 m, tinggi 3 m.', bentuk: BentukGabungan.otomatis('trap', [10, 4, 6, 3], emoji: ['🏊', '💦']), poin: 20,
      soal: const Soal(pertanyaan: 'Luas total kolam (m²)?', jawaban: 64, pembahasan: '')),
  SoalGame(judul: '⚽ Lapangan sekolah', keterangan: 'Lapangan sekolah. Bagian bawah 10 × 4 m. Bagian atas 4 × 3 m.', bentuk: BentukGabungan.otomatis('L', [10, 4, 4, 3], emoji: ['⚽', '🥅']), poin: 20,
      soal: const Soal(pertanyaan: 'Luas total lapangan (m²)?', jawaban: 52, pembahasan: '')),
  SoalGame(judul: '🏫 Atap gedung kelas', keterangan: 'Gedung kelas. Lebar 9 m, tinggi dinding 4 m, tinggi atap segitiga 2 m.', bentuk: BentukGabungan.otomatis('house', [9, 4, 2], emoji: ['🏫', '🏠']), poin: 10,
      soal: const Soal(pertanyaan: 'Luas bagian atap segitiga (m²)?', jawaban: 9, pembahasan: '')),
  SoalGame(judul: '🎤 Panggung acara', keterangan: 'Panggung acara sekolah. Bagian bawah 8 × 3 m. Trapesium dengan sisi sejajar 8 m dan 4 m, tinggi 2 m.', bentuk: BentukGabungan.otomatis('trap', [8, 3, 4, 2], emoji: ['🎤', '🎭']), poin: 20,
      soal: const Soal(pertanyaan: 'Luas total panggung (m²)?', jawaban: 36, pembahasan: '')),
  SoalGame(judul: '🛋️ Ruang tamu', keterangan: 'Denah ruang tamu. Bagian bawah 6 × 2 m. Bagian atas 2 × 3 m.', bentuk: BentukGabungan.otomatis('L', [6, 2, 2, 3], emoji: ['🛋️', '📺']), poin: 20,
      soal: const Soal(pertanyaan: 'Luas total ruang tamu (m²)?', jawaban: 18, pembahasan: '')),
  SoalGame(judul: '🐟 Kolam ikan', keterangan: 'Kolam ikan di belakang rumah. Bagian atasnya berbentuk trapesium.', bentuk: BentukGabungan.otomatis('trap', [6, 2, 4, 2], emoji: ['🐟', '💧']), poin: 10,
      soal: const Soal(pertanyaan: 'Rumus apa untuk luas bagian trapesium?', pilihan: true, opsi: ['½ × (a + b) × t', '½ × a × t', 'p × l'], jawaban: 0, pembahasan: '')),
  SoalGame(judul: '🌻 Halaman belakang', keterangan: 'Halaman belakang. Bagian bawah 9 × 3 m. Sisi sejajar trapesium 9 m dan 5 m. Tinggi total 7 m.', bentuk: BentukGabungan.otomatis('trap', [9, 3, 5, 4], tak: 't', emoji: ['🌻', '🪴']), poin: 20,
      soal: const Soal(pertanyaan: 'Luas total halaman (m²)?', jawaban: 55, pembahasan: '')),
];

/// Contoh soal per modul (indeks 0 = Modul 1).
final List<ContohSoal> daftarContoh = [
  ContohSoal(
    soal: 'Dinding rumah: lebar 6 m, tinggi dinding 3 m, tinggi atap segitiga 2 m. Berapa luas dinding seluruhnya?',
    bentuk: BentukGabungan.otomatis('house', [6, 3, 2], emoji: ['🚪', '🏠']),
    langkah: [
      'Pisahkan bangun menjadi persegi panjang (bawah) dan segitiga (atas).',
      'Luas persegi panjang = p × l = 6 × 3 = 18 m².',
      'Luas segitiga = ½ × a × t = ½ × 6 × 2 = 6 m².',
      'Jumlahkan: 18 + 6 = 24 m².',
    ],
    jawaban: '24 m²',
  ),
  ContohSoal(
    soal: 'Halaman: lebar bawah 9 m, tinggi persegi panjang 3 m, sisi atas trapesium 5 m, tinggi total 5 m. Berapa luas halaman?',
    bentuk: BentukGabungan.otomatis('trap', [9, 3, 5, 2], tak: 't', emoji: ['🌻', '🪴']),
    langkah: [
      'Pisahkan menjadi persegi panjang dan trapesium.',
      'Cari tinggi trapesium: tinggi total − tinggi persegi panjang = 5 − 3 = 2 m.',
      'Luas persegi panjang = 9 × 3 = 27 m².',
      'Luas trapesium = ½ × (9 + 5) × 2 = 14 m².',
      'Jumlahkan: 27 + 14 = 41 m².',
    ],
    jawaban: '41 m²',
  ),
  ContohSoal(
    soal: 'Denah ruang berbentuk L: bagian bawah 7 × 2 m, bagian atas lebar 3 m, tinggi total 4 m. Berapa luas ruang?',
    bentuk: BentukGabungan.otomatis('L', [7, 2, 3, 2], tak: 'h2', emoji: ['🛋️', '📺']),
    langkah: [
      'Pisahkan menjadi dua persegi panjang.',
      'Cari tinggi bagian atas: 4 − 2 = 2 m.',
      'Luas bagian bawah = 7 × 2 = 14 m².',
      'Luas bagian atas = 3 × 2 = 6 m².',
      'Jumlahkan: 14 + 6 = 20 m². Jangan lupa satuan m².',
    ],
    jawaban: '20 m²',
  ),
];
