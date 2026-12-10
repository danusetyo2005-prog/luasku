import 'package:flutter/material.dart';
import 'package:luasku_app/widgets/chat_ai_button.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'package:luasku_app/widgets/menu_card.dart';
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
        floatingActionButton: const ChatAiButton(),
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
            Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF142C50), Color(0xFF315E9C)]), borderRadius: BorderRadius.circular(24)), child: const Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('LUASKU • RUANG SISWA', style: TextStyle(color: Color(0xFFF4DFB3), fontWeight: FontWeight.bold)), SizedBox(height: 12), Text('Jelajahi dunia geometri', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)), Text('Belajar, berlatih, dan berkembang.', style: TextStyle(color: Colors.white70))])), Icon(Icons.interests_outlined, color: Color(0xFFF4DFB3), size: 60)])), const SizedBox(height: 16), const Text('Mulai dari mana?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(st.pemeriksa ? 'MODE PEMERIKSA — semua fitur terbuka. Nilai demo tidak dikirim ke guru.' : 'Ikuti urutannya. Tahap berikutnya terbuka setelah tahap sebelumnya selesai.', style: const TextStyle(color: AppTheme.redup)),
            const SizedBox(height: 8),
            MenuCard(nomor: 1, judul: 'Modul Pembelajaran', subjudul: 'Materi 1, 2, 3 • visualisasi dan latihan', selesai: st.latihan.length == 3, onTap: () => _buka(context, false, '', const MateriScreen())),
            MenuCard(
              nomor: 2, judul: 'Kuis Kontekstual', subjudul: '5 soal cerita sehari-hari',
              selesai: st.kuis != null, terkunci: !st.kuisTerbuka,
              onTap: () => _buka(context, !st.kuisTerbuka, 'Kuis terbuka setelah tiga latihan modul selesai.', const KuisScreen()),
            ),
            MenuCard(
              nomor: 3, judul: 'Mini Game Arsitek Cilik', subjudul: '10 soal bergambar, 3 nyawa', aksen: AppTheme.warna2,
              selesai: st.gamePernah, terkunci: !st.gameTerbuka,
              onTap: () => _buka(context, !st.gameTerbuka, 'Game terbuka setelah kuis selesai.', const GameScreen()),
            ),
            MenuCard(
              nomor: 4, judul: 'Rapor Penilaian', subjudul: 'Rapor dan status ketuntasan',
              terkunci: !st.raporTerbuka,
              onTap: () => _buka(context, !st.raporTerbuka, 'Hasil terbuka setelah kamu bermain game.', const HasilScreen()),
            ),
          ],
        ),
      ),
    );
  }
}
