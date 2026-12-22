import 'package:flutter_test/flutter_test.dart';
import 'package:markday/data/seeds/starter_templates.dart';
import 'package:markday/services/backup_service.dart';

void main() {
  group('Backup serialization', () {
    test('round-trips starter events cleanly', () {
      final original = StarterTemplates.buildInitialEvents();
      final json = BackupService.serializeEvents(original);
      final restored = BackupService.deserializeEvents(json);

      expect(restored.length, original.length);
      expect(restored.first.id, original.first.id);
      expect(restored.first.title, original.first.title);
      expect(restored.first.milestones.length, original.first.milestones.length);
    });

    test('rejects malformed JSON backup', () {
      expect(() => BackupService.deserializeEvents('[]'), throwsFormatException);
      expect(() => BackupService.deserializeEvents('{"events": []}'), throwsFormatException);
      expect(() => BackupService.deserializeEvents('not-json'), throwsFormatException);
    });
  });
}
