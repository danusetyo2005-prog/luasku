import 'package:luasku_app/models/soal_model.dart';

const List<Modul> daftarModul = [
  Modul(
    judul: 'Modul 1',
    nama: 'Mengenal dan Memecah Bangun Gabungan',
    keterangan: 'Lebar 10 cm. Tinggi persegi panjang 4 cm. Tinggi segitiga 3 cm.',
    bentuk: BentukGabungan('house', [10, 4, 3], dims: [
      Dim(0, 7, 10, 7, '10 cm', 14, 'b'),
      Dim(10, 3, 10, 7, '4 cm', -14, 'b'),
      Dim(10, 0, 10, 3, '3 cm', -14, 't'),
      Dim(0, 3, 10, 3, 'a = 10', -6, 't'),
      Dim(0, 0, 0, 7, '7 cm', 14, 'w'),
    ]),
    rumus: [
      ['Persegi', 's × s'],
      ['Persegi panjang', 'p × l'],
      ['Segitiga', '½ × a × t'],
    ],
    slide: [
      Slide('Ini bangun gabungan. Ada atap segitiga di atas persegi panjang.'),
      Slide('Pisahkan jadi dua bagian. Sekarang ada persegi panjang dan segitiga.', pisah: 1),
      Slide('Persegi panjang: 10 kali 4 sama dengan 40.', pisah: 1, sorot: 1, rumus: '10 × 4 = 40 cm²'),
      Slide('Segitiga: setengah kali 10 kali 3 sama dengan 15.', pisah: 1, sorot: 2, rumus: '½ × 10 × 3 = 15 cm²'),
      Slide('Jumlahkan: 40 tambah 15 sama dengan 55 sentimeter persegi. Itu luas seluruh bangun.', rumus: '40 + 15 = 55 cm²'),
    ],
  ),
  Modul(
    judul: 'Modul 2',
    nama: 'Trapesium dan Sisi yang Belum Diketahui',
    keterangan: 'Lebar bawah 12 cm. Sisi atas trapesium 6 cm. Tinggi total 7 cm. Tinggi persegi panjang 4 cm. Tinggi trapesium belum diketahui.',
    bentuk: BentukGabungan('trap', [12, 4, 6, 3], dims: [
      Dim(0, 7, 12, 7, '12 cm', 14, 'b'),
      Dim(12, 3, 12, 7, '4 cm', -14, 'b'),
      Dim(12, 0, 12, 3, '? cm', -14, 't'),
      Dim(3, 0, 9, 0, 'b = 6', 8, 't'),
      Dim(0, 3, 12, 3, 'a = 12', -6, 't'),
      Dim(0, 0, 0, 7, '7 cm', 14, 'w'),
    ]),
    rumus: [
      ['Persegi panjang', 'p × l'],
      ['Trapesium', '½ × (a + b) × t'],
      ['Sisi hilang', 'total − bagian'],
    ],
    slide: [
      Slide('Bangun ini terdiri dari persegi panjang dan trapesium.'),
      Slide('Pisahkan keduanya. Tinggi trapesium belum diketahui.', pisah: 1),
      Slide('Tinggi total 7, tinggi persegi panjang 4. Jadi tinggi trapesium 7 kurang 4 sama dengan 3.', pisah: 1, sorot: 2, rumus: '7 − 4 = 3 cm'),
      Slide('Persegi panjang: 12 kali 4 sama dengan 48.', pisah: 1, sorot: 1, rumus: '12 × 4 = 48 cm²'),
      Slide('Trapesium: setengah kali 18 kali 3 sama dengan 27.', pisah: 1, sorot: 2, rumus: '½ × (12 + 6) × 3 = 27 cm²'),
      Slide('Jumlahkan: 48 tambah 27 sama dengan 75 sentimeter persegi.', rumus: '48 + 27 = 75 cm²'),
    ],
  ),
  Modul(
    judul: 'Modul 3',
    nama: 'Luas Gabungan di Kehidupan Sehari-hari',
    keterangan: 'Denah ruang (meter). Bagian bawah 9 × 3. Bagian atas lebar 4. Tinggi total 6.',
    bentuk: BentukGabungan('L', [9, 3, 4, 3], dims: [
      Dim(0, 6, 9, 6, '9 m', 14, 'b'),
      Dim(9, 3, 9, 6, '3 m', -14, 'b'),
      Dim(0, 0, 4, 0, '4 m', -8, 't'),
      Dim(4, 0, 4, 3, '? m', -14, 't'),
      Dim(0, 0, 0, 6, '6 m', 14, 'w'),
    ]),
    rumus: [
      ['Persegi panjang', 'p × l'],
      ['Satuan luas', 'm², cm²'],
      ['Sisi hilang', 'total − bagian'],
    ],
    slide: [
      Slide('Ini denah ruang berbentuk huruf L.'),
      Slide('Pisahkan jadi dua persegi panjang. Tinggi bagian atas belum diketahui.', pisah: 1),
      Slide('Tinggi atas: 6 kurang 3 sama dengan 3.', pisah: 1, sorot: 2, rumus: '6 − 3 = 3 m'),
      Slide('Bagian bawah: 9 kali 3 sama dengan 27.', pisah: 1, sorot: 1, rumus: '9 × 3 = 27 m²'),
      Slide('Bagian atas: 4 kali 3 sama dengan 12.', pisah: 1, sorot: 2, rumus: '4 × 3 = 12 m²'),
      Slide('Jumlahkan: 27 tambah 12 sama dengan 39 meter persegi. Jangan lupa satuan.', rumus: '27 + 12 = 39 m²'),
    ],
  ),
];
