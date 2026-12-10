import 'package:flutter/material.dart';
import 'package:luasku_app/utils/app_theme.dart';

class MenuCard extends StatelessWidget {
  final int nomor;
  final String judul, subjudul;
  final bool selesai, terkunci;
  final VoidCallback onTap;
  final Color aksen;
  const MenuCard({
    super.key,
    required this.nomor,
    required this.judul,
    required this.subjudul,
    required this.onTap,
    this.selesai = false,
    this.terkunci = false,
    this.aksen = AppTheme.warna1,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: terkunci ? .6 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: kotak(
          Row(
            children: [
              CircleAvatar(
                backgroundColor: terkunci ? AppTheme.garis : aksen,
                child: Text('$nomor', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.teks)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.teks)),
                    Text(subjudul, style: const TextStyle(fontSize: 13, color: AppTheme.redup)),
                  ],
                ),
              ),
              Icon(
                terkunci ? Icons.lock_outline : (selesai ? Icons.check_circle : Icons.chevron_right),
                color: selesai ? Colors.green : AppTheme.redup,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pemilih Modul 1-3 (gembok bila belum terbuka).
class PilihModul extends StatelessWidget {
  final int terpilih;
  final bool Function(int) terbuka;
  final void Function(int) onPilih;
  const PilihModul({super.key, required this.terpilih, required this.terbuka, required this.onPilih});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (var n = 1; n <= 3; n++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: ChoiceChip(
              label: Center(child: Text(terbuka(n) ? 'Modul $n' : '🔒 Modul $n', style: const TextStyle(fontSize: 13))),
              selected: terpilih == n,
              onSelected: (_) => onPilih(n),
            ),
          ),
        ),
    ]);
  }
}
