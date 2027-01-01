import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/export_presets.dart';
import '../../core/theme/markday_themes.dart';
import '../../core/utils/t_minus_calculator.dart';
import '../../domain/models/countdown_event.dart';
import '../../renderer/particle_layer.dart';
import '../../renderer/wallpaper_painter.dart';
import '../../services/calendar_service.dart';
import '../../services/export_service.dart';
import '../../services/notification_service.dart';
import '../../services/wallpaper_service.dart';
import '../providers/app_providers.dart';
import '../widgets/confetti_burst.dart';
import '../widgets/safe_zone_overlay.dart';
import '../widgets/smooth_route.dart';
import 'milestone_editor.dart';

class StudioScreen extends ConsumerStatefulWidget {
  const StudioScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends ConsumerState<StudioScreen> {
  String _activeTab = 'theme';
  int _confettiCount = 0;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventsProvider);
    final showSafeZone = ref.watch(safeZoneOverlayProvider);
    final event = state.events.firstWhere(
      (e) => e.id == widget.eventId,
      orElse: () => state.events.first,
    );
    final palette = event.palette;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0810),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Toggle Safe-Zone Overlay',
            icon: Icon(showSafeZone ? Icons.layers_rounded : Icons.layers_clear_outlined),
            onPressed: () => ref.read(safeZoneOverlayProvider.notifier).state = !showSafeZone,
          ),
          IconButton(
            tooltip: 'Quick Alerts',
            icon: Icon(
              event.reminders.dailyEnabled || event.reminders.milestoneMorningAlerts
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
            ),
            onPressed: () => _showQuickAlertSheet(context, event),
          ),
          IconButton(
            tooltip: 'Surprise Me!',
            icon: const Icon(Icons.casino_rounded),
            onPressed: () {
              HapticFeedback.mediumImpact();
              final idx = kMarkDayThemes.indexWhere((t) => t.id == event.themeId);
              final next = kMarkDayThemes[(idx + 1) % kMarkDayThemes.length];
              setState(() => _confettiCount++);
              ref.read(eventsProvider.notifier).updateEvent(
                    event.copyWith(
                      themeId: next.id,
                      clearCustomGradient: true,
                      particles: event.particles.copyWith(style: next.defaultParticleStyle),
                    ),
                  );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.tonalIcon(
              icon: const Icon(Icons.wallpaper_rounded, size: 16),
              label: const Text('Create Photo'),
              onPressed: () => _showExportSheet(context, event),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: AspectRatio(
                  aspectRatio: 9 / 19.5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: _LiveWallpaperPreviewPainter(event: event),
                        ),
                        ParticleLayer(
                          style: event.particles.style,
                          density: event.particles.density,
                          speed: event.particles.speed,
                          color: palette.particleColor,
                        ),
                        if (showSafeZone)
                          SafeZoneOverlay(
                            topSafeZoneRatio: event.layout.topSafeZoneRatio,
                            bottomSafeZoneRatio: event.layout.bottomSafeZoneRatio,
                          ),
                        ConfettiBurst(
                          triggerCount: _confettiCount,
                          color: palette.accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          _buildDrawerContainer(context, event),
        ],
      ),
    );
  }

  Widget _buildDrawerContainer(BuildContext context, CountdownEvent event) {
    final tabs = [
      ('event', 'Event', Icons.edit_calendar_outlined),
      ('milestones', 'Milestones', Icons.checklist_rounded),
      ('theme', 'Theme', Icons.palette_outlined),
      ('type', 'Type', Icons.text_fields_rounded),
      ('layout', 'Layout', Icons.dashboard_customize_outlined),
      ('fx', 'FX', Icons.auto_awesome_outlined),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF171321),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: tabs.map((t) {
                final selected = _activeTab == t.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    avatar: Icon(t.$3, size: 16),
                    label: Text(t.$2),
                    selected: selected,
                    onSelected: (_) => setState(() => _activeTab = t.$1),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 162,
            child: SingleChildScrollView(
              child: switch (_activeTab) {
                'event' => _buildEventPanel(event),
                'milestones' => _buildMilestonesPanel(event),
                'theme' => _buildThemePanel(event),
                'type' => _buildTypePanel(event),
                'layout' => _buildLayoutPanel(event),
                _ => _buildFxPanel(event),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventPanel(CountdownEvent event) {
    final notifier = ref.read(eventsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ('t_minus', 'T-XX'),
            ('days_upper', 'XX DAYS'),
            ('days_short', 'XXd to go'),
          ].map((f) {
            return ChoiceChip(
              label: Text(f.$2),
              selected: event.displayFormat == f.$1,
              onSelected: (_) => notifier.updateEvent(event.copyWith(displayFormat: f.$1)),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_month_outlined, size: 18),
                label: Text('Target: ${event.targetDate.year}-${event.targetDate.month.toString().padLeft(2, '0')}-${event.targetDate.day.toString().padLeft(2, '0')}'),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: event.targetDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) {
                    await notifier.updateEvent(
                      event.copyWith(
                        targetDate: DateTime(picked.year, picked.month, picked.day, 18, 0),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ('dim', 'Dim Completed'),
            ('hide', 'Hide Completed'),
            ('move_to_bottom', 'Move to Bottom'),
          ].map((b) {
            return ChoiceChip(
              label: Text(b.$2),
              selected: event.layout.completedBehavior == b.$1,
              onSelected: (_) => notifier.updateEvent(
                event.copyWith(layout: event.layout.copyWith(completedBehavior: b.$1)),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMilestonesPanel(CountdownEvent event) {
    final notifier = ref.read(eventsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                label: const Text('Auto-Space Evenly'),
                onPressed: () => notifier.autoSpaceMilestones(event.id),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit All'),
              onPressed: () => Navigator.push(
                context,
                smoothPageRoute(MilestoneEditorScreen(eventId: event.id)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...event.milestones.take(4).map((m) {
          return CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: m.isCompleted,
            title: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(TMinusCalculator.formatMilestoneBadge(m.offsetDays)),
            onChanged: (_) {
              HapticFeedback.selectionClick();
              if (!m.isCompleted) setState(() => _confettiCount++);
              notifier.toggleMilestone(event.id, m.id);
            },
          );
        }),
      ],
    );
  }

  Widget _buildThemePanel(CountdownEvent event) {
    final notifier = ref.read(eventsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: kMarkDayThemes.map((t) {
            final selected = event.themeId == t.id;
            return ChoiceChip(
              label: Text(t.name),
              selected: selected,
              onSelected: (_) => notifier.updateEvent(
                event.copyWith(themeId: t.id, clearCustomGradient: true),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.photo_library_outlined, size: 16),
              label: const Text('Custom Photo'),
              onPressed: () async {
                final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (picked != null) {
                  await notifier.updateEvent(event.copyWith(customPhotoPath: picked.path));
                }
              },
            ),
            if (event.customPhotoPath != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => notifier.updateEvent(event.copyWith(clearCustomPhoto: true)),
                child: const Text('Clear Photo'),
              ),
            ],
          ],
        ),
        _sliderRow(
          'Glass Opacity',
          event.layout.glassOpacity,
          0.08,
          0.55,
          (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(glassOpacity: v))),
        ),
      ],
    );
  }

  Widget _buildTypePanel(CountdownEvent event) {
    final notifier = ref.read(eventsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: kFontPairings.map((p) {
            return ChoiceChip(
              label: Text(p.label),
              selected: event.layout.fontPairingId == p.id,
              onSelected: (_) => notifier.updateEvent(
                event.copyWith(layout: event.layout.copyWith(fontPairingId: p.id)),
              ),
            );
          }).toList(),
        ),
        _sliderRow(
          'Title Scale',
          event.layout.titleScale,
          0.75,
          1.35,
          (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(titleScale: v))),
        ),
        _sliderRow(
          'Row Scale',
          event.layout.milestoneScale,
          0.8,
          1.25,
          (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(milestoneScale: v))),
        ),
      ],
    );
  }

  Widget _buildLayoutPanel(CountdownEvent event) {
    final notifier = ref.read(eventsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ('single_glass', 'Single Glass'),
            ('floating_pills', 'Floating Pills'),
            ('split_timeline', 'Timeline'),
          ].map((s) {
            return ChoiceChip(
              label: Text(s.$2),
              selected: event.layout.cardStyle == s.$1,
              onSelected: (_) => notifier.updateEvent(
                event.copyWith(layout: event.layout.copyWith(cardStyle: s.$1)),
              ),
            );
          }).toList(),
        ),
        _sliderRow(
          'Top Clock Safe Zone',
          event.layout.topSafeZoneRatio,
          0.14,
          0.36,
          (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(topSafeZoneRatio: v))),
        ),
        _sliderRow(
          'Bottom Margin',
          event.layout.bottomSafeZoneRatio,
          0.08,
          0.18,
          (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(bottomSafeZoneRatio: v))),
        ),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: const Text('Icons'),
              selected: event.layout.showIcons,
              onSelected: (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(showIcons: v))),
            ),
            FilterChip(
              label: const Text('Dates'),
              selected: event.layout.showDates,
              onSelected: (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(showDates: v))),
            ),
            FilterChip(
              label: const Text('Progress'),
              selected: event.layout.showProgressBar,
              onSelected: (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(showProgressBar: v))),
            ),
            FilterChip(
              label: const Text('Header'),
              selected: event.layout.showHeader,
              onSelected: (v) => notifier.updateEvent(event.copyWith(layout: event.layout.copyWith(showHeader: v))),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFxPanel(CountdownEvent event) {
    final notifier = ref.read(eventsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: ['none', 'embers', 'stars', 'sparkles', 'aurora', 'botanical'].map((s) {
            return ChoiceChip(
              label: Text(s[0].toUpperCase() + s.substring(1)),
              selected: event.particles.style == s,
              onSelected: (_) => notifier.updateEvent(
                event.copyWith(particles: event.particles.copyWith(style: s)),
              ),
            );
          }).toList(),
        ),
        _sliderRow(
          'Density',
          event.particles.density,
          0.1,
          1.0,
          (v) => notifier.updateEvent(event.copyWith(particles: event.particles.copyWith(density: v))),
        ),
        SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('Include static glow/sparkles in exported PNG'),
          value: event.particles.includeStaticInExport,
          onChanged: (v) => notifier.updateEvent(
            event.copyWith(particles: event.particles.copyWith(includeStaticInExport: v)),
          ),
        ),
      ],
    );
  }

  Widget _sliderRow(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 132, child: Text(label, style: const TextStyle(fontSize: 12))),
        Expanded(
          child: Slider(value: value.clamp(min, max), min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }

  Future<void> _showQuickAlertSheet(BuildContext context, CountdownEvent event) async {
    final notifier = ref.read(eventsProvider.notifier);
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final current = ref.watch(eventsProvider).events.firstWhere(
                (e) => e.id == event.id,
                orElse: () => event,
              );
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Quick Alerts for ${current.title}',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Daily Check-In Reminder'),
                  subtitle: const Text('Friendly nudge every evening at 8:00 PM.'),
                  value: current.reminders.dailyEnabled,
                  onChanged: (v) async {
                    if (v) {
                      final ok = await NotificationService.instance.requestPermission();
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Notification permission denied.')),
                        );
                        return;
                      }
                    }
                    final updated = current.copyWith(
                      reminders: current.reminders.copyWith(dailyEnabled: v),
                    );
                    await notifier.updateEvent(updated);
                    await NotificationService.instance.scheduleEventReminders(updated);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Milestone Morning Alerts'),
                  subtitle: const Text('8:30 AM alert on each upcoming milestone day.'),
                  value: current.reminders.milestoneMorningAlerts,
                  onChanged: (v) async {
                    if (v) {
                      final ok = await NotificationService.instance.requestPermission();
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Notification permission denied.')),
                        );
                        return;
                      }
                    }
                    final updated = current.copyWith(
                      reminders: current.reminders.copyWith(milestoneMorningAlerts: v),
                    );
                    await notifier.updateEvent(updated);
                    await NotificationService.instance.scheduleEventReminders(updated);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showExportSheet(BuildContext context, CountdownEvent event) async {
    var selectedPreset = kExportPresets[1]; // Default OnePlus 11R / 1240x2772
    final mq = MediaQuery.of(context);
    final customW = (mq.size.width * mq.devicePixelRatio).round();
    final customH = (mq.size.height * mq.devicePixelRatio).round();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final width = selectedPreset.isCustom ? customW : selectedPreset.width;
          final height = selectedPreset.isCustom ? customH : selectedPreset.height;

          Future<void> runAction(Future<void> Function() action, String okMsg) async {
            try {
              await action();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(okMsg)));
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            }
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Export & Apply PNG', style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kExportPresets.map((p) {
                    return ChoiceChip(
                      label: Text(p.label),
                      selected: selectedPreset.id == p.id,
                      onSelected: (_) => setSheetState(() => selectedPreset = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                if (!kIsWeb && Platform.isAndroid) ...[
                  FilledButton.icon(
                    icon: const Icon(Icons.lock_outline_rounded),
                    label: const Text('Set Lock Screen'),
                    onPressed: () => runAction(() async {
                      final f = await ExportService.renderToTempPng(event, width: width, height: height);
                      await WallpaperService.setWallpaper(filePath: f.path, target: WallpaperTarget.lock);
                    }, 'Applied to Lock Screen!'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => runAction(() async {
                            final f = await ExportService.renderToTempPng(event, width: width, height: height);
                            await WallpaperService.setWallpaper(filePath: f.path, target: WallpaperTarget.home);
                          }, 'Applied to Home Screen!'),
                          child: const Text('Home Screen'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => runAction(() async {
                            final f = await ExportService.renderToTempPng(event, width: width, height: height);
                            await WallpaperService.setWallpaper(filePath: f.path, target: WallpaperTarget.both);
                          }, 'Applied to Both!'),
                          child: const Text('Both Screens'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'iOS restricts apps from setting the Lock Screen directly. Save the full-res PNG below, then open Photos → Share → Use as Wallpaper.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text('Save PNG'),
                        onPressed: () => runAction(() async {
                          final f = await ExportService.renderToTempPng(event, width: width, height: height);
                          await ExportService.savePngToGallery(f);
                        }, 'Saved PNG to Gallery (MarkDay album).'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: const Text('Share PNG'),
                        onPressed: () => runAction(() async {
                          final f = await ExportService.renderToTempPng(event, width: width, height: height);
                          await ExportService.shareFile(f, text: '${event.title} Lock Screen');
                        }, 'Opened share sheet.'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.auto_stories_outlined, size: 18),
                    label: const Text('Share Story Card (9:16)'),
                    onPressed: () => runAction(() async {
                      final f = await ExportService.renderToTempPng(
                        event,
                        width: 1080,
                        height: 1920,
                        suffix: '_story',
                      );
                      await ExportService.shareFile(f, text: '${event.title} • Created with MarkDay');
                    }, 'Shared 9:16 Story Card!'),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.archive_outlined, size: 18),
                        label: const Text('Export Day Pack ZIP'),
                        onPressed: () => runAction(() async {
                          final zip = await ExportService.exportDayPackZip(event, width: width, height: height);
                          await ExportService.shareFile(zip, text: '${event.title} Day Pack');
                        }, 'Exported Day Pack ZIP.'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.event_note_outlined, size: 18),
                        label: const Text('Sync .ics Calendar'),
                        onPressed: () => runAction(() async {
                          await CalendarService.exportAndShareIcs(event);
                        }, 'Shared RFC 5545 .ics file.'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LiveWallpaperPreviewPainter extends CustomPainter {
  _LiveWallpaperPreviewPainter({required this.event});

  final CountdownEvent event;

  @override
  void paint(Canvas canvas, Size size) {
    WallpaperRenderer.paintWallpaper(
      canvas: canvas,
      size: size,
      event: event,
      includeParticles: false,
    );
  }

  @override
  bool shouldRepaint(covariant _LiveWallpaperPreviewPainter oldDelegate) {
    return oldDelegate.event != event;
  }
}
