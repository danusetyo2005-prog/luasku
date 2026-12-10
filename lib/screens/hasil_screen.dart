import 'package:flutter/material.dart';
import 'package:luasku_app/widgets/chat_ai_button.dart';
import 'package:luasku_app/data/soal_data.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';

class HasilScreen extends StatelessWidget {
  const HasilScreen({super.key});

  Widget _baris(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [Expanded(child: Text(a)), Text(b, style: const TextStyle(fontWeight: FontWeight.bold))]),
      );

  @override
  Widget build(BuildContext context) {
    final st = ProgressStore.i;
    final rata = st.rataRata;
    final lemah = [for (var k = 1; k <= 3; k++) if ((st.latihan[k] ?? 0) < kkm) k];
    return Scaffold(
        floatingActionButton: const ChatAiButton(),
      appBar: AppBar(title: const Text('Hasil Belajar')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (st.pemeriksa) const Text('Rapor demonstrasi — tidak dikirim ke guru.') else
        FilledButton.icon(icon: const Icon(Icons.cloud_upload), label: const Text('Kirim nilai ke guru'), onPressed: () async {
          try { await st.sinkronNilai(); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nilai terkirim.'))); } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengirim nilai. Coba lagi.'))); }
        }),
        kotak(Column(children: [
          _baris('Nama', st.nama ?? '-'),
          _baris('Kelas', st.kelas ?? '-'),
          _baris('Sekolah', st.sekolah ?? '-'),
        ])),
        kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Skor', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          for (var k = 1; k <= 3; k++) _baris('Latihan Modul $k', '${st.latihan[k] ?? '-'}'),
          _baris('Kuis Kontekstual', '${st.kuis ?? '-'}'),
          _baris('Skor tertinggi Mini Game', st.game == 0 ? '-' : '${st.game}'),
        ])),
        kotak(
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Status Ketuntasan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(st.tuntas ? 'Tuntas' : 'Belum Tuntas', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(rata != null ? 'Rata-rata latihan dan kuis: $rata (KKM $kkm).' : 'Selesaikan tiga latihan modul dan kuis dulu.'),
            if (!st.tuntas && lemah.isNotEmpty) Text('Saran: ulangi Modul ${lemah.join(', ')}.'),
          ]),
          warna: st.tuntas ? AppTheme.hijau : AppTheme.merah,
        ),
        kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Rincian Latihan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          for (var k = 1; k <= 3; k++)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Modul $k: ${st.detailLatihan[k] == null ? 'belum dikerjakan' : st.detailLatihan[k]!.map((c) => c == 1 ? '✓' : '~').join(' ')}'),
            ),
          const Padding(padding: EdgeInsets.only(top: 6), child: Text('✓ benar langsung, ~ dibantu petunjuk atau percobaan ulang', style: TextStyle(color: AppTheme.redup, fontSize: 12))),
        ])),
        kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Rincian Kuis', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          if (st.kuis == null || st.jawabanKuis.length < soalKuis.length)
            const Text('Kuis belum dikerjakan.', style: TextStyle(color: AppTheme.redup))
          else
            for (var k = 0; k < soalKuis.length; k++)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${st.jawabanKuis[k] == soalKuis[k].jawaban.toInt() ? '✓' : '✗'} Soal ${k + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Jawabanmu: ${soalKuis[k].opsi[st.jawabanKuis[k]]}'
                      '${st.jawabanKuis[k] == soalKuis[k].jawaban.toInt() ? '' : ' · Benar: ${soalKuis[k].kunci}'}',
                      style: const TextStyle(color: AppTheme.redup, fontSize: 13)),
                  Text(soalKuis[k].pembahasan),
                ]),
              ),
        ])),
      ]),
    );
  }
}
