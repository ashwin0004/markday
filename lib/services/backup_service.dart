import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/models/countdown_event.dart';

class BackupService {
  const BackupService._();

  static String serializeEvents(List<CountdownEvent> events) {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'MarkDay',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'events': events.map((e) => e.toJson()).toList(),
    });
  }

  static List<CountdownEvent> deserializeEvents(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup file must be a JSON object.');
    }
    final eventsRaw = decoded['events'];
    if (eventsRaw is! List || eventsRaw.isEmpty) {
      throw const FormatException('Backup file contains no countdown events.');
    }
    final result = <CountdownEvent>[];
    for (final item in eventsRaw) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid event entry inside backup.');
      }
      result.add(CountdownEvent.fromJson(item));
    }
    return result;
  }

  static Future<void> exportBackup(List<CountdownEvent> events) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/markday_backup.json');
    await file.writeAsString(serializeEvents(events), flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'MarkDay JSON Backup');
  }

  static Future<List<CountdownEvent>?> pickAndImportBackup() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null || picked.files.single.path == null) return null;
    final content = await File(picked.files.single.path!).readAsString();
    return deserializeEvents(content);
  }
}
