import 'package:flutter/material.dart';
import 'package:luasku_app/data/materi_data.dart';
import 'package:luasku_app/models/soal_model.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'package:luasku_app/widgets/custom_button.dart';
import 'package:luasku_app/widgets/menu_card.dart';
import 'package:luasku_app/widgets/shape_diagram.dart';
import 'visualisasi_screen.dart';

/// Tahap 1: pelajaran bergambar, tabel rumus, dan slot video.
class MateriScreen extends StatefulWidget {
  final int modul; // 1..3
  const MateriScreen({super.key, this.modul = 1});
  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen> {
  final st = ProgressStore.i;
  late int no = widget.modul;
  int si = 0;

  Modul get m => daftarModul[no - 1];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Materi')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PilihModul(terpilih: no, terbuka: st.bukaMateri, onPilih: (n) => setState(() {
              no = n;
              si = 0;
            })),
        const SizedBox(height: 8),
        if (!st.bukaMateri(no)) kartuKunci('Selesaikan latihan Modul ${no - 1} dulu.') else ..._isi(),
      ]),
    );
  }

  List<Widget> _isi() {
    final s = m.slide[si];
    return [
      Text(m.nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      kotak(Column(children: [
        const Text('Pelajaran Bergambar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ShapeDiagram(bentuk: m.bentuk, pisah: s.pisah, sorot: s.sorot),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 46),
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: s.rumus != null ? AppTheme.hijau : null, borderRadius: BorderRadius.circular(12)),
          child: Text(s.rumus ?? '', textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < m.slide.length; i++)
            Container(
              width: 10, height: 10, margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(shape: BoxShape.circle, color: i == si ? AppTheme.biruTua : AppTheme.garis),
            ),
        ]),
        const SizedBox(height: 6),
        Text('${si + 1}. ${s.teks}', style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: CustomButton(label: '◀ Balik', tonal: true, onPressed: si > 0 ? () => setState(() => si--) : null)),
          const SizedBox(width: 8),
          Expanded(child: CustomButton(label: 'Lanjut ▶', onPressed: si < m.slide.length - 1 ? () => setState(() => si++) : null)),
        ]),
      ])),
      kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Tabel Rumus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        for (final r in m.rumus)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [Expanded(child: Text(r[0])), Text(r[1], style: const TextStyle(fontWeight: FontWeight.bold))]),
          ),
      ])),
      kotak(const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Video Penjelasan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text('Tempat video materi. Lihat README untuk cara memasang video (paket video_player).', style: TextStyle(color: AppTheme.redup)),
      ])),
      CustomButton(
        label: 'Lanjut ke Visualisasi →',
        onPressed: () {
          st.materi.add(no);
          st.simpan();
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => VisualisasiScreen(modul: no)));
        },
      ),
    ];
  }
}
