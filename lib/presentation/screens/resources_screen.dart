import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/wallpaper_service.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resources & Tips', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _ResourceCard(
            icon: Icons.wallpaper_rounded,
            color: const Color(0xFFFFB74D),
            title: 'Perfect Lock-Screen Fit',
            body: 'Use the OnePlus 11R / 20.1:9 (1240 × 2772 px) preset in Studio → Create Photo, '
                'and keep the Top Clock Safe Zone slider around 24%–28% so your clock never overlaps the glass card.',
          ),
          _ResourceCard(
            icon: Icons.battery_saver_rounded,
            color: const Color(0xFF4CE0B3),
            title: 'Keep Daily Auto-Update Running',
            body: 'On OnePlus (OxygenOS), Xiaomi, and Samsung phones, battery savers may pause nightly wallpaper updates. '
                'Allow MarkDay unrestricted background activity for reliable T-minus refreshes.',
            actionLabel: (!kIsWeb && Platform.isAndroid) ? 'Open Battery Settings' : null,
            onAction: (!kIsWeb && Platform.isAndroid) ? () => WallpaperService.openBatterySettings() : null,
          ),
          const _ResourceCard(
            icon: Icons.ios_share_rounded,
            color: const Color(0xFF6DF0FF),
            title: 'iPhone / iOS Wallpaper Tip',
            body: '1. Tap Create Photo → Save PNG.\n'
                '2. Open the Photos app and select the MarkDay image.\n'
                '3. Tap Share → Use as Wallpaper.',
          ),
          const _ResourceCard(
            icon: Icons.event_available_rounded,
            color: const Color(0xFFFF7597),
            title: 'Calendar Sync (.ics)',
            body: 'Tap Create Photo → Sync .ics Calendar to export your target date and every milestone with reminder alarms straight into Google or Apple Calendar.',
          ),
          const _ResourceCard(
            icon: Icons.auto_awesome_rounded,
            color: const Color(0xFFF2CC8F),
            title: 'Export Sharpness & Sharing',
            body: 'MarkDay always exports lossless full-resolution PNGs for crisp text and frosted glass. '
                'Use Share Story Card (9:16) to post clean countdown updates to WhatsApp or Instagram.',
          ),
          const SizedBox(height: 8),
          Text(
            '100% Offline-First • Zero ads, zero tracking, all data stays on your device.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(body, style: const TextStyle(fontSize: 13, height: 1.4)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(actionLabel!),
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
