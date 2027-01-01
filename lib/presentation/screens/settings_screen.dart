import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/background_sync.dart';
import '../../services/backup_service.dart';
import '../../services/notification_service.dart';
import '../../services/wallpaper_service.dart';
import '../providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventsProvider);
    final active = state.activeEvent;
    final useDarkChrome = ref.watch(darkChromeProvider);
    final notifier = ref.read(eventsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark App Chrome'),
            subtitle: const Text('Keeps Studio previews vibrant and high contrast.'),
            value: useDarkChrome,
            onChanged: (v) => ref.read(darkChromeProvider.notifier).toggle(v),
          ),
          const Divider(),
          if (active != null) ...[
            ListTile(
              title: Text('Active Event: ${active.title}', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            SwitchListTile(
              title: const Text('Daily Check-In Reminder'),
              subtitle: const Text('Requests notification permission only when enabled.'),
              value: active.reminders.dailyEnabled,
              onChanged: (v) async {
                if (v) {
                  final granted = await NotificationService.instance.requestPermission();
                  if (!granted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification permission denied. Enable it in system settings.')),
                    );
                    return;
                  }
                }
                final updated = active.copyWith(
                  reminders: active.reminders.copyWith(dailyEnabled: v),
                );
                await notifier.updateEvent(updated);
                await NotificationService.instance.scheduleEventReminders(updated);
              },
            ),
            SwitchListTile(
              title: const Text('Milestone Morning Alerts'),
              subtitle: const Text('Shows T-XX alert at 8:30 AM on each milestone day.'),
              value: active.reminders.milestoneMorningAlerts,
              onChanged: (v) async {
                if (v) {
                  final granted = await NotificationService.instance.requestPermission();
                  if (!granted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification permission denied.')),
                    );
                    return;
                  }
                }
                final updated = active.copyWith(
                  reminders: active.reminders.copyWith(milestoneMorningAlerts: v),
                );
                await notifier.updateEvent(updated);
                await NotificationService.instance.scheduleEventReminders(updated);
              },
            ),
            if (!kIsWeb && Platform.isAndroid) ...[
              const Divider(),
              SwitchListTile(
                title: const Text('Auto-Update Lock Screen Daily'),
                subtitle: const Text('Uses Android WorkManager to refresh T-XX once every 24h.'),
                value: active.reminders.autoRefreshWallpaperAndroid,
                onChanged: (v) async {
                  final updated = active.copyWith(
                    reminders: active.reminders.copyWith(autoRefreshWallpaperAndroid: v),
                  );
                  await notifier.updateEvent(updated);
                  await BackgroundSyncService.setDailyAutoRefresh(v);
                },
              ),
              ListTile(
                leading: const Icon(Icons.battery_saver_outlined),
                title: const Text('OEM Battery Optimization Guide'),
                subtitle: const Text('On OnePlus/Xiaomi/Samsung, allow unrestricted background activity.'),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () => WallpaperService.openBatterySettings(),
              ),
              ListTile(
                leading: const Icon(Icons.sync_rounded),
                title: const Text('Test Background Update Now'),
                onTap: () async {
                  try {
                    await BackgroundSyncService.triggerImmediateUpdate();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lock Screen refreshed!')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                    }
                  }
                },
              ),
            ],
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Export JSON Backup'),
            subtitle: const Text('Offline backup of all countdowns & styles.'),
            onTap: () => BackupService.exportBackup(state.events),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Import JSON Backup'),
            subtitle: const Text('Restores events with strict schema validation.'),
            onTap: () async {
              try {
                final imported = await BackupService.pickAndImportBackup();
                if (imported != null) {
                  await notifier.replaceAllFromBackup(imported);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Restored ${imported.length} countdown(s).')),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Invalid backup file: $e')),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
