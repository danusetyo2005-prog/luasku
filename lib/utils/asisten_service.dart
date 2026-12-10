import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// Alamat backend diatur saat build/run:
/// flutter run --dart-define=CHAT_API_URL=http://10.0.2.2:3000/api/chat
///
/// Jangan menaruh OPENAI_API_KEY di aplikasi Flutter. Kunci hanya disimpan
/// pada backend (server/.env).
const String _chatApiUrl = String.fromEnvironment('CHAT_API_URL');

class GalatAsisten implements Exception {
  final String pesan;
  GalatAsisten(this.pesan);

  @override
  String toString() => pesan;
}

class AsistenService {
  static Future<String> tanya(
    List<Map<String, String>> riwayat, {
    String? nama,
  }) async {
    if (_chatApiUrl.isEmpty) {
      throw GalatAsisten(
        'Alamat backend belum diatur. Jalankan aplikasi dengan --dart-define=CHAT_API_URL=alamat-backend/api/chat.',
      );
    }

    final url = Uri.tryParse(_chatApiUrl);
    if (url == null || !url.hasScheme || !url.hasAuthority) {
      throw GalatAsisten('Alamat backend tidak valid. Periksa CHAT_API_URL.');
    }

    // Pastikan hanya pesan user/assistant yang dikirim ke backend.
    final pesan = riwayat
        .where((p) =>
            (p['role'] == 'user' || p['role'] == 'assistant') &&
            (p['content'] ?? '').trim().isNotEmpty)
        .toList(growable: false);

    if (pesan.isEmpty) {
      throw GalatAsisten('Tulis pertanyaan terlebih dahulu.');
    }

    try {
      final response = await http
          .post(
            url,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'messages': pesan,
              'studentName': nama ?? 'siswa',
            }),
          )
          .timeout(const Duration(seconds: 45));

      final Map<String, dynamic> data;
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
      } catch (_) {
        throw GalatAsisten('Respons server tidak dapat dibaca.');
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw GalatAsisten('Akses ditolak oleh server.');
      }
      if (response.statusCode == 429) {
        throw GalatAsisten(
          'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final pesanServer = data['error']?.toString();
        throw GalatAsisten(
          pesanServer?.isNotEmpty == true
              ? pesanServer!
              : 'Asisten sedang bermasalah (kode ${response.statusCode}).',
        );
      }

      final jawaban = data['reply']?.toString().trim() ?? '';
      if (jawaban.isEmpty) {
        throw GalatAsisten('Asisten tidak memberikan jawaban. Coba lagi.');
      }
      return jawaban;
    } on GalatAsisten {
      rethrow;
    } catch (e) {
      if (e is http.ClientException && kIsWeb) {
        throw GalatAsisten(
          'Tidak dapat menghubungi backend dari browser. Periksa URL dan pengaturan CORS.',
        );
      }
      throw GalatAsisten(
        'Tidak bisa terhubung ke server. Periksa koneksi internet dan alamat backend.',
      );
    }
  }
}
