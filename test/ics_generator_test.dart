import 'package:flutter_test/flutter_test.dart';
import 'package:markday/core/utils/ics_generator.dart';
import 'package:markday/domain/models/countdown_event.dart';

void main() {
  test('generates valid RFC 5545 .ics with escaped text and VALARM', () {
    final event = CountdownEvent(
      id: 'evt_test_1',
      title: 'Friendsgiving, Dinner & Games',
      subtitle: 'Line 1\nLine 2; Bring pie',
      targetDate: DateTime(2027, 11, 26, 18, 0),
      milestones: const [
        Milestone(
          id: 'ms_1',
          title: 'Buy turkey, sides',
          offsetDays: 3,
          notes: 'Check list\ntwice',
        ),
      ],
    );

    final ics = IcsGenerator.buildCalendar(event, generatedAt: DateTime.utc(2026, 12, 22, 12, 0));

    expect(ics, contains('BEGIN:VCALENDAR'));
    expect(ics, contains('END:VCALENDAR'));
    expect(ics, contains('UID:evt_test_1-target@markday.app'));
    expect(ics, contains('UID:evt_test_1-ms_1@markday.app'));
    expect(ics, contains('DTSTART;VALUE=DATE:20271126'));
    expect(ics, contains('SUMMARY:Friendsgiving\\, Dinner & Games'));
    expect(ics, contains('DESCRIPTION:Line 1\\nLine 2\\; Bring pie'));
    expect(ics, contains('BEGIN:VALARM'));
    expect(ics, contains('TRIGGER:-PT15H'));
  });
}
