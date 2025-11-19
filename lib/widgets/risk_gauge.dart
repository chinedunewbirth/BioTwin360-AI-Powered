import 'package:flutter/material.dart';

class RiskGauge extends StatelessWidget {
  final double value; // 0..100
  const RiskGauge({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GaugePainter(value),
      child: const SizedBox(
        height: 160,
        width: 300,
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  _GaugePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.9);
    final radius = size.width * 0.40;
    const startAngle = 3.14; // 180 degrees
    const sweep = 3.14; // semicircle

    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..color = Colors.grey.withOpacity(0.2);

    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..color = Colors.teal;

    // background arc
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle,
        sweep, false, bg);

    // value arc
    final vSweep = sweep * (value.clamp(0, 100) / 100.0);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle,
        vSweep, false, fg);

    // text
    final tp = TextPainter(
      text: TextSpan(
          text: value.toStringAsFixed(0),
          style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.black87)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - 40));

    final label = TextPainter(
      text: const TextSpan(
          text: 'Risk', style: TextStyle(fontSize: 14, color: Colors.black54)),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(center.dx - label.width / 2, center.dy - 18));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
