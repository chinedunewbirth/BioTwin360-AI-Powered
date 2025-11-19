import 'package:flutter/material.dart';
import '../models/vital.dart';

class MiniLineChart extends StatelessWidget {
  final List<Vital> points;
  final String label;
  const MiniLineChart({super.key, required this.points, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        SizedBox(
            height: 120, child: CustomPaint(painter: _LinePainter(points))),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<Vital> pts;
  _LinePainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    if (pts.isEmpty) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.teal;

    final times =
        pts.map((e) => e.timestamp.millisecondsSinceEpoch.toDouble()).toList();
    final vals = pts.map((e) => e.value).toList();
    final tMin = times.reduce((a, b) => a < b ? a : b);
    final tMax = times.reduce((a, b) => a > b ? a : b);
    final vMin = vals.reduce((a, b) => a < b ? a : b);
    final vMax = vals.reduce((a, b) => a > b ? a : b);
    final dx = (tMax - tMin) == 0 ? 1 : (tMax - tMin);
    final dy = (vMax - vMin) == 0 ? 1 : (vMax - vMin);

    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = ((times[i] - tMin) / dx) * size.width;
      final y = size.height - (((vals[i] - vMin) / dy) * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);

    // axes baseline
    final base = Paint()
      ..color = Colors.black12
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(0, size.height - 1), Offset(size.width, size.height - 1), base);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
