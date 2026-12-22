import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/countdown_event.dart';
import '../../domain/repositories/event_repository.dart';
import '../seeds/starter_templates.dart';

class LocalEventRepository implements EventRepository {
  static const String _eventsKey = 'markday_events_v1';
  static const String _activeEventIdKey = 'markday_active_event_id_v1';
  static const String _darkChromeKey = 'markday_dark_chrome_v1';

  @override
  Future<List<CountdownEvent>> loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_eventsKey);
    if (raw == null || raw.isEmpty) {
      final seeded = StarterTemplates.buildInitialEvents();
      await saveEvents(seeded);
      await saveActiveEventId(seeded.first.id);
      return seeded;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return StarterTemplates.buildInitialEvents();
    }
    final events = <CountdownEvent>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        events.add(CountdownEvent.fromJson(item));
      }
    }
    if (events.isEmpty) {
      return StarterTemplates.buildInitialEvents();
    }
    return events;
  }

  @override
  Future<void> saveEvents(List<CountdownEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(events.map((e) => e.toJson()).toList());
    await prefs.setString(_eventsKey, encoded);
  }

  @override
  Future<String?> loadActiveEventId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeEventIdKey);
  }

  @override
  Future<void> saveActiveEventId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeEventIdKey, id);
  }

  @override
  Future<bool> loadUseDarkChrome() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkChromeKey) ?? true;
  }

  @override
  Future<void> saveUseDarkChrome(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkChromeKey, value);
  }
}
