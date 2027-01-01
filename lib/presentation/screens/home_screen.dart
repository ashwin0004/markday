import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/vibe_packs.dart';
import '../../core/theme/markday_themes.dart';
import '../../core/utils/t_minus_calculator.dart';
import '../../data/seeds/starter_templates.dart';
import '../../domain/models/countdown_event.dart';
import '../../renderer/particle_layer.dart';
import '../providers/app_providers.dart';
import '../widgets/smooth_route.dart';
import 'resources_screen.dart';
import 'settings_screen.dart';
import 'studio_screen.dart';

const _uuid = Uuid();

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventsProvider);
    final active = state.activeEvent;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFB74D), Color(0xFFE86F3A)],
                ),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF1A0F14), size: 18),
            ),
            const SizedBox(width: 10),
            const Text(
              'MarkDay',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5, fontSize: 22),
            ),
          ],
        ),
        actions: [
          if (active != null)
            IconButton(
              tooltip: 'Surprise Me!',
              icon: const Icon(Icons.casino_rounded),
              onPressed: () {
                HapticFeedback.mediumImpact();
                final idx = kMarkDayThemes.indexWhere((t) => t.id == active.themeId);
                final next = kMarkDayThemes[(idx + 1) % kMarkDayThemes.length];
                ref.read(eventsProvider.notifier).updateEvent(
                      active.copyWith(
                        themeId: next.id,
                        clearCustomGradient: true,
                        particles: active.particles.copyWith(style: next.defaultParticleStyle),
                      ),
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✨ Switched vibe to ${next.name}!'),
                    duration: const Duration(milliseconds: 1400),
                  ),
                );
              },
            ),
          IconButton(
            tooltip: 'Resources & Tips',
            icon: const Icon(Icons.lightbulb_outline_rounded),
            onPressed: () => Navigator.push(
              context,
              smoothPageRoute(const ResourcesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              smoothPageRoute(const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuickCreateSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Countdown', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 102, 16, 104),
              children: [
                if (active != null) ...[
                  _HeroSpotlightCard(event: active, now: _now),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your Countdowns',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${state.events.length} saved',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...state.events.map((event) => _EventCard(event: event)),
                const SizedBox(height: 24),
                Text(
                  'Mood Vibe Packs',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'One-tap themes, fonts & starter checklists.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 132,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ...kVibePacks.map(
                        (pack) => _TemplateChip(
                          emoji: pack.emoji,
                          title: pack.title,
                          subtitle: pack.subtitle,
                          themeId: pack.themeId,
                          onTap: () => _cloneTemplate(
                            context,
                            ref,
                            pack.toEvent('evt_${_uuid.v4().substring(0, 8)}'),
                          ),
                        ),
                      ),
                      _TemplateChip(
                        emoji: '🍂',
                        title: 'Friendsgiving',
                        subtitle: 'Warm amber glow',
                        themeId: 'friendsgiving_glow',
                        onTap: () => _cloneTemplate(
                          context,
                          ref,
                          StarterTemplates.friendsgiving(id: 'evt_${_uuid.v4().substring(0, 8)}'),
                        ),
                      ),
                      _TemplateChip(
                        emoji: '🎓',
                        title: 'Exam Prep',
                        subtitle: 'Aurora Emerald',
                        themeId: 'aurora_emerald',
                        onTap: () => _cloneTemplate(
                          context,
                          ref,
                          StarterTemplates.examPrep(id: 'evt_${_uuid.v4().substring(0, 8)}'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _cloneTemplate(BuildContext context, WidgetRef ref, CountdownEvent template) async {
    await ref.read(eventsProvider.notifier).addEvent(template);
    if (context.mounted) {
      Navigator.push(
        context,
        smoothPageRoute(StudioScreen(eventId: template.id)),
      );
    }
  }

  Future<void> _showQuickCreateSheet(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    var targetDate = DateTime.now().add(const Duration(days: 14));
    var themeId = kMarkDayThemes.first.id;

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
                '✨ Create a Countdown',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'What are you counting down to?',
                  hintText: 'e.g. Goa Trip, Birthday, Finals',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subCtrl,
                decoration: const InputDecoration(
                  labelText: 'Short motto or subtitle (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  'Target Date: ${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}',
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: targetDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setModalState(() => targetDate = picked);
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kMarkDayThemes.map((t) {
                  final selected = t.id == themeId;
                  return ChoiceChip(
                    label: Text(t.name.split(' ').first),
                    selected: selected,
                    onSelected: (_) => setModalState(() => themeId = t.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Create & Design Wallpaper'),
                onPressed: () async {
                  final name = titleCtrl.text.trim().isEmpty ? 'My Countdown' : titleCtrl.text.trim();
                  final created = CountdownEvent(
                    id: 'evt_${_uuid.v4().substring(0, 8)}',
                    title: name,
                    subtitle: subCtrl.text.trim(),
                    targetDate: DateTime(targetDate.year, targetDate.month, targetDate.day, 18, 0),
                    themeId: themeId,
                    milestones: [
                      Milestone(id: 'ms_${_uuid.v4().substring(0, 6)}', title: 'Kickoff & Plan', offsetDays: 14, iconKey: 'sparkles', sortOrder: 0),
                      Milestone(id: 'ms_${_uuid.v4().substring(0, 6)}', title: 'Midway Check-In', offsetDays: 7, iconKey: 'target', sortOrder: 1),
                      Milestone(id: 'ms_${_uuid.v4().substring(0, 6)}', title: 'Final Prep', offsetDays: 1, iconKey: 'flame', sortOrder: 2),
                      Milestone(id: 'ms_${_uuid.v4().substring(0, 6)}', title: name, offsetDays: 0, iconKey: 'party_popper', sortOrder: 3),
                    ],
                  );
                  await ref.read(eventsProvider.notifier).addEvent(created);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      smoothPageRoute(StudioScreen(eventId: created.id)),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSpotlightCard extends StatelessWidget {
  const _HeroSpotlightCard({required this.event, required this.now});

  final CountdownEvent event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = event.palette;
    final days = TMinusCalculator.daysRemaining(event.targetDate, now: now);
    final diff = event.targetDate.difference(now);
    final h = diff.isNegative ? 0 : diff.inHours.remainder(24);
    final m = diff.isNegative ? 0 : diff.inMinutes.remainder(60);
    final s = diff.isNegative ? 0 : diff.inSeconds.remainder(60);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: palette.gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.gradientColors.last.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ParticleLayer(
                style: event.particles.style,
                density: 0.4,
                speed: 0.5,
                color: palette.particleColor,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'SPOTLIGHT • LIVE',
                          style: TextStyle(
                            color: palette.primaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          if (milestoneStreakCount(event.milestones) > 0)
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '🔥 ${milestoneStreakCount(event.milestones)} streak',
                                style: TextStyle(
                                  color: palette.primaryText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          Text(
                            '${event.completedCount}/${event.milestones.length} done',
                            style: TextStyle(color: palette.secondaryText, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    TMinusCalculator.formatCountdown(days, displayFormat: event.displayFormat),
                    style: TextStyle(
                      color: palette.primaryText,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.title,
                    style: TextStyle(
                      color: palette.primaryText,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (event.subtitle.isNotEmpty)
                    Text(
                      event.subtitle,
                      style: TextStyle(color: palette.secondaryText, fontSize: 13),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    dailyMotivationFor(days),
                    style: TextStyle(
                      color: palette.primaryText.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _timeChip(h.toString().padLeft(2, '0'), 'HRS', palette),
                      const SizedBox(width: 8),
                      _timeChip(m.toString().padLeft(2, '0'), 'MIN', palette),
                      const SizedBox(width: 8),
                      _timeChip(s.toString().padLeft(2, '0'), 'SEC', palette),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1A1015),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.wallpaper_rounded),
                      label: const Text(
                        'Create Lock-Screen Photo',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        smoothPageRoute(StudioScreen(eventId: event.id)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeChip(String value, String label, MarkDayThemePalette palette) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Text(value, style: TextStyle(color: palette.primaryText, fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: palette.secondaryText, fontWeight: FontWeight.w600, fontSize: 10)),
        ],
      ),
    );
  }
}

class _EventCard extends ConsumerWidget {
  const _EventCard({required this.event});

  final CountdownEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = event.palette;
    final days = TMinusCalculator.daysRemaining(event.targetDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: palette.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            ref.read(eventsProvider.notifier).selectEvent(event.id);
            Navigator.push(
              context,
              smoothPageRoute(StudioScreen(eventId: event.id)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        TMinusCalculator.formatCountdown(days, displayFormat: event.displayFormat),
                        style: TextStyle(
                          color: palette.primaryText,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        event.title,
                        style: TextStyle(
                          color: palette.primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: event.progress,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${event.completedCount}/${event.milestones.length} done${event.isArchived ? ' • Archived' : ''}',
                        style: TextStyle(color: palette.secondaryText, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  iconColor: palette.primaryText,
                  onSelected: (action) {
                    final notifier = ref.read(eventsProvider.notifier);
                    switch (action) {
                      case 'dup':
                        notifier.duplicateEvent(event);
                      case 'archive':
                        notifier.toggleArchive(event);
                      case 'del':
                        notifier.deleteEvent(event.id);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'dup', child: Text('Duplicate')),
                    PopupMenuItem(value: 'archive', child: Text('Archive / Unarchive')),
                    PopupMenuItem(value: 'del', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TemplateChip extends StatelessWidget {
  const _TemplateChip({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.themeId,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final String themeId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = resolveThemePalette(themeId);
    return Container(
      width: 164,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: palette.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: palette.primaryText, fontWeight: FontWeight.w800)),
                  Text(subtitle, style: TextStyle(color: palette.secondaryText, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
