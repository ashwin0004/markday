import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({
    super.key,
    required this.triggerCount,
    this.color = const Color(0xFFFFB74D),
  });

  final int triggerCount;
  final Color color;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void didUpdateWidget(covariant ConfettiBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCount != oldWidget.triggerCount && widget.triggerCount > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          if (_controller.value == 0 || _controller.value == 1) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: _controller.value,
              baseColor: widget.color,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.baseColor});

  final double progress;
  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.45);
    final colors = [
      baseColor,
      const Color(0xFFFF7597),
      const Color(0xFF4CE0B3),
      const Color(0xFFFFFFFF),
      const Color(0xFFF2CC8F),
    ];
    final rng = math.Random(17);
    for (var i = 0; i < 26; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final dist = (45 + rng.nextDouble() * 130) * Curves.easeOut.transform(progress);
      final gravity = progress * progress * 70;
      final pos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist + gravity,
      );
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: (1 - progress).clamp(0.0, 1.0));
      canvas.drawCircle(pos, 3.5 + rng.nextDouble() * 2.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => oldDelegate.progress != progress;
}
