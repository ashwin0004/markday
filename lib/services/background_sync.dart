import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../data/repositories/local_event_repository.dart';
import 'export_service.dart';
import 'wallpaper_service.dart';

const String kDailyWallpaperTaskName = 'com.markday.app.daily_wallpaper_sync';

@pragma('vm:entry-point')
void markDayCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != kDailyWallpaperTaskName) return true;
    try {
      final repo = LocalEventRepository();
      final events = await repo.loadEvents();
      final activeId = await repo.loadActiveEventId();
      final event = events.firstWhere(
        (e) => e.id == activeId,
        orElse: () => events.first,
      );
      if (!event.reminders.autoRefreshWallpaperAndroid) return true;

      final pngFile = await ExportService.renderToTempPng(
        event,
        width: 1080,
        height: 2400,
        suffix: '_bg',
      );
      await WallpaperService.setWallpaper(
        filePath: pngFile.path,
        target: WallpaperTarget.lock,
      );
      return true;
    } catch (_) {
      return false;
    }
  });
}

class BackgroundSyncService {
  const BackgroundSyncService._();

  static Future<void> initialize() async {
    if (kIsWeb || !Platform.isAndroid) return;
    await Workmanager().initialize(markDayCallbackDispatcher);
  }

  static Future<void> setDailyAutoRefresh(bool enabled) async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (enabled) {
      await Workmanager().registerPeriodicTask(
        kDailyWallpaperTaskName,
        kDailyWallpaperTaskName,
        frequency: const Duration(hours: 24),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      );
    } else {
      await Workmanager().cancelByUniqueName(kDailyWallpaperTaskName);
    }
  }

  static Future<void> triggerImmediateUpdate() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final repo = LocalEventRepository();
    final events = await repo.loadEvents();
    final activeId = await repo.loadActiveEventId();
    final event = events.firstWhere((e) => e.id == activeId, orElse: () => events.first);
    final pngFile = await ExportService.renderToTempPng(event, width: 1080, height: 2400, suffix: '_manual');
    await WallpaperService.setWallpaper(filePath: pngFile.path, target: WallpaperTarget.lock);
  }
}
