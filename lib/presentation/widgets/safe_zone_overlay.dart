import 'package:material_ui/material_ui.dart';

class SafeZoneOverlay extends StatelessWidget {
  const SafeZoneOverlay({
    super.key,
    required this.topSafeZoneRatio,
    required this.bottomSafeZoneRatio,
  });

  final double topSafeZoneRatio;
  final double bottomSafeZoneRatio;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          final topH = h * topSafeZoneRatio;
          final bottomH = h * bottomSafeZoneRatio;

          return Stack(
            children: [
              // Top clock / Dynamic Island safe zone
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topH,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withValues(alpha: 0.45),
                        width: 1,
                      ),
                    ),
                    color: Colors.black.withValues(alpha: 0.14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '10:42',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 38,
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'OS CLOCK & NOTIFICATION SAFE ZONE',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom shortcuts / home indicator safe zone
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: bottomH,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.45),
                        width: 1,
                      ),
                    ),
                    color: Colors.black.withValues(alpha: 0.14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _shortcutDot(Icons.flashlight_on_rounded),
                            _shortcutDot(Icons.camera_alt_rounded),
                          ],
                        ),
                        Container(
                          width: 90,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _shortcutDot(IconData icon) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.75)),
    );
  }
}
