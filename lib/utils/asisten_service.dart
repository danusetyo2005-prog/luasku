import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Kunci API dapat diberikan saat build/run:
///   flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-xxxx
/// atau diketik di layar asisten (disimpan di HP ini).
const String _kunciBuild = String.fromEnvironment('ANTHROPIC_API_KEY');

/// Ganti dengan alamat server perantara Anda (disarankan untuk aplikasi yang dibagikan ke siswa).
const String _url = String.fromEnvironment('API_URL', defaultValue: 'https://api.anthropic.com/v1/messages');

/// Model yang dipakai. Bisa diganti lewat --dart-define=API_MODEL=...
const String _model = String.fromEnvironment('API_MODEL', defaultValue: 'claude-haiku-5-5');

class GalatAsisten implements Exception {
  final String pesan;
  GalatAsisten(this.pesan);
}

class AsistenService {
  static const _prefKunci = 'app_key';

  static Future<String> kunci() async {
    if (_kunciBuild.isNotEmpty) return _kunciBuild;
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_prefKunci) ?? '';
  }

  static Future<void> simpanKunci(String k) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_prefKunci, k.trim());
  }

  static bool get kunciDariBuild => _kunciBuild.isNotEmpty;

  static String _sistem(String? nama) => '''
Kamu adalah Kak Segi, asisten belajar untuk siswa SMP Kelas 7 pada materi Luas Gabungan Bangun Datar
(persegi, persegi panjang, segitiga, trapesium). Nama siswa: ${nama ?? 'siswa'}.
Aturan:
- Pakai bahasa Indonesia yang santai dan sopan.
- Jawaban pendek: paling banyak 4 kalimat, satu ide per balasan, bertahap dan pelan.
- Jangan langsung memberi jawaban akhir soal latihan, kuis, atau game. Beri petunjuk lalu tanya langkah berikutnya.
- Bantu siswa memisah bangun, mencari sisi yang belum diketahui, memilih rumus, dan memeriksa satuan (cm2, m2).
- Jika rumus tertukar, tunjukkan dengan lembut lalu minta siswa mencoba lagi.
- Hanya bahas materi ini dan matematika SMP. Tolak topik lain dengan ramah.
- Jangan meminta data pribadi.
''';

  /// Mengirim riwayat percakapan, mengembalikan balasan asisten.
  static Future<String> tanya(List<Map<String, String>> riwayat, {String? nama}) async {
    if (kIsWeb && _url.contains('api.anthropic.com')) {
      throw GalatAsisten('Asisten chat hanya tersedia di aplikasi Android. Versi web dan iPhone memerlukan server perantara.');
    }
    final k = await kunci();
    if (k.isEmpty && _url.contains('api.anthropic.com')) {
      throw GalatAsisten('Kunci API belum diisi. Ketuk ikon kunci di kanan atas untuk mengisinya.');
    }
    var pesan = List<Map<String, String>>.from(riwayat);
    while (pesan.isNotEmpty && pesan.first['role'] != 'user') {
      pesan = pesan.sublist(1);
    }
    try {
      final res = await http
          .post(
            Uri.parse(_url),
            headers: {
              'content-type': 'application/json',
              if (k.isNotEmpty) 'x-api-key': k,
              'anthropic-version': '2023-06-01',
              'anthropic-dangerous-direct-browser-access': 'true', // agar jalan juga di versi web
            },
            body: jsonEncode({'model': _model, 'max_tokens': 600, 'system': _sistem(nama), 'messages': pesan}),
          )
          .timeout(const Duration(seconds: 45));
      if (res.statusCode == 401) throw GalatAsisten('Kunci API salah atau tidak berlaku.');
      if (res.statusCode == 429) throw GalatAsisten('Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.');
      if (res.statusCode != 200) throw GalatAsisten('Asisten sedang bermasalah (kode ${res.statusCode}). Coba lagi nanti.');
      final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final isi = (j['content'] as List).map((e) => (e as Map)['text'] ?? '').join();
      if (isi.trim().isEmpty) throw GalatAsisten('Asisten tidak memberi jawaban. Coba tanya dengan cara lain.');
      return isi.trim();
    } on GalatAsisten {
      rethrow;
    } catch (_) {
      throw GalatAsisten('Tidak bisa terhubung. Periksa koneksi internet.');
    }
  }
}
