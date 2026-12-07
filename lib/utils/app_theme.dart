import 'package:flutter/material.dart';

/// Kriteria Ketuntasan Minimal. Ubah di sini bila perlu.
const int kkm = 75;

class AppTheme {
  static const Color latar = Color(0xFFF5F3EE);
  static const Color kartu = Color(0xFFFFFDF9);
  static const Color teks = Color(0xFF2E3A44);
  static const Color redup = Color(0xFF66727B);
  static const Color biru = Color(0xFFA9C8E0);
  static const Color biruTua = Color(0xFF1E4560);
  static const Color hijau = Color(0xFFD3EAD9);
  static const Color merah = Color(0xFFF6DCD8);
  static const Color garis = Color(0xFFE2DDD2);
  static const Color warna1 = Color(0xFFBCD8EE);
  static const Color warna2 = Color(0xFFF1D9B5);

  static ThemeData get terang => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: biruTua),
        scaffoldBackgroundColor: latar,
        appBarTheme: const AppBarTheme(
          backgroundColor: latar,
          foregroundColor: teks,
          elevation: 0,
        ),
      );
}

/// Kotak kartu berwarna lembut yang dipakai di semua layar.
Widget kotak(Widget child, {Color? warna}) => Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warna ?? AppTheme.kartu,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.garis),
        boxShadow: const [BoxShadow(color: Color(0x143C5064), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: child,
    );

/// Kartu pemberitahuan tahap yang masih terkunci.
Widget kartuKunci(String pesan) => kotak(
      Row(children: [
        const Icon(Icons.lock_outline, color: AppTheme.redup),
        const SizedBox(width: 10),
        Expanded(child: Text(pesan)),
      ]),
      warna: AppTheme.merah,
    );
