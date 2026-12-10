import 'package:flutter/material.dart';
import '../widgets/audio_penjelasan.dart';
import 'package:luasku_app/widgets/chat_ai_button.dart';
import 'package:luasku_app/data/soal_data.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'package:luasku_app/widgets/custom_button.dart';
import 'package:luasku_app/widgets/menu_card.dart';
import 'package:luasku_app/widgets/shape_diagram.dart';
import 'latihan_screen.dart';

/// Tahap 3: contoh soal dibahas bertahap. Jawaban akhir baru muncul setelah semua langkah dibuka.
class ContohSoalScreen extends StatefulWidget {
  final int modul;
  const ContohSoalScreen({super.key, this.modul = 1});
  @override
  State<ContohSoalScreen> createState() => _ContohSoalScreenState();
}

class _ContohSoalScreenState extends State<ContohSoalScreen> {
  final st = ProgressStore.i;
  late int no = widget.modul;
  int tampil = 0;

  @override
  Widget build(BuildContext context) {
    final c = daftarContoh[no - 1];
    final buka = st.bukaContoh(no);
    final tuntas = tampil >= c.langkah.length;
    return Scaffold(
        floatingActionButton: const ChatAiButton(),
      appBar: AppBar(title: const Text('Contoh Soal')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PilihModul(terpilih: no, terbuka: st.bukaContoh, onPilih: (n) => setState(() {
              no = n;
              tampil = 0;
            })),
        const SizedBox(height: 8),
        if (!buka)
          kartuKunci(!st.modulTerbuka(no) ? 'Selesaikan latihan Modul ${no - 1} dulu.' : 'Selesaikan Visualisasi Modul $no dulu.')
        else ...[
          kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ShapeDiagram(bentuk: c.bentuk, pisah: tampil > 0 ? 1 : 0, tinggi: 220),
            const SizedBox(height: 8),
            Text(c.soal, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            AudioPenjelasan(teks: [c.soal, ...c.langkah.take(tampil), if (tuntas) c.jawaban.toString()].join('. ')),
          ])),
          for (var k = 0; k < tampil; k++)
            kotak(Text('Langkah ${k + 1}. ${c.langkah[k]}', style: const TextStyle(fontSize: 15)), warna: AppTheme.latar),
          if (!tuntas)
            CustomButton(label: tampil == 0 ? 'Mulai: lihat langkah 1' : 'Lihat langkah berikutnya', onPressed: () => setState(() => tampil++))
          else ...[
            kotak(Text('Jawaban: ${c.jawaban}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), warna: AppTheme.hijau),
            CustomButton(
              label: 'Lanjut ke Latihan →',
              onPressed: () {
                st.contoh.add(no);
                st.simpan();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LatihanScreen(modul: no)));
              },
            ),
          ],
        ],
      ]),
    );
  }
}
