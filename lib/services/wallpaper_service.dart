import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../core/constants/export_presets.dart';

enum WallpaperTarget { lock, home, both }

class WallpaperService {
  const WallpaperService._();

  static const MethodChannel _channel = MethodChannel(kWallpaperChannelName);

  static bool get supportsDirectSet => !kIsWeb && Platform.isAndroid;

  static Future<void> setWallpaper({
    required String filePath,
    required WallpaperTarget target,
  }) async {
    if (kIsWeb || !Platform.isAndroid) {
      throw UnsupportedError('Direct lock screen wallpaper setting is only supported on Android.');
    }
    await _channel.invokeMethod<bool>('setWallpaper', {
      'filePath': filePath,
      'target': target.name,
    });
  }

  static Future<void> openBatterySettings() async {
    if (kIsWeb || !Platform.isAndroid) return;
    await _channel.invokeMethod<bool>('openBatterySettings');
  }
}
