import 'dart:math' as math;

import 'package:flutter/material.dart';

class OptioLogo extends StatelessWidget {
  const OptioLogo({this.size = 112, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      padding: EdgeInsets.all(size * 0.21),
      child: CustomPaint(
        painter: _OptioMarkPainter(color: colorScheme.primary),
      ),
    );
  }
}

class _OptioMarkPainter extends CustomPainter {
  const _OptioMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.38;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.77,
      math.pi * 1.75,
      false,
      stroke,
    );

    final check = Path()
      ..moveTo(size.width * 0.25, size.height * 0.51)
      ..lineTo(size.width * 0.43, size.height * 0.68)
      ..lineTo(size.width * 0.75, size.height * 0.34);
    canvas.drawPath(check, stroke);
  }

  @override
  bool shouldRepaint(_OptioMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
