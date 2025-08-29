import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class TechyAnimatedBackground extends StatefulWidget {
  const TechyAnimatedBackground({super.key});
  @override
  State<TechyAnimatedBackground> createState() => _TechyAnimatedBackgroundState();
}

class _TechyAnimatedBackgroundState extends State<TechyAnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Blob> _blobs;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    // Blobs: [x, y, size, color, opacity, floatY?]
    _blobs = [
      _Blob(85, 180, 230, const Color(0xFFBCE6FC), 0.33, true),     // blue/cyan left
      _Blob(320, 730, 150, const Color(0xFFFFE3C1), 0.26, false),    // peach bottom right
      _Blob(50, 530, 130, const Color(0xFFF3F2FF), 0.17, false),     // lavender left lower
      _Blob(330, 80, 220, const Color(0xFFF3F2FF), 0.13, false),     // lavender top right
      _Blob(180, 420, 220, const Color(0xFFFFDAB0), 0.17, true),     // apricot middle
    ];

    _particles = List.generate(24, (i) => _Particle.random());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer( // Don't intercept user interaction
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _TechyBackgroundPainter(
              blobs: _blobs,
              particles: _particles,
              animation: _controller.value,
            ),
            size: MediaQuery.of(context).size,
          );
        },
      ),
    );
  }
}

// Animated soft blobs class
class _Blob {
  double x, y, size;
  final Color color;
  final double opacity; // 0..1
  final bool floatY;
  _Blob(this.x, this.y, this.size, this.color, this.opacity, this.floatY);
}

class _Particle {
  double x, y, size, dx, dy, opacity;
  _Particle(this.x, this.y, this.size, this.dx, this.dy, this.opacity);

  static final _rnd = Random();
  static _Particle random() {
    final isDot = _rnd.nextBool();
    return _Particle(
        _rnd.nextDouble(),
        _rnd.nextDouble(),
        isDot ? 2.5 + _rnd.nextDouble() * 3 : 12.0 + _rnd.nextDouble() * 8,
        (_rnd.nextDouble() - 0.5) / 22,
        (_rnd.nextDouble() - 0.5) / 18,
        isDot ? 0.13 + _rnd.nextDouble() * 0.13 : 0.04 + _rnd.nextDouble() * 0.10
    );
  }
}

class _TechyBackgroundPainter extends CustomPainter {
  final List<_Blob> blobs;
  final List<_Particle> particles;
  final double animation;

  _TechyBackgroundPainter({required this.blobs, required this.particles, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    // Blobs
    for (final b in blobs) {
      var movement = lerpDouble(-22, 22, (sin(animation * pi * 2 + b.x) + 1) / 2)!;
      final paint = Paint()
        ..color = b.color.withOpacity(b.opacity)
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, b.size / 10);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            b.x + (b.floatY ? 0 : movement),
            b.y + (b.floatY ? movement : 0),
          ),
          width: b.size * (0.93 + 0.09 * sin(animation * 2 * pi + b.x)),
          height: b.size * (0.92 + 0.08 * cos(animation * 2 * pi + b.y)),
        ),
        paint,
      );
    }

    // Techy floating particles
    for (final p in particles) {
      double px = p.x * size.width + p.dx * animation * size.width;
      double py = p.y * size.height + p.dy * animation * size.height;
      if (p.size < 7) {
        final paint = Paint()..color = Colors.white.withOpacity(p.opacity);
        canvas.drawCircle(Offset(px, py), p.size, paint);
      } else {
        final grad = Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withOpacity(p.opacity * 0.7),
              Colors.white.withOpacity(0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(px, py), radius: p.size));
        canvas.drawCircle(Offset(px, py), p.size, grad);
      }
    }
  }

  @override
  bool shouldRepaint(_TechyBackgroundPainter old) => true;
}