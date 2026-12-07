import 'package:flutter/material.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/asisten_service.dart';
import 'package:luasku_app/utils/progress_store.dart';

/// Chat dengan Kak Segi, asisten belajar. Memakai kunci API (app key).
class AsistenScreen extends StatefulWidget {
  const AsistenScreen({super.key});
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

  Future<void> _aturKunci() async {
    final ctrl = TextEditingController(text: AsistenService.kunciDariBuild ? '' : await AsistenService.kunci());
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kunci API (app key)'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(AsistenService.kunciDariBuild
              ? 'Kunci sudah diberikan saat build. Kolom ini tidak dipakai.'
              : 'Tempel kunci API di sini. Kunci disimpan di HP ini saja.'),
          const SizedBox(height: 10),
          TextField(
            controller: ctrl,
            obscureText: true,
            enabled: !AsistenService.kunciDariBuild,
            decoration: const InputDecoration(hintText: 'sk-ant-...', border: OutlineInputBorder()),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          if (!AsistenService.kunciDariBuild)
            FilledButton(
              onPressed: () async {
                await AsistenService.simpanKunci(ctrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
        ],
      ),
    );
    ctrl.dispose();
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
        child: SelectableText(p['content'] ?? '', style: const TextStyle(fontSize: 15, color: AppTheme.teks)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tanya Kak Segi'),
        actions: [IconButton(icon: const Icon(Icons.key), tooltip: 'Kunci API', onPressed: _aturKunci)],
      ),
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
