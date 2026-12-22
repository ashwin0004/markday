import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/t_minus_calculator.dart';
import '../../data/repositories/local_event_repository.dart';
import '../../domain/models/countdown_event.dart';
import '../../domain/repositories/event_repository.dart';

const _uuid = Uuid();

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return LocalEventRepository();
});

final safeZoneOverlayProvider = StateProvider<bool>((ref) => true);

final darkChromeProvider = StateNotifierProvider<DarkChromeNotifier, bool>((ref) {
  return DarkChromeNotifier(ref.read(eventRepositoryProvider));
});

class DarkChromeNotifier extends StateNotifier<bool> {
  DarkChromeNotifier(this._repo) : super(true) {
    _load();
  }

  final EventRepository _repo;

  Future<void> _load() async {
    state = await _repo.loadUseDarkChrome();
  }

  Future<void> toggle(bool value) async {
    state = value;
    await _repo.saveUseDarkChrome(value);
  }
}

class EventsState {
  const EventsState({
    required this.events,
    required this.activeEventId,
    this.isLoading = false,
  });

  final List<CountdownEvent> events;
  final String activeEventId;
  final bool isLoading;

  CountdownEvent? get activeEvent {
    if (events.isEmpty) return null;
    return events.firstWhere(
      (e) => e.id == activeEventId,
      orElse: () => events.first,
    );
  }

  EventsState copyWith({
    List<CountdownEvent>? events,
    String? activeEventId,
    bool? isLoading,
  }) {
    return EventsState(
      events: events ?? this.events,
      activeEventId: activeEventId ?? this.activeEventId,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final eventsProvider = StateNotifierProvider<EventsNotifier, EventsState>((ref) {
  return EventsNotifier(ref.read(eventRepositoryProvider));
});

class EventsNotifier extends StateNotifier<EventsState> {
  EventsNotifier(this._repo)
      : super(const EventsState(events: [], activeEventId: '', isLoading: true)) {
    load();
  }

  final EventRepository _repo;

  Future<void> load() async {
    final events = await _repo.loadEvents();
    final activeId = await _repo.loadActiveEventId();
    state = EventsState(
      events: events,
      activeEventId: activeId ?? (events.isNotEmpty ? events.first.id : ''),
      isLoading: false,
    );
  }

  Future<void> _persist(List<CountdownEvent> events, {String? activeId}) async {
    final nextActive = activeId ?? state.activeEventId;
    state = state.copyWith(events: events, activeEventId: nextActive);
    await _repo.saveEvents(events);
    await _repo.saveActiveEventId(nextActive);
  }

  Future<void> selectEvent(String id) async {
    await _persist(state.events, activeId: id);
  }

  Future<void> addEvent(CountdownEvent event) async {
    await _persist([event, ...state.events], activeId: event.id);
  }

  Future<void> updateEvent(CountdownEvent updated) async {
    final next = state.events.map((e) => e.id == updated.id ? updated : e).toList();
    await _persist(next);
  }

  Future<void> duplicateEvent(CountdownEvent source) async {
    final copy = source.copyWith(
      id: 'evt_${_uuid.v4().substring(0, 8)}',
      title: '${source.title} (Copy)',
    );
    await addEvent(copy);
  }

  Future<void> deleteEvent(String id) async {
    final next = state.events.where((e) => e.id != id).toList();
    final nextActive = next.isNotEmpty ? next.first.id : '';
    await _persist(next, activeId: nextActive);
  }

  Future<void> toggleArchive(CountdownEvent event) async {
    await updateEvent(event.copyWith(isArchived: !event.isArchived));
  }

  Future<void> toggleMilestone(String eventId, String milestoneId) async {
    final event = state.events.firstWhere((e) => e.id == eventId);
    final updatedMilestones = event.milestones
        .map((m) => m.id == milestoneId ? m.copyWith(isCompleted: !m.isCompleted) : m)
        .toList();
    await updateEvent(event.copyWith(milestones: updatedMilestones));
  }

  Future<void> autoSpaceMilestones(String eventId) async {
    final event = state.events.firstWhere((e) => e.id == eventId);
    final daysLeft = TMinusCalculator.daysRemaining(event.targetDate);
    final offsets = TMinusCalculator.autoSpaceOffsets(
      count: event.milestones.length,
      remainingDays: daysLeft,
    );
    final updated = <Milestone>[];
    for (var i = 0; i < event.milestones.length; i++) {
      updated.add(event.milestones[i].copyWith(offsetDays: offsets[i], sortOrder: i));
    }
    await updateEvent(event.copyWith(milestones: updated));
  }

  Future<void> replaceAllFromBackup(List<CountdownEvent> imported) async {
    if (imported.isEmpty) return;
    await _persist(imported, activeId: imported.first.id);
  }
}
