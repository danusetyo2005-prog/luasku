import 'package:flutter/material.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'package:luasku_app/widgets/custom_button.dart';
import 'home_screen.dart';
import '../utils/ruang_service.dart';
import 'guru_screen.dart';

/// Layar pembuka. Jika belum masuk, menampilkan lobi pendaftaran (nama, kelas, sekolah).
class SplashScreen extends StatefulWidget {
  final bool cepat;
  const SplashScreen({super.key, this.cepat = false});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final nama = TextEditingController(), kelas = TextEditingController(), sekolah = TextEditingController();
  bool tampil = false, formulir = false;
  String galat = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => tampil = true);
    });
    Future.delayed(Duration(milliseconds: widget.cepat ? 200 : 1600), () {
      if (!mounted) return;
      if (ProgressStore.i.masuk) {
        _keHome();
      } else {
        setState(() => formulir = true);
      }
    });
  }

  @override
  void dispose() {
    nama.dispose();
    kelas.dispose();
    sekolah.dispose();
    super.dispose();
  }

  void _keHome() => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));

  Future<void> _masuk() async {
    final n = nama.text.trim(), k = kelas.text.trim().toUpperCase(), s = sekolah.text.trim();
    if (n.isEmpty || k.isEmpty || s.isEmpty) {
      setState(() => galat = 'Nama, kelas, dan sekolah wajib diisi ya.');
      return;
    }
    await ProgressStore.i.masukAkun(n, k, s);
    if (mounted) _keHome();
  }

  Future<void> _masukPemeriksa() async {
    String sandi = '';
    final izin = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Akses pemeriksa'),
      content: TextField(obscureText: true, onChanged: (v) => sandi = v, decoration: const InputDecoration(labelText: 'Password pemeriksa')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Masuk'))],
    ));
    if (izin != true || !mounted) return;
    try {
      await RuangService.request('pemeriksa', body: {'password': sandi});
      if (!mounted) return;
      await ProgressStore.i.masukPemeriksa();
      if (mounted) _keHome();
    } catch (_) { if (mounted) setState(() => galat = 'Password pemeriksa salah atau server belum aktif.'); }
  }

  Widget _isian(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: AppTheme.latar,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final logo = AnimatedOpacity(
      opacity: tampil ? 1 : 0,
      duration: const Duration(milliseconds: 900),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppTheme.warna1, AppTheme.warna2]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(children: [
          Text('📐', style: TextStyle(fontSize: 44)),
          SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Luasku', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.teks)),
              Text('Belajar luas gabungan bangun datar pelan-pelan', style: TextStyle(color: AppTheme.redup)),
            ]),
          ),
        ]),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: formulir
            ? ListView(padding: const EdgeInsets.all(20), children: [
                logo,
                const SizedBox(height: 12),
                kotak(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Masuk atau Daftar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Pakai data yang sama untuk melanjutkan belajar.', style: TextStyle(color: AppTheme.redup)),
                  const SizedBox(height: 14),
                  _isian('Nama Lengkap', nama),
                  _isian('Kelas (contoh: 7A)', kelas),
                  _isian('Nama Sekolah', sekolah),
                  if (galat.isNotEmpty)
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(galat, style: const TextStyle(color: Colors.red))),
                  CustomButton(label: 'Masuk sebagai siswa', onPressed: _masuk),
                  OutlinedButton.icon(onPressed: () async { await _masukPemeriksa(); }, icon: const Icon(Icons.fact_check), label: const Text('Masuk sebagai pemeriksa')),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuruScreen())), icon: const Icon(Icons.school), label: const Text('Masuk sebagai guru')),
                ])),
              ])
            : Center(child: Padding(padding: const EdgeInsets.all(24), child: logo)),
      ),
    );
  }
}
