import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/asisten_service.dart';
import 'package:luasku_app/utils/progress_store.dart';

/// Chat dengan Kak Segi. Permintaan AI dikirim melalui backend OpenAI.
class AsistenScreen extends StatefulWidget {
  /// True hanya jika dibuka dari tombol pada halaman Pembelajaran/Latihan.
  final bool dariHalamanDiizinkan;
  const AsistenScreen({super.key, required this.dariHalamanDiizinkan});
  @override
  State<AsistenScreen> createState() => _AsistenScreenState();
}

class _AsistenScreenState extends State<AsistenScreen> {
  final _c = TextEditingController();
  final _gulung = ScrollController();
  final List<Map<String, String>> _riwayat = [];
  bool _memuat = false;
  String? _galat;

  static const _saran = [
    'Bagaimana cara memisah bangun gabungan?',
    'Kapan pakai rumus trapesium?',
    'Kenapa satuan luas pakai m²?',
  ];

  @override
  void dispose() {
    _c.dispose();
    _gulung.dispose();
    super.dispose();
  }

  void _keBawah() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_gulung.hasClients) {
        _gulung.animateTo(_gulung.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _kirim([String? teks]) async {
    final t = (teks ?? _c.text).trim();
    if (t.isEmpty || _memuat) return;
    setState(() {
      _riwayat.add({'role': 'user', 'content': t});
      _c.clear();
      _memuat = true;
      _galat = null;
    });
    _keBawah();
    try {
      final kirim = _riwayat.length > 12 ? _riwayat.sublist(_riwayat.length - 12) : _riwayat;
      final jawab = await AsistenService.tanya(kirim, nama: ProgressStore.i.nama);
      if (!mounted) return;
      setState(() {
        _riwayat.add({'role': 'assistant', 'content': jawab});
        _memuat = false;
      });
    } on GalatAsisten catch (e) {
      if (!mounted) return;
      setState(() {
        _riwayat.removeLast();
        _c.text = t;
        _memuat = false;
        _galat = e.pesan;
      });
    }
    _keBawah();
  }


  Widget _rumus(String text) {
    text = text.replaceAll('**', '').replaceAll('__', '').replaceAllMapped(RegExp(r'^#{1,6}\s+', multiLine: true), (_) => '');
    final pattern = RegExp(r'\$\$([\s\S]+?)\$\$|\$([^$\n]+)\$|\\\(([\s\S]+?)\\\)|\\\[([\s\S]+?)\\\]');
    final spans = <InlineSpan>[];
    var start = 0;
    for (final m in pattern.allMatches(text)) {
      spans.add(TextSpan(text: text.substring(start, m.start)));
      final formula = m.group(1) ?? m.group(2) ?? m.group(3) ?? m.group(4)!;
      spans.add(WidgetSpan(alignment: PlaceholderAlignment.middle,
        child: Math.tex(formula, onErrorFallback: (_) => Text(formula))));
      start = m.end;
    }
    spans.add(TextSpan(text: text.substring(start)));
    return SelectionArea(child: Text.rich(TextSpan(children: spans, style: const TextStyle(fontSize: 15, color: AppTheme.teks, height: 1.5))));
  }

  Widget _gelembung(Map<String, String> p) {
    final siswa = p['role'] == 'user';
    return Align(
      alignment: siswa ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .8),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: siswa ? AppTheme.biru : AppTheme.kartu,
          border: Border.all(color: AppTheme.garis),
          borderRadius: BorderRadius.circular(16),
        ),
        child: siswa ? SelectableText(p['content'] ?? '') : _rumus(p['content'] ?? ''),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pertahanan UI tambahan: Chat AI tidak bisa dipakai tanpa profil login
    // atau jika layar dipanggil dari luar halaman yang diizinkan.
    if (!ProgressStore.i.masuk || !widget.dariHalamanDiizinkan) {
      return Scaffold(
        appBar: AppBar(title: const Text('Akses Chat AI')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              !ProgressStore.i.masuk
                  ? 'Silakan login terlebih dahulu untuk menggunakan Chat AI.'
                  : 'Chat AI hanya tersedia dari halaman Pembelajaran dan Latihan.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Tanya Kak Segi')),
      body: Column(children: [
        Expanded(
          child: ListView(controller: _gulung, padding: const EdgeInsets.all(16), children: [
            if (_riwayat.isEmpty)
              kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Halo! Aku Kak Segi 👋', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Tanya apa saja tentang luas gabungan bangun datar. Aku akan membimbing pelan-pelan, tidak langsung memberi jawaban akhir.'),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final s in _saran) ActionChip(label: Text(s, style: const TextStyle(fontSize: 12)), onPressed: () => _kirim(s)),
                ]),
              ])),
            for (final p in _riwayat) _gelembung(p),
            if (_memuat) const Padding(padding: EdgeInsets.all(8), child: Align(alignment: Alignment.centerLeft, child: Text('Kak Segi sedang mengetik...', style: TextStyle(color: AppTheme.redup)))),
            if (_galat != null) kotak(Text(_galat!), warna: AppTheme.merah),
          ]),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _c,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _kirim(),
                  decoration: InputDecoration(
                    hintText: 'Tulis pertanyaanmu...',
                    filled: true,
                    fillColor: AppTheme.kartu,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _memuat ? null : _kirim, icon: const Icon(Icons.send)),
            ]),
          ),
        ),
      ]),
    );
  }
}
