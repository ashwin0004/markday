import 'dart:io';
import 'package:archive/archive.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/models/countdown_event.dart';
import '../renderer/wallpaper_painter.dart';

class ExportService {
  const ExportService._();

  static Future<File> renderToTempPng(
    CountdownEvent event, {
    required int width,
    required int height,
    String? suffix,
  }) async {
    final bytes = await WallpaperRenderer.renderToPngBytes(
      event,
      width: width,
      height: height,
    );
    final dir = await getTemporaryDirectory();
    final safeName = event.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final fileName = 'markday_${safeName}_${width}x$height${suffix ?? ''}.png';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<void> savePngToGallery(File pngFile) async {
    await Gal.putImage(pngFile.path, album: 'MarkDay');
  }

  static Future<void> shareFile(File file, {String? text}) async {
    await Share.shareXFiles([XFile(file.path)], text: text);
  }

  /// Generates a ZIP pack containing PNG snapshots for key countdown days.
  static Future<File> exportDayPackZip(
    CountdownEvent event, {
    required int width,
    required int height,
  }) async {
    final archive = Archive();
    final offsets = <int>[7, 3, 1, 0];
    for (final offset in offsets) {
      final simulatedNow = DateTime(
        event.targetDate.year,
        event.targetDate.month,
        event.targetDate.day - offset,
      );
      final bytes = await WallpaperRenderer.renderToPngBytes(
        event,
        width: width,
        height: height,
        now: simulatedNow,
      );
      archive.addFile(ArchiveFile('markday_T-$offset.png', bytes.length, bytes));
    }

    final zipped = ZipEncoder().encode(archive);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/markday_day_pack_${event.id}.zip');
    await file.writeAsBytes(zipped, flush: true);
    return file;
  }
}
