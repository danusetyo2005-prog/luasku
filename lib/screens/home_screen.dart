import 'package:flutter/material.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'package:luasku_app/widgets/menu_card.dart';
import 'asisten_screen.dart';
import 'contoh_soal_screen.dart';
import 'hasil_screen.dart';
import 'latihan_screen.dart';
import 'materi_screen.dart';
import 'splash_screen.dart';
import 'visualisasi_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _buka(BuildContext c, bool terkunci, String pesan, Widget layar) {
    if (terkunci) {
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('🔒 $pesan')));
    } else {
      Navigator.push(c, MaterialPageRoute(builder: (_) => layar));
    }
  }

  Future<void> _keluar(BuildContext c) async {
    await ProgressStore.i.keluar();
    if (!c.mounted) return;
    Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_) => const SplashScreen(cepat: true)), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final st = ProgressStore.i;
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(st.nama ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text('Kelas ${st.kelas} · ${st.sekolah}', style: const TextStyle(fontSize: 12, color: AppTheme.redup)),
          ]),
          actions: [TextButton(onPressed: () => _keluar(context), child: const Text('Keluar'))],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Mulai dari mana?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('Ikuti urutannya. Tahap berikutnya terbuka setelah tahap sebelumnya selesai.', style: TextStyle(color: AppTheme.redup)),
            const SizedBox(height: 8),
            MenuCard(
              nomor: 1, judul: 'Materi', subjudul: 'Gambar, rumus, dan video',
              selesai: st.materi.length == 3,
              onTap: () => _buka(context, false, '', const MateriScreen()),
            ),
            MenuCard(
              nomor: 2, judul: 'Visualisasi', subjudul: 'Pisahkan dan gabungkan bangun', aksen: AppTheme.warna2,
              selesai: st.simulasi.length == 3, terkunci: st.materi.isEmpty,
              onTap: () => _buka(context, st.materi.isEmpty, 'Pelajari Materi dulu.', const VisualisasiScreen()),
            ),
            MenuCard(
              nomor: 3, judul: 'Contoh Soal', subjudul: 'Dibahas langkah demi langkah',
              selesai: st.contoh.length == 3, terkunci: st.simulasi.isEmpty,
              onTap: () => _buka(context, st.simulasi.isEmpty, 'Selesaikan Visualisasi dulu.', const ContohSoalScreen()),
            ),
            MenuCard(
              nomor: 4, judul: 'Latihan Soal', subjudul: 'Isi langkah demi langkah', aksen: AppTheme.warna2,
              selesai: st.latihan.length == 3, terkunci: st.contoh.isEmpty,
              onTap: () => _buka(context, st.contoh.isEmpty, 'Selesaikan Contoh Soal dulu.', const LatihanScreen()),
            ),
            MenuCard(
              nomor: 5, judul: 'Kuis Kontekstual', subjudul: '5 soal cerita sehari-hari',
              selesai: st.kuis != null, terkunci: !st.kuisTerbuka,
              onTap: () => _buka(context, !st.kuisTerbuka, 'Kuis terbuka setelah tiga latihan modul selesai.', const KuisScreen()),
            ),
            MenuCard(
              nomor: 6, judul: 'Mini Game Arsitek Cilik', subjudul: '10 soal bergambar, 3 nyawa', aksen: AppTheme.warna2,
              selesai: st.gamePernah, terkunci: !st.gameTerbuka,
              onTap: () => _buka(context, !st.gameTerbuka, 'Game terbuka setelah kuis selesai.', const GameScreen()),
            ),
            MenuCard(
              nomor: 7, judul: 'Hasil Belajar', subjudul: 'Rapor dan status ketuntasan',
              terkunci: !st.raporTerbuka,
              onTap: () => _buka(context, !st.raporTerbuka, 'Hasil terbuka setelah kamu bermain game.', const HasilScreen()),
            ),
            MenuCard(
              nomor: 8, judul: 'Tanya Kak Segi', subjudul: 'Asisten chat untuk bertanya materi', aksen: AppTheme.warna2,
              onTap: () => _buka(context, false, '', const AsistenScreen()),
            ),
          ],
        ),
      ),
    );
  }
}
