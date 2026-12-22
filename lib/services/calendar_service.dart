import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/utils/ics_generator.dart';
import '../domain/models/countdown_event.dart';

class CalendarService {
  const CalendarService._();

  static Future<File> exportAndShareIcs(
    CountdownEvent event, {
    String alarmTrigger = '-PT15H',
  }) async {
    final ics = IcsGenerator.buildCalendar(event, alarmTrigger: alarmTrigger);
    final dir = await getTemporaryDirectory();
    final safeName = event.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final file = File('${dir.path}/markday_$safeName.ics');
    await file.writeAsString(ics, flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'Import ${event.title} milestones into your calendar.');
    return file;
  }
}
