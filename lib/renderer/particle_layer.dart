import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class ParticleLayer extends StatefulWidget {
  const ParticleLayer({
    super.key,
    required this.style,
    required this.density,
    required this.speed,
    required this.color,
  });

  final String style;
  final double density;
  final double speed;
  final Color color;

  @override
  State<ParticleLayer> createState() => _ParticleLayerState();
}

class _ParticleLayerState extends State<ParticleLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.style == 'none') return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _AnimatedParticlePainter(
              progress: _controller.value * (0.4 + widget.speed * 1.2),
              style: widget.style,
              density: widget.density,
              color: widget.color,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _AnimatedParticlePainter extends CustomPainter {
  _AnimatedParticlePainter({
    required this.progress,
    required this.style,
    required this.density,
    required this.color,
  });

  final double progress;
  final String style;
  final double density;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final count = (10 + density * 34).round();
    for (var i = 0; i < count; i++) {
      final startX = rng.nextDouble();
      final startY = rng.nextDouble();
      final speedFactor = 0.4 + rng.nextDouble() * 0.9;
      final radius = style == 'aurora' ? 14 + rng.nextDouble() * 26 : 1.5 + rng.nextDouble() * 4.5;
      final y = ((startY - progress * speedFactor) % 1.0 + 1.0) % 1.0;
      final sway = math.sin((progress * 6.28318 + i) * speedFactor) * 0.015;
      final x = ((startX + sway) % 1.0 + 1.0) % 1.0;
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(progress * 12.56 + i * 1.7));

      final paint = Paint()
        ..color = color.withValues(alpha: (style == 'aurora' ? 0.14 : 0.45) * twinkle)
        ..maskFilter = style == 'aurora' || style == 'embers'
            ? MaskFilter.blur(BlurStyle.normal, radius * 0.8)
            : null;
      canvas.drawCircle(Offset(x * size.width, y * size.height), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedParticlePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.style != style ||
        oldDelegate.density != density ||
        oldDelegate.color != color;
  }
}
