import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:markday/data/seeds/starter_templates.dart';
import 'package:markday/renderer/wallpaper_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('renders non-empty PNG at 1080x1920 and 1240x2772', () async {
    final event = StarterTemplates.friendsgiving();

    for (final dims in const [(1080, 1920), (1240, 2772)]) {
      final bytes = await WallpaperRenderer.renderToPngBytes(
        event,
        width: dims.$1,
        height: dims.$2,
      );
      expect(bytes.isNotEmpty, isTrue);

      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, dims.$1);
      expect(frame.image.height, dims.$2);
      frame.image.dispose();
    }
  });
}
