import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/icon_registry.dart';
import '../../core/utils/t_minus_calculator.dart';
import '../../domain/models/countdown_event.dart';
import '../providers/app_providers.dart';

const _uuid = Uuid();

class MilestoneEditorScreen extends ConsumerWidget {
  const MilestoneEditorScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventsProvider);
    final event = state.events.firstWhere((e) => e.id == eventId, orElse: () => state.events.first);
    final milestones = [...event.milestones]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final notifier = ref.read(eventsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Milestones'),
        actions: [
          TextButton.icon(
            onPressed: () => notifier.autoSpaceMilestones(event.id),
            icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: const Text('Auto-Space'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Milestone'),
        onPressed: () => _openMilestoneSheet(context, ref, event),
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: milestones.length,
        onReorder: (oldIndex, newIndex) {
          if (newIndex > oldIndex) newIndex--;
          final item = milestones.removeAt(oldIndex);
          milestones.insert(newIndex, item);
          final reindexed = <Milestone>[];
          for (var i = 0; i < milestones.length; i++) {
            reindexed.add(milestones[i].copyWith(sortOrder: i));
          }
          notifier.updateEvent(event.copyWith(milestones: reindexed));
        },
        itemBuilder: (context, index) {
          final m = milestones[index];
          final icon = lookupMilestoneIcon(m.iconKey);
          return Dismissible(
            key: ValueKey(m.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              color: Colors.redAccent,
              child: const Icon(Icons.delete_outline, color: Colors.white),
            ),
            onDismissed: (_) {
              final next = milestones.where((x) => x.id != m.id).toList();
              notifier.updateEvent(event.copyWith(milestones: next));
            },
            child: Card(
              child: ListTile(
                leading: Checkbox(
                  value: m.isCompleted,
                  onChanged: (_) => notifier.toggleMilestone(event.id, m.id),
                ),
                title: Text(m.title),
                subtitle: Text('${TMinusCalculator.formatMilestoneBadge(m.offsetDays)} • ${icon.label}'),
                trailing: const Icon(Icons.drag_handle_rounded),
                onTap: () => _openMilestoneSheet(context, ref, event, existing: m),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openMilestoneSheet(
    BuildContext context,
    WidgetRef ref,
    CountdownEvent event, {
    Milestone? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final offsetCtrl = TextEditingController(text: (existing?.offsetDays ?? 7).toString());
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var iconKey = existing?.iconKey ?? 'check';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? 'Add Milestone' : 'Edit Milestone',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: offsetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Days Before Target (T-XX)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: kMilestoneIcons.take(12).map((entry) {
                  return ChoiceChip(
                    label: Text(entry.glyph),
                    selected: iconKey == entry.key,
                    onSelected: (_) => setModalState(() => iconKey = entry.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final title = titleCtrl.text.trim().isEmpty ? 'Milestone' : titleCtrl.text.trim();
                  final offset = (int.tryParse(offsetCtrl.text.trim()) ?? 0).clamp(0, 3650);
                  final notifier = ref.read(eventsProvider.notifier);
                  if (existing == null) {
                    final created = Milestone(
                      id: 'ms_${_uuid.v4().substring(0, 6)}',
                      title: title,
                      offsetDays: offset,
                      iconKey: iconKey,
                      notes: notesCtrl.text.trim(),
                      sortOrder: event.milestones.length,
                    );
                    notifier.updateEvent(event.copyWith(milestones: [...event.milestones, created]));
                  } else {
                    final updated = event.milestones
                        .map((m) => m.id == existing.id
                            ? m.copyWith(
                                title: title,
                                offsetDays: offset,
                                iconKey: iconKey,
                                notes: notesCtrl.text.trim(),
                              )
                            : m)
                        .toList();
                    notifier.updateEvent(event.copyWith(milestones: updated));
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('Save Milestone'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
