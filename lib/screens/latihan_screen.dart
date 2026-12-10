import 'package:flutter/material.dart';
import 'package:luasku_app/data/materi_data.dart';
import 'package:luasku_app/data/soal_data.dart';
import 'package:luasku_app/models/soal_model.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'package:luasku_app/widgets/custom_button.dart';
import 'package:luasku_app/widgets/chat_ai_button.dart';
import 'package:luasku_app/widgets/menu_card.dart';
import 'package:luasku_app/widgets/shape_diagram.dart';

/// Tahap 4: latihan bertahap per modul (petunjuk bertingkat, umpan balik langsung).
/// File ini juga memuat KuisScreen dan GameScreen (di bagian bawah) agar jumlah file layar tetap sama.
class LatihanScreen extends StatefulWidget {
  final int modul;
  const LatihanScreen({super.key, this.modul = 1});
  @override
  State<LatihanScreen> createState() => _LatihanScreenState();
}

class _LatihanScreenState extends State<LatihanScreen> {
  final st = ProgressStore.i;
  late int no = widget.modul;
  bool mulai = false, selesai = false, benar = false;
  int i = 0, salah = 0, petunjuk = 0;
  String pesan = '';
  List<double> kredit = [];

  List<Soal> get soal => latihanModul[no - 1];

  void _jawab(Object v) {
    if (soal[i].cek(v)) {
      setState(() {
        benar = true;
        pesan = '';
        kredit.add(salah == 0 && petunjuk == 0 ? 1 : .5);
      });
    } else {
      setState(() {
        salah++;
        pesan = 'Belum pas, tidak apa-apa. Coba lagi pelan-pelan.';
      });
    }
  }

  void _lanjut() {
    if (i + 1 >= soal.length) {
      final skor = (kredit.reduce((a, b) => a + b) / soal.length * 100).round();
      st.latihan[no] = skor;
      st.detailLatihan[no] = List.of(kredit);
      st.simpan();
      setState(() => selesai = true);
    } else {
      setState(() {
        i++;
        salah = 0;
        petunjuk = 0;
        benar = false;
        pesan = '';
      });
    }
  }

  void _reset({required bool lagi}) => setState(() {
        mulai = lagi;
        i = 0;
        salah = 0;
        petunjuk = 0;
        benar = false;
        selesai = false;
        pesan = '';
        kredit = [];
      });

  @override
  Widget build(BuildContext context) {
    final diKerjakan = mulai && !selesai;
    return Scaffold(
      appBar: AppBar(title: const Text('Latihan Soal')),
      floatingActionButton: const ChatAiButton(),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (!mulai) ..._awal() else if (selesai) _hasil() else _soal(),
        if (diKerjakan) const SizedBox(height: 4),
      ]),
    );
  }

  List<Widget> _awal() {
    final m = daftarModul[no - 1];
    return [
      PilihModul(terpilih: no, terbuka: st.bukaLatihan, onPilih: (n) => setState(() => no = n)),
      const SizedBox(height: 8),
      if (!st.bukaLatihan(no))
        kartuKunci(!st.modulTerbuka(no) ? 'Selesaikan latihan Modul ${no - 1} dulu.' : 'Selesaikan Contoh Soal Modul $no dulu.')
      else
        kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m.nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('${soal.length} soal. Isi langkah demi langkah, petunjuk boleh diminta.'),
          if (st.latihan[no] != null) Text('Skor sebelumnya: ${st.latihan[no]}', style: const TextStyle(color: AppTheme.redup)),
          const SizedBox(height: 12),
          CustomButton(label: 'Mulai Latihan', onPressed: () => _reset(lagi: true)),
        ])),
    ];
  }

  Widget _hasil() {
    final skor = st.latihan[no] ?? 0;
    return kotak(Column(children: [
      const Text('Latihan selesai', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Text('$skor', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
      Text(skor >= kkm ? 'Hebat, kamu sudah paham!' : 'Bagus sudah mencoba. Ulangi sekali lagi supaya makin mantap.'),
      const SizedBox(height: 12),
      CustomButton(label: 'Ulangi', tonal: true, onPressed: () => _reset(lagi: true)),
      const SizedBox(height: 8),
      CustomButton(label: 'Pilih modul lain', onPressed: () => _reset(lagi: false)),
    ]));
  }

  Widget _soal() {
    final m = daftarModul[no - 1];
    final s = soal[i];
    return kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Modul $no · Langkah ${i + 1} dari ${soal.length}', style: const TextStyle(color: AppTheme.redup)),
      const SizedBox(height: 8),
      ShapeDiagram(bentuk: m.bentuk, tinggi: 220),
      const SizedBox(height: 6),
      Text(m.keterangan, style: const TextStyle(color: AppTheme.redup, fontSize: 13)),
      const SizedBox(height: 10),
      Text(s.pertanyaan, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      if (benar) ...[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppTheme.hijau, borderRadius: BorderRadius.circular(12)),
          child: Text('Benar. ${s.pembahasan}'),
        ),
        const SizedBox(height: 10),
        CustomButton(label: i + 1 >= soal.length ? 'Selesai' : 'Lanjut', onPressed: _lanjut),
      ] else ...[
        InputJawaban(key: ValueKey(i), soal: s, onJawab: _jawab),
        if (pesan.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.merah, borderRadius: BorderRadius.circular(12)),
            child: Text(pesan),
          ),
        for (var k = 0; k < petunjuk && k < s.petunjuk.length; k++)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.latar, borderRadius: BorderRadius.circular(12)),
            child: Text('Petunjuk ${k + 1}: ${s.petunjuk[k]}'),
          ),
        if (petunjuk < s.petunjuk.length)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: CustomButton(label: 'Minta petunjuk', tonal: true, onPressed: () => setState(() => petunjuk++)),
          ),
      ],
    ]));
  }
}

// ---------- Kuis Kontekstual ----------
/// Kuis sehari-hari: 5 soal, hanya satu kali, tidak bisa ditinggal sebelum selesai.
class KuisScreen extends StatefulWidget {
  const KuisScreen({super.key});
  @override
  State<KuisScreen> createState() => _KuisScreenState();
}

class _KuisScreenState extends State<KuisScreen> {
  final st = ProgressStore.i;
  int i = -1;
  List<int> pilih = [];
  bool dijawab = false;

  bool get berjalan => i >= 0 && i < soalKuis.length;

  void _lanjut() {
    if (i + 1 >= soalKuis.length) {
      final benar = [for (var k = 0; k < soalKuis.length; k++) if (pilih[k] == soalKuis[k].jawaban.toInt()) 1].length;
      st.kuis = benar * 20;
      st.jawabanKuis = List.of(pilih);
      st.simpan();
    }
    setState(() {
      i++;
      dijawab = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !berjalan,
      child: Scaffold(
        appBar: AppBar(title: const Text('Kuis Sehari-hari'), automaticallyImplyLeading: !berjalan),
        body: ListView(padding: const EdgeInsets.all(16), children: [_isi()]),
      ),
    );
  }

  Widget _isi() {
    if (i < 0 && st.kuis != null) {
      return kotak(Column(children: [
        const Text('Kuis sudah dikerjakan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('${st.kuis}', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
        const Text('Kuis hanya bisa sekali. Pembahasan ada di Rapor.'),
        const SizedBox(height: 12),
        CustomButton(label: 'Kembali', onPressed: () => Navigator.pop(context)),
      ]));
    }
    if (i < 0) {
      return kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Siap?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('5 soal cerita. Kuis hanya bisa sekali dan tidak bisa ditinggal sebelum selesai.'),
        const SizedBox(height: 12),
        CustomButton(label: 'Mulai Kuis', onPressed: () => setState(() => i = 0)),
      ]));
    }
    if (i >= soalKuis.length) {
      return kotak(Column(children: [
        const Text('Kuis selesai', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('${st.kuis}', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
        const Text('Lanjut ke Mini Game. Pembahasan ada di Rapor.'),
        const SizedBox(height: 12),
        CustomButton(label: 'Kembali', onPressed: () => Navigator.pop(context)),
      ]));
    }
    final s = soalKuis[i];
    final kunci = s.jawaban.toInt();
    return kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Soal ${i + 1} dari ${soalKuis.length}', style: const TextStyle(color: AppTheme.redup)),
      const SizedBox(height: 8),
      Text(s.pertanyaan, style: const TextStyle(fontSize: 17)),
      const SizedBox(height: 8),
      for (var k = 0; k < s.opsi.length; k++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: OutlinedButton(
            onPressed: dijawab
                ? null
                : () => setState(() {
                      pilih.add(k);
                      dijawab = true;
                    }),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              alignment: Alignment.centerLeft,
              foregroundColor: AppTheme.teks,
              disabledForegroundColor: AppTheme.teks,
              backgroundColor: dijawab ? (k == kunci ? AppTheme.hijau : (k == pilih[i] ? AppTheme.merah : null)) : null,
              side: const BorderSide(color: AppTheme.garis),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(s.opsi[k]),
          ),
        ),
      if (dijawab) ...[
        const SizedBox(height: 8),
        Text(pilih[i] == kunci ? 'Benar!' : 'Belum tepat.', style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(s.pembahasan),
        const SizedBox(height: 10),
        CustomButton(label: i + 1 >= soalKuis.length ? 'Selesai' : 'Lanjut', onPressed: _lanjut),
      ],
    ]));
  }
}

// ---------- Mini Game Arsitek Cilik ----------
/// Arsitek Cilik: 10 soal bergambar, 3 nyawa, ada skor. Tidak bisa ditinggal sebelum selesai.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final st = ProgressStore.i;
  int i = -1, nyawa = 3, skor = 0;
  bool? hasil;

  bool get selesai => i >= 0 && (nyawa <= 0 || i >= soalGame.length);
  bool get berjalan => i >= 0 && !selesai;

  void _jawab(Object v) {
    final g = soalGame[i];
    final ok = g.soal.cek(v);
    setState(() {
      hasil = ok;
      if (ok) {
        skor += g.poin;
      } else {
        nyawa--;
      }
    });
  }

  void _lanjut() {
    if (nyawa <= 0 || i + 1 >= soalGame.length) {
      if (skor > st.game) st.game = skor;
      st.gamePernah = true;
      st.simpan();
    }
    setState(() {
      hasil = null;
      i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !berjalan,
      child: Scaffold(
        appBar: AppBar(title: const Text('Arsitek Cilik'), automaticallyImplyLeading: !berjalan),
        body: ListView(padding: const EdgeInsets.all(16), children: [_isi()]),
      ),
    );
  }

  Widget _isi() {
    if (i < 0) {
      return kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Arsitek Cilik', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('10 soal bergambar. Nyawa 3. Game tidak bisa ditinggal sebelum selesai.'),
        Text('Skor tertinggi: ${st.game == 0 ? '-' : st.game}', style: const TextStyle(color: AppTheme.redup)),
        const SizedBox(height: 12),
        CustomButton(label: 'Mulai Game', onPressed: () => setState(() => i = 0)),
      ]));
    }
    if (selesai) {
      return kotak(Column(children: [
        Text(nyawa > 0 ? 'Arsitek hebat!' : 'Nyawa habis', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text('Skor $skor', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
        Text('Skor tertinggi: ${st.game}', style: const TextStyle(color: AppTheme.redup)),
        const SizedBox(height: 12),
        CustomButton(
          label: 'Main lagi',
          tonal: true,
          onPressed: () => setState(() {
            i = 0;
            nyawa = 3;
            skor = 0;
            hasil = null;
          }),
        ),
        const SizedBox(height: 8),
        CustomButton(label: 'Kembali', onPressed: () => Navigator.pop(context)),
      ]));
    }
    final g = soalGame[i];
    return kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Soal ${i + 1}/${soalGame.length} · ${'❤' * nyawa}'),
        Text('Skor $skor', style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 8),
      Text(g.judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      ShapeDiagram(bentuk: g.bentuk, tinggi: 280, realistis: true),
      const SizedBox(height: 6),
      Text(g.keterangan, style: const TextStyle(color: AppTheme.redup, fontSize: 13)),
      const SizedBox(height: 8),
      Text(g.soal.pertanyaan, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      if (hasil == null)
        InputJawaban(key: ValueKey(i), soal: g.soal, onJawab: _jawab)
      else ...[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: hasil! ? AppTheme.hijau : AppTheme.merah, borderRadius: BorderRadius.circular(12)),
          child: Text(hasil! ? 'Benar! +${g.poin}' : 'Belum tepat. Jawabannya: ${g.soal.kunci}'),
        ),
        const SizedBox(height: 10),
        CustomButton(label: 'Lanjut', onPressed: _lanjut),
      ],
    ]));
  }
}
