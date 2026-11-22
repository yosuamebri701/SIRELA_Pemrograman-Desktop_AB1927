import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/donasi_model.dart';

/// Bar chart: nilai per bulan.
class DonasiBarChart extends StatelessWidget {
  final List<TotalBulanan> data;
  final double height;

  /// Cara menulis angka di atas batang (default: "10,5 jt").
  final String Function(int) formatNilai;

  const DonasiBarChart({
    super.key,
    required this.data,
    this.height = 190,
    this.formatNilai = ringkasRupiah,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = data.fold<int>(0, (m, e) => e.total > m ? e.total : m);
    // Sisakan ruang untuk teks nilai di atas batang dan label bulan di bawahnya.
    final barArea = height - 52;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < data.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    data[i].total == 0 ? '-' : formatNilai(data[i].total),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 26,
                    height: maxVal == 0 ? 2.0 : math.max(2.0, data[i].total / maxVal * barArea),
                    decoration: BoxDecoration(
                      color: i == data.length - 1
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.55),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data[i].label,
                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Line chart: garis yang menghubungkan titik nilai per bulan.
class DonasiLineChart extends StatelessWidget {
  final List<TotalBulanan> data;
  final double height;
  final Color color;

  const DonasiLineChart({
    super.key,
    required this.data,
    this.height = 190,
    this.color = AppColors.accentGreen,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _LinePainter(data, color)),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<TotalBulanan> data;
  final Color color;
  _LinePainter(this.data, this.color);

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const left = 12.0;
    const right = 12.0;
    const top = 26.0;
    const bottom = 26.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    final maxVal = data.fold<int>(0, (m, e) => e.total > m ? e.total : m);
    final maxY = maxVal == 0 ? 1 : maxVal;
    final n = data.length;

    // Garis bantu horizontal.
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + h * i / 3;
      canvas.drawLine(Offset(left, y), Offset(left + w, y), grid);
    }

    // Titik diposisikan di tengah tiap kolom bulan.
    Offset titik(int i) {
      final x = left + w * (i + 0.5) / n;
      final y = top + h - (data[i].total / maxY * h);
      return Offset(x, y);
    }

    final path = Path();
    for (var i = 0; i < n; i++) {
      final p = titik(i);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );

    final luar = Paint()..color = color;
    final dalam = Paint()..color = Colors.white;
    const nilaiStyle = TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
    const labelStyle = TextStyle(fontSize: 10, color: AppColors.textMuted);
    for (var i = 0; i < n; i++) {
      final p = titik(i);
      canvas.drawCircle(p, 5, luar);
      canvas.drawCircle(p, 2.5, dalam);
      _text(canvas, '${data[i].total}', Offset(p.dx, p.dy - 14), nilaiStyle);
      _text(canvas, data[i].label, Offset(p.dx, size.height - 10), labelStyle);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) => true;
}

/// Satu irisan pie chart.
class PieSlice {
  final String label;
  final int value;
  final Color color;
  const PieSlice(this.label, this.value, this.color);
}

/// Pie (donut) chart dengan legenda di sebelah kanan.
class DonasiPieChart extends StatelessWidget {
  final List<PieSlice> slices;
  final String centerLabel;
  const DonasiPieChart({super.key, required this.slices, required this.centerLabel});

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<int>(0, (s, e) => s + e.value);

    return Row(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: const Size(140, 140), painter: _PiePainter(slices)),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$total',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(centerLabel,
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: slices.map((s) {
              final double pct = total == 0 ? 0.0 : s.value / total * 100;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: s.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.label, style: const TextStyle(fontSize: 12))),
                    Text('${s.value} (${pct.toStringAsFixed(0)}%)',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  final List<PieSlice> slices;
  _PiePainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 26.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final total = slices.fold<int>(0, (s, e) => s + e.value);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    if (total == 0) {
      paint.color = AppColors.border;
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint);
      return;
    }

    var start = -math.pi / 2; // mulai dari jam 12
    for (final s in slices) {
      if (s.value == 0) continue;
      final sweep = s.value / total * 2 * math.pi;
      paint.color = s.color;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) => true;
}