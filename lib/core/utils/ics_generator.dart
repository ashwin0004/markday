import 'package:intl/intl.dart';

import '../../domain/models/countdown_event.dart';
import 't_minus_calculator.dart';

class IcsGenerator {
  const IcsGenerator._();

  static String escapeText(String input) {
    return input
        .replaceAll('\\', '\\\\')
        .replaceAll('\r\n', '\\n')
        .replaceAll('\n', '\\n')
        .replaceAll('\r', '\\n')
        .replaceAll(';', '\\;')
        .replaceAll(',', '\\,');
  }

  static String _formatDateAllDay(DateTime date) {
    return DateFormat('yyyyMMdd').format(date);
  }

  static String _formatUtcStamp(DateTime date) {
    return '${DateFormat('yyyyMMddTHHmmss').format(date.toUtc())}Z';
  }

  /// Generates a valid RFC 5545 `.ics` calendar string for [event] and its milestones.
  static String buildCalendar(
    CountdownEvent event, {
    String alarmTrigger = '-PT15H',
    DateTime? generatedAt,
  }) {
    final stamp = _formatUtcStamp(generatedAt ?? DateTime.now());
    final buffer = StringBuffer()
      ..writeln('BEGIN:VCALENDAR')
      ..writeln('VERSION:2.0')
      ..writeln('PRODID:-//MarkDay//Countdown Lock Screen//EN')
      ..writeln('CALSCALE:GREGORIAN')
      ..writeln('METHOD:PUBLISH');

    final eventStart = TMinusCalculator.dateOnly(event.targetDate);
    final eventEnd = DateTime(eventStart.year, eventStart.month, eventStart.day + 1);
    buffer
      ..writeln('BEGIN:VEVENT')
      ..writeln('UID:${event.id}-target@markday.app')
      ..writeln('DTSTAMP:$stamp')
      ..writeln('DTSTART;VALUE=DATE:${_formatDateAllDay(eventStart)}')
      ..writeln('DTEND;VALUE=DATE:${_formatDateAllDay(eventEnd)}')
      ..writeln('SUMMARY:${escapeText(event.title)}')
      ..writeln('DESCRIPTION:${escapeText(event.subtitle.isEmpty ? 'MarkDay Target Event' : event.subtitle)}')
      ..writeln('BEGIN:VALARM')
      ..writeln('TRIGGER:$alarmTrigger')
      ..writeln('ACTION:DISPLAY')
      ..writeln('DESCRIPTION:${escapeText('${event.title} is coming up!')}')
      ..writeln('END:VALARM')
      ..writeln('END:VEVENT');

    for (final m in event.milestones) {
      final mDate = TMinusCalculator.milestoneDate(event.targetDate, m.offsetDays);
      final mEnd = DateTime(mDate.year, mDate.month, mDate.day + 1);
      final badge = TMinusCalculator.formatMilestoneBadge(m.offsetDays);
      final description = m.notes.isEmpty
          ? '$badge milestone for ${event.title}'
          : '$badge milestone for ${event.title}\n${m.notes}';
      buffer
        ..writeln('BEGIN:VEVENT')
        ..writeln('UID:${event.id}-${m.id}@markday.app')
        ..writeln('DTSTAMP:$stamp')
        ..writeln('DTSTART;VALUE=DATE:${_formatDateAllDay(mDate)}')
        ..writeln('DTEND;VALUE=DATE:${_formatDateAllDay(mEnd)}')
        ..writeln('SUMMARY:${escapeText('$badge: ${m.title}')}')
        ..writeln('DESCRIPTION:${escapeText(description)}')
        ..writeln('BEGIN:VALARM')
        ..writeln('TRIGGER:$alarmTrigger')
        ..writeln('ACTION:DISPLAY')
        ..writeln('DESCRIPTION:${escapeText('$badge: ${m.title}')}')
        ..writeln('END:VALARM')
        ..writeln('END:VEVENT');
    }

    buffer.writeln('END:VCALENDAR');
    return buffer.toString();
  }
}
