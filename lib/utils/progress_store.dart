import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

/// Menyimpan akun dan progres siswa di perangkat (SharedPreferences).
/// Nama + kelas + sekolah yang sama akan melanjutkan progres yang sama.
class ProgressStore extends ChangeNotifier {
  static final ProgressStore i = ProgressStore._();
  ProgressStore._();

  SharedPreferences? _sp;
  String? nama, kelas, sekolah;
  Map<int, int> latihan = {}; // nomor modul -> skor
  Map<int, List<double>> detailLatihan = {};
  int? kuis;
  List<int> jawabanKuis = [];
  int game = 0;
  bool gamePernah = false;
  Set<int> materi = {};
  Set<int> simulasi = {};
  Set<int> contoh = {};

  bool get masuk => nama != null;

  bool modulTerbuka(int no) => no == 1 || latihan.containsKey(no - 1);
  // Urutan per modul: Materi -> Visualisasi -> Contoh Soal -> Latihan
  bool bukaMateri(int no) => modulTerbuka(no);
  bool bukaVisualisasi(int no) => modulTerbuka(no) && (latihan.containsKey(no) || materi.contains(no));
  bool bukaContoh(int no) => modulTerbuka(no) && (latihan.containsKey(no) || simulasi.contains(no));
  bool bukaLatihan(int no) => modulTerbuka(no) && (latihan.containsKey(no) || contoh.contains(no));
  bool get kuisTerbuka => latihan.length >= 3;
  bool get gameTerbuka => kuis != null;
  bool get raporTerbuka => gamePernah;

  int? get rataRata {
    final q = kuis;
    if (latihan.length < 3 || q == null) return null;
    return ((latihan[1]! + latihan[2]! + latihan[3]! + q) / 4).round();
  }

  bool get tuntas => (rataRata ?? 0) >= kkm && rataRata != null;

  Future<void> init() async {
    _sp = await SharedPreferences.getInstance();
    final aktif = _sp!.getString('aktif');
    if (aktif != null) {
      final raw = _sp!.getString('data_$aktif');
      if (raw != null) _dariJson(jsonDecode(raw) as Map<String, dynamic>);
    }
  }

  String _kunci(String n, String k, String s) => '$n|$k|$s'.toLowerCase();

  Future<void> masukAkun(String n, String k, String s) async {
    _kosong();
    final key = _kunci(n, k, s);
    final raw = _sp!.getString('data_$key');
    if (raw != null) _dariJson(jsonDecode(raw) as Map<String, dynamic>);
    nama = n;
    kelas = k;
    sekolah = s;
    await _sp!.setString('aktif', key);
    await simpan();
  }

  Future<void> keluar() async {
    await simpan();
    _kosong();
    await _sp!.remove('aktif');
    notifyListeners();
  }

  Future<void> simpan() async {
    if (nama != null) {
      await _sp!.setString('data_${_kunci(nama!, kelas!, sekolah!)}', jsonEncode(_keJson()));
    }
    notifyListeners();
  }

  void _kosong() {
    nama = kelas = sekolah = null;
    latihan = {};
    detailLatihan = {};
    kuis = null;
    jawabanKuis = [];
    game = 0;
    gamePernah = false;
    materi = {};
    simulasi = {};
    contoh = {};
  }

  Map<String, dynamic> _keJson() => {
        'n': nama,
        'k': kelas,
        's': sekolah,
        'l': latihan.map((k, v) => MapEntry('$k', v)),
        'dl': detailLatihan.map((k, v) => MapEntry('$k', v)),
        'q': kuis,
        'jq': jawabanKuis,
        'g': game,
        'gp': gamePernah,
        'm': materi.toList(),
        'sm': simulasi.toList(),
        'ct': contoh.toList(),
      };

  void _dariJson(Map<String, dynamic> j) {
    nama = j['n'] as String?;
    kelas = j['k'] as String?;
    sekolah = j['s'] as String?;
    latihan = ((j['l'] as Map?) ?? {}).map((k, v) => MapEntry(int.parse(k as String), v as int));
    detailLatihan = ((j['dl'] as Map?) ?? {}).map((k, v) =>
        MapEntry(int.parse(k as String), (v as List).map((e) => (e as num).toDouble()).toList()));
    kuis = j['q'] as int?;
    jawabanKuis = ((j['jq'] as List?) ?? []).map((e) => e as int).toList();
    game = (j['g'] as int?) ?? 0;
    gamePernah = (j['gp'] as bool?) ?? false;
    materi = ((j['m'] as List?) ?? []).map((e) => e as int).toSet();
    simulasi = ((j['sm'] as List?) ?? []).map((e) => e as int).toSet();
    contoh = ((j['ct'] as List?) ?? []).map((e) => e as int).toSet();
  }
}
