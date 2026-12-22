import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/utils/t_minus_calculator.dart';
import '../domain/models/countdown_event.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  /// Explicitly called only after the user enables reminders in Settings.
  Future<bool> requestPermission() async {
    await ensureInitialized();
    if (kIsWeb) return false;
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
    return false;
  }

  Future<void> scheduleEventReminders(CountdownEvent event) async {
    await ensureInitialized();
    await _plugin.cancelAll();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'markday_reminders',
        'MarkDay Reminders',
        channelDescription: 'Daily countdown check-ins and milestone alerts.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    if (event.reminders.dailyEnabled) {
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        event.reminders.dailyHour,
        event.reminders.dailyMinute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      final days = TMinusCalculator.daysRemaining(event.targetDate);
      await _plugin.zonedSchedule(
        id: 1001,
        title: event.title,
        body: '${TMinusCalculator.formatCountdown(days)} • Check today’s milestones in MarkDay.',
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }

    if (event.reminders.milestoneMorningAlerts) {
      var id = 2000;
      final now = tz.TZDateTime.now(tz.local);
      for (final m in event.milestones.where((m) => !m.isCompleted)) {
        final date = TMinusCalculator.milestoneDate(event.targetDate, m.offsetDays);
        final scheduled = tz.TZDateTime(tz.local, date.year, date.month, date.day, 8, 30);
        if (scheduled.isAfter(now)) {
          final badge = TMinusCalculator.formatMilestoneBadge(m.offsetDays);
          await _plugin.zonedSchedule(
            id: id++,
            title: '$badge: ${m.title}',
            body: 'Milestone for ${event.title}',
            scheduledDate: scheduled,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    }
  }
}
