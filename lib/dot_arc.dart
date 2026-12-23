import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Semicircle made of two rows of dots (green = reached, pink = left to go).
class DotArc extends StatelessWidget {
  final double progress; // 0..1
  final int percent;

  const DotArc({super.key, required this.progress, required this.percent});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _ArcPainter(value))),
              Align(
                alignment: const Alignment(0, 0.45),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percent',
                      style: const TextStyle(fontSize: 62, fontWeight: FontWeight.w900, height: 1),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'PERCENT',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w800,
                        color: kMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  _ArcPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 12);
    final outer = math.min(size.width / 2 - 14, size.height - 30);
    _row(canvas, center, outer, 20, 5.6);
    _row(canvas, center, outer - 26, 15, 4.8);
  }

  void _row(Canvas canvas, Offset c, double radius, int count, double dot) {
    final filled = (progress * count).floor();
    final partial = progress * count - filled;
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.0 : i / (count - 1);
      final angle = math.pi + math.pi * t;
      final pos = Offset(c.dx + radius * math.cos(angle), c.dy + radius * math.sin(angle));
      Color color;
      if (i < filled) {
        color = kGreen;
      } else if (i == filled && partial > 0.05) {
        color = const Color(0xFF8FE3BC);
      } else {
        color = const Color(0xFFFFC2D6);
      }
      canvas.drawCircle(pos, dot, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) => old.progress != progress;
}
