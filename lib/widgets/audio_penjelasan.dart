import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
class AudioPenjelasan extends StatefulWidget {
  final String teks;
  const AudioPenjelasan({super.key, required this.teks});
  @override State<AudioPenjelasan> createState() => _AudioPenjelasanState();
}
class _AudioPenjelasanState extends State<AudioPenjelasan> {
  static final FlutterTts tts = FlutterTts();
  String pesan = '';
  Future<void> putar() async {
    try {
      await tts.stop();
      await tts.setLanguage('id-ID');
      await tts.setSpeechRate(0.45);
      await tts.speak(widget.teks.replaceAll('×', ' kali ').replaceAll('÷', ' dibagi ').replaceAll('²', ' kuadrat ').replaceAll('=', ' sama dengan '));
      if (mounted) setState(() => pesan = '');
    } catch (_) { if (mounted) setState(() => pesan = 'Suara Indonesia belum tersedia di perangkat.'); }
  }
  @override void didUpdateWidget(covariant AudioPenjelasan oldWidget) { super.didUpdateWidget(oldWidget); if (oldWidget.teks != widget.teks) tts.stop(); }
  @override void dispose() { tts.stop(); super.dispose(); }
  @override Widget build(BuildContext context) => Column(children: [Wrap(spacing: 8, children: [OutlinedButton.icon(onPressed: putar, icon: const Icon(Icons.volume_up), label: const Text('Dengarkan / ulangi')), IconButton(tooltip: 'Jeda', onPressed: () async { await tts.pause(); }, icon: const Icon(Icons.pause)), IconButton(tooltip: 'Hentikan', onPressed: () async { await tts.stop(); }, icon: const Icon(Icons.stop))]), if (pesan.isNotEmpty) Text(pesan)]);
}
