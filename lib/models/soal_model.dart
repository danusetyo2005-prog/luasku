String _n(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Satu soal. Jika [pilihan] true, [jawaban] adalah indeks opsi; jika tidak, nilai angka.
class Soal {
  final String pertanyaan;
  final bool pilihan;
  final List<String> opsi;
  final double jawaban;
  final List<String> petunjuk;
  final String pembahasan;
  const Soal({
    required this.pertanyaan,
    required this.jawaban,
    required this.pembahasan,
    this.pilihan = false,
    this.opsi = const [],
    this.petunjuk = const [],
  });

  bool cek(Object jawab) {
    if (pilihan) return jawab == jawaban.toInt();
    final v = double.tryParse(jawab.toString().replaceAll(',', '.'));
    return v != null && (v - jawaban).abs() < 1e-9;
  }

  String get kunci => pilihan ? opsi[jawaban.toInt()] : _n(jawaban);
}

/// Garis ukuran pada gambar. grup: 'b' bagian bawah, 't' bagian atas, 'w' keseluruhan.
class Dim {
  final double x1, y1, x2, y2, off;
  final String teks, grup;
  const Dim(this.x1, this.y1, this.x2, this.y2, this.teks, this.off, this.grup);
}

/// Bangun gabungan: 'house' (persegi panjang + segitiga), 'L' (dua persegi panjang),
/// 'trap' (persegi panjang + trapesium).
/// house: [lebar, tinggi persegi panjang, tinggi segitiga]
/// L:     [lebar bawah, tinggi bawah, lebar atas, tinggi atas]
/// trap:  [lebar bawah, tinggi bawah, sisi atas trapesium, tinggi trapesium]
class BentukGabungan {
  final String jenis;
  final List<double> p;
  final List<Dim> dims;
  final List<String> emoji;
  const BentukGabungan(this.jenis, this.p, {this.dims = const [], this.emoji = const []});

  /// Membuat garis ukuran otomatis. [tak]: 't' atau 'h2' untuk menyembunyikan tinggi bagian atas.
  factory BentukGabungan.otomatis(String jenis, List<double> p,
      {String tak = '', List<String> emoji = const []}) {
    const u = ' m';
    final d = <Dim>[];
    if (jenis == 'house') {
      final w = p[0], h = p[1], t = p[2], tt = t + h;
      d.add(Dim(0, tt, w, tt, '${_n(w)}$u', 14, 'b'));
      d.add(Dim(w, t, w, tt, '${_n(h)}$u', -14, 'b'));
      d.add(Dim(w, 0, w, t, tak == 't' ? '? m' : '${_n(t)}$u', -14, 't'));
      if (tak == 't') d.add(Dim(0, 0, 0, tt, '${_n(tt)}$u', 14, 'w'));
    } else if (jenis == 'L') {
      final w1 = p[0], h1 = p[1], w2 = p[2], h2 = p[3], tt = h1 + h2;
      d.add(Dim(0, tt, w1, tt, '${_n(w1)}$u', 14, 'b'));
      d.add(Dim(w1, h2, w1, tt, '${_n(h1)}$u', -14, 'b'));
      d.add(Dim(0, 0, w2, 0, '${_n(w2)}$u', -8, 't'));
      d.add(Dim(w2, 0, w2, h2, tak == 'h2' ? '? m' : '${_n(h2)}$u', -14, 't'));
      if (tak == 'h2') d.add(Dim(0, 0, 0, tt, '${_n(tt)}$u', 14, 'w'));
    } else {
      final w = p[0], h = p[1], bt = p[2], t = p[3], tt = h + t;
      d.add(Dim(0, tt, w, tt, '${_n(w)}$u', 14, 'b'));
      d.add(Dim(w, t, w, tt, '${_n(h)}$u', -14, 'b'));
      d.add(Dim((w - bt) / 2, 0, (w + bt) / 2, 0, '${_n(bt)}$u', -8, 't'));
      d.add(Dim(w, 0, w, t, tak == 't' ? '? m' : '${_n(t)}$u', -14, 't'));
      if (tak == 't') d.add(Dim(0, 0, 0, tt, '${_n(tt)}$u', 14, 'w'));
    }
    return BentukGabungan(jenis, p, dims: d, emoji: emoji);
  }

  double get lebar => p[0];
  double get tinggi => jenis == 'house' ? p[1] + p[2] : p[1] + p[3];

  List<List<double>> get bawah {
    final w = p[0], h = tinggi;
    final t = jenis == 'house' ? p[2] : p[3];
    return [[0, t], [w, t], [w, h], [0, h]];
  }

  List<List<double>> get atas {
    if (jenis == 'house') {
      final w = p[0], t = p[2];
      return [[0, t], [w, t], [w / 2, 0]];
    }
    if (jenis == 'L') {
      final w2 = p[2], h2 = p[3];
      return [[0, 0], [w2, 0], [w2, h2], [0, h2]];
    }
    final w = p[0], bt = p[2], t = p[3];
    return [[0, t], [w, t], [(w + bt) / 2, 0], [(w - bt) / 2, 0]];
  }
}

/// Satu slide pelajaran bergambar.
class Slide {
  final String teks;
  final double pisah; // 0 menyatu, 1 terpisah
  final int sorot; // 0 semua, 1 bagian bawah, 2 bagian atas
  final String? rumus;
  const Slide(this.teks, {this.pisah = 0, this.sorot = 0, this.rumus});
}

class Modul {
  final String judul, nama, keterangan;
  final BentukGabungan bentuk;
  final List<List<String>> rumus;
  final List<Slide> slide;
  const Modul({
    required this.judul,
    required this.nama,
    required this.keterangan,
    required this.bentuk,
    required this.rumus,
    required this.slide,
  });
}

class SoalGame {
  final String judul, keterangan;
  final BentukGabungan bentuk;
  final Soal soal;
  final int poin;
  const SoalGame({
    required this.judul,
    required this.keterangan,
    required this.bentuk,
    required this.soal,
    required this.poin,
  });
}

/// Contoh soal yang dibahas langkah demi langkah (jawaban akhir muncul paling akhir).
class ContohSoal {
  final String soal, jawaban;
  final BentukGabungan bentuk;
  final List<String> langkah;
  const ContohSoal({required this.soal, required this.bentuk, required this.langkah, required this.jawaban});
}
