import 'package:flutter/material.dart';
import 'package:luasku_app/models/soal_model.dart';
import 'package:luasku_app/utils/app_theme.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool tonal;
  const CustomButton({super.key, required this.label, this.onPressed, this.tonal = false});

  @override
  Widget build(BuildContext context) {
    final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final gaya = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: tonal ? AppTheme.teks : null);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: tonal
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(shape: bentuk, side: const BorderSide(color: AppTheme.garis)),
              child: Text(label, style: gaya),
            )
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                shape: bentuk,
                backgroundColor: AppTheme.biru,
                foregroundColor: AppTheme.biruTua,
                disabledBackgroundColor: AppTheme.garis,
              ),
              child: Text(label, style: gaya),
            ),
    );
  }
}

/// Input jawaban: tombol pilihan untuk soal pilihan ganda, atau kolom angka.
/// Beri `key: ValueKey(nomorSoal)` agar isian ter-reset di tiap soal.
class InputJawaban extends StatefulWidget {
  final Soal soal;
  final void Function(Object) onJawab;
  const InputJawaban({super.key, required this.soal, required this.onJawab});

  @override
  State<InputJawaban> createState() => _InputJawabanState();
}

class _InputJawabanState extends State<InputJawaban> {
  final c = TextEditingController();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.soal;
    if (s.pilihan) {
      return Column(
        children: [
          for (var i = 0; i < s.opsi.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: OutlinedButton(
                onPressed: () => widget.onJawab(i),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  alignment: Alignment.centerLeft,
                  foregroundColor: AppTheme.teks,
                  side: const BorderSide(color: AppTheme.garis),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(s.opsi[i], textAlign: TextAlign.left, style: const TextStyle(fontSize: 15)),
              ),
            ),
        ],
      );
    }
    return Column(
      children: [
        TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Tulis angka',
            filled: true,
            fillColor: AppTheme.kartu,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 8),
        CustomButton(
          label: 'Periksa',
          onPressed: () {
            if (c.text.trim().isNotEmpty) widget.onJawab(c.text);
          },
        ),
      ],
    );
  }
}
