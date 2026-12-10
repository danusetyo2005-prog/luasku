import 'package:flutter/material.dart';
import '../widgets/audio_penjelasan.dart';
import 'package:luasku_app/widgets/chat_ai_button.dart';
import 'package:luasku_app/data/materi_data.dart';
import 'package:luasku_app/models/soal_model.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'package:luasku_app/widgets/custom_button.dart';
import 'package:luasku_app/widgets/menu_card.dart';
import 'package:luasku_app/widgets/shape_diagram.dart';
import 'contoh_soal_screen.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Tahap 2: simulasi memisahkan dan menggabungkan bangun datar.
class VisualisasiScreen extends StatefulWidget {
  final int modul;
  const VisualisasiScreen({super.key, this.modul = 1});
  @override
  State<VisualisasiScreen> createState() => _VisualisasiScreenState();
}

class _VisualisasiScreenState extends State<VisualisasiScreen> {
  final st = ProgressStore.i;
  late int no = widget.modul;
  double pisah = 0;
  final FlutterTts suara = FlutterTts();
  int sesi = 0;
  void stop() { sesi++; suara.stop(); }
  Future<void> putar() async {
    stop(); final id = sesi;
    await suara.setLanguage('id-ID'); await suara.setSpeechRate(0.45); await suara.awaitSpeakCompletion(true);
    if (!mounted || id != sesi) return;
    setState(() => pisah = 0);
    await suara.speak('Perhatikan bangun gabungan ini.');
    if (!mounted || id != sesi) return;
    setState(() => pisah = 1);
    await suara.speak('Pisahkan menjadi ${_nama.join(' dan ')}. ${m.keterangan}');
    if (!mounted || id != sesi) return;
    setState(() => pisah = 0);
    await suara.speak('Jumlahkan luas kedua bagian untuk memperoleh luas gabungan.');
  }
  @override void dispose() { stop(); super.dispose(); }


  Modul get m => daftarModul[no - 1];

  List<String> get _nama => m.bentuk.jenis == 'house'
      ? ['Persegi panjang', 'Segitiga']
      : m.bentuk.jenis == 'L'
          ? ['Persegi panjang (bawah)', 'Persegi panjang (atas)']
          : ['Persegi panjang', 'Trapesium'];

  Widget _legenda(Color c, String t) => Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 14, height: 14, decoration: BoxDecoration(color: c, border: Border.all(color: AppTheme.teks), borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 6),
          Text(t, style: const TextStyle(fontSize: 13)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final buka = st.bukaVisualisasi(no);
    return Scaffold(
        floatingActionButton: const ChatAiButton(),
      appBar: AppBar(title: const Text('Visualisasi')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PilihModul(terpilih: no, terbuka: st.bukaVisualisasi, onPilih: (n) => setState(() {
              stop();
              no = n;
              pisah = 0;
            })),
        const SizedBox(height: 8),
        if (!buka)
          kartuKunci(!st.modulTerbuka(no) ? 'Selesaikan latihan Modul ${no - 1} dulu.' : 'Pelajari Materi Modul $no dulu.')
        else ...[
          Text(m.nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Pisahkan Bangun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ShapeDiagram(bentuk: m.bentuk, pisah: pisah, ms: 700),
            Wrap(children: [FilledButton.icon(onPressed: putar, icon: const Icon(Icons.play_arrow), label: const Text('Putar animasi')), TextButton(onPressed: stop, child: const Text('Berhenti'))]),
            Slider(value: pisah, onChanged: (v) => setState(() => pisah = v)),
            const Text('Geser untuk memisahkan bagian atas dari bagian bawah.', style: TextStyle(color: AppTheme.redup)),
            const SizedBox(height: 8),
            Wrap(children: [_legenda(AppTheme.warna1, _nama[0]), _legenda(AppTheme.warna2, _nama[1])]),
            const SizedBox(height: 8),
            Text(m.keterangan),
            AudioPenjelasan(teks: 'Geser untuk memisahkan bagian atas dari bagian bawah. ${_nama.join(' dan ')}. ${m.keterangan}'),
          ])),
          CustomButton(
            label: 'Saya sudah paham → Contoh Soal',
            onPressed: () {
              stop();
              st.simulasi.add(no);
              st.simpan();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ContohSoalScreen(modul: no)));
            },
          ),
        ],
      ]),
    );
  }
}
