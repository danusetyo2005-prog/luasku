import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:luasku_app/models/soal_model.dart';
import 'package:luasku_app/utils/app_theme.dart';

/// Gambar bangun gabungan yang bisa dipisah (pisah 0..1), lengkap dengan garis ukuran.
class ShapeDiagram extends StatelessWidget {
  final BentukGabungan bentuk;
  final double pisah;
  final int sorot; // 0 semua, 1 bawah, 2 atas
  final double tinggi;
  final bool realistis;
  final int ms; // lama animasi (ms)
  const ShapeDiagram({
    super.key,
    required this.bentuk,
    this.pisah = 0,
    this.sorot = 0,
    this.tinggi = 240,
    this.ms = 700,
    this.realistis = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: tinggi,
      width: double.infinity,
      decoration: BoxDecoration(color: AppTheme.latar, borderRadius: BorderRadius.circular(14)),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: pisah),
        duration: Duration(milliseconds: ms),
        curve: Curves.easeInOut,
        builder: (context, v, _) => CustomPaint(size: Size.infinite, painter: _Lukis(bentuk, v, sorot, realistis)),
      ),
    );
  }
}

class _Lukis extends CustomPainter {
  final BentukGabungan b;
  final double pisah;
  final int sorot;
  final bool realistis;
  _Lukis(this.b, this.pisah, this.sorot, this.realistis);

  @override
  void paint(Canvas canvas, Size size) {
    final w = b.lebar, h = b.tinggi;
    final sc = math.min(200 / w, 130 / h);
    const oy = 52.0;
    final ox = (300 - w * sc) / 2;
    final vh = oy + h * sc + 34;
    final s = math.min(size.width / 300, size.height / vh);
    canvas.save();
    canvas.translate((size.width - 300 * s) / 2, (size.height - vh * s) / 2);
    canvas.scale(s);
    _bagian(canvas, b.bawah, AppTheme.warna1, ox, oy, sc, sorot == 2 ? .28 : 1, 0, 'b',
        b.emoji.isNotEmpty ? b.emoji[0] : null);
    for (final d in b.dims.where((d) => d.grup == 'w')) {
      _dim(canvas, d, ox, oy, sc, 1 - pisah);
    }
    _bagian(canvas, b.atas, AppTheme.warna2, ox, oy, sc, sorot == 1 ? .28 : 1, pisah * 26, 't',
        b.emoji.length > 1 ? b.emoji[1] : null);
    canvas.restore();
  }

  void _bagian(Canvas c, List<List<double>> pts, Color warna, double ox, double oy, double sc,
      double a, double lift, String grup, String? emoji) {
    c.save();
    c.translate(0, -lift);
    final path = Path()..moveTo(ox + pts[0][0] * sc, oy + pts[0][1] * sc);
    var cx = 0.0, cy = 0.0;
    for (var i = 0; i < pts.length; i++) {
      if (i > 0) path.lineTo(ox + pts[i][0] * sc, oy + pts[i][1] * sc);
      cx += pts[i][0];
      cy += pts[i][1];
    }
    path.close();
    final al = (a * 255).round();
    if (realistis) {
      c.drawPath(path.shift(const Offset(12, -9)), Paint()..color = const Color(0xFF64748B));
      c.drawPath(path.shift(const Offset(6, -4)), Paint()..color = const Color(0xFF94A3B8));
    }
    c.drawPath(path, Paint()..color = realistis ? (b.jenis == 'house' && grup == 't' ? const Color(0xFFB45339) : const Color(0xFFDCC7A4)) : warna.withAlpha(al));
    if (realistis) {
      c.save(); c.clipPath(path);
      final r = path.getBounds();
      if (b.jenis == 'house' && grup == 'b' && (b.emoji.contains('🚪') || b.emoji.contains('🏫'))) {
        final door = Rect.fromLTWH(r.center.dx-r.width*.09,r.bottom-r.height*.65,r.width*.18,r.height*.65);
        c.drawRect(door,Paint()..color=const Color(0xFF795548));
        for (final x in [r.left+r.width*.12,r.right-r.width*.34]) {
          final win=Rect.fromLTWH(x,r.top+r.height*.18,r.width*.22,r.height*.34);
          c.drawRect(win,Paint()..color=const Color(0xFF32536C));
          c.drawRect(win.deflate(2),Paint()..color=const Color(0xFFBDE7FA));
          c.drawLine(Offset(win.center.dx,win.top),Offset(win.center.dx,win.bottom),Paint()..color=const Color(0xFF32536C)..strokeWidth=2);
          c.drawLine(Offset(win.left,win.center.dy),Offset(win.right,win.center.dy),Paint()..color=const Color(0xFF32536C)..strokeWidth=2);
        }
      } else {
        final line=Paint()..color=const Color(0x33775533)..strokeWidth=1;
        for(double y=r.top;y<r.bottom;y+=10) { c.drawLine(Offset(r.left,y),Offset(r.right,y),line); }
        for(double x=r.left;x<r.right;x+=16) { c.drawLine(Offset(x,r.top),Offset(x,r.bottom),line); }
      }
      c.restore();
    }
    c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..color = AppTheme.teks.withAlpha(al),
    );
    if (emoji != null && (!realistis || b.jenis != 'house' || !b.emoji.contains('🚪'))) {
      _teks(c, emoji, ox + cx / pts.length * sc, oy + cy / pts.length * sc, 22, AppTheme.teks.withAlpha(al));
    }
    for (final d in b.dims.where((d) => d.grup == grup)) {
      _dim(c, d, ox, oy, sc, a);
    }
    c.restore();
  }

  void _dim(Canvas c, Dim d, double ox, double oy, double sc, double a) {
    if (a <= 0) return;
    final x1 = ox + d.x1 * sc, y1 = oy + d.y1 * sc, x2 = ox + d.x2 * sc, y2 = oy + d.y2 * sc;
    final l = math.max(math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1)), 1e-6);
    final dx = (x2 - x1) / l, dy = (y2 - y1) / l;
    final nx = -dy, ny = dx;
    final vertikal = dy.abs() > dx.abs();
    final e = vertikal ? d.teks.length * 3.3 + 6 : 12.0;
    final sg = d.off >= 0 ? 1.0 : -1.0;
    final ax = x1 + nx * d.off, ay = y1 + ny * d.off, bx = x2 + nx * d.off, by = y2 + ny * d.off;
    final al = (a * 255).round();
    final tipis = Paint()..color = AppTheme.redup.withAlpha((al * .5).round())..strokeWidth = 1;
    final garis = Paint()..color = AppTheme.redup.withAlpha(al)..strokeWidth = 1;
    c.drawLine(Offset(x1, y1), Offset(ax, ay), tipis);
    c.drawLine(Offset(x2, y2), Offset(bx, by), tipis);
    c.drawLine(Offset(ax, ay), Offset(bx, by), garis);
    const k = 4.0;
    c.drawLine(Offset(ax - nx * k, ay - ny * k), Offset(ax + nx * k, ay + ny * k), garis);
    c.drawLine(Offset(bx - nx * k, by - ny * k), Offset(bx + nx * k, by + ny * k), garis);
    _teks(c, d.teks, (ax + bx) / 2 + nx * sg * e, (ay + by) / 2 + ny * sg * e, 11, AppTheme.teks.withAlpha(al));
  }

  void _teks(Canvas c, String t, double x, double y, double ukuran, Color warna) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontSize: ukuran, color: warna)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _Lukis old) => true;
}
