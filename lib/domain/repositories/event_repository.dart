import '../models/countdown_event.dart';

abstract class EventRepository {
  Future<List<CountdownEvent>> loadEvents();
  Future<void> saveEvents(List<CountdownEvent> events);
  Future<String?> loadActiveEventId();
  Future<void> saveActiveEventId(String id);
  Future<bool> loadUseDarkChrome();
  Future<void> saveUseDarkChrome(bool value);
}
