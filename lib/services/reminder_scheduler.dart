import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'system_overlay.dart';

/// One weekly reminder time. [weekday] uses [DateTime.monday]..[DateTime.sunday].
@immutable
class ReminderSlot {
  const ReminderSlot(this.weekday, this.minutes);

  final int weekday;

  /// Minutes from midnight.
  final int minutes;

  @override
  bool operator ==(Object other) => other is ReminderSlot && other.weekday == weekday && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(weekday, minutes);

  @override
  String toString() => 'ReminderSlot($weekday, $minutes)';
}

/// App day index (0 = Saturday … 6 = Friday) to [DateTime.weekday].
int weekdayForDayIndex(int i) => (i + 5) % 7 + 1;

/// Reminder times in one active day: from [start] up to, not including, [end].
List<int> reminderTimes({required int interval, required int start, required int end}) {
  if (interval <= 0 || end <= start) return const [];
  return [for (var m = start; m < end; m += interval) m];
}

/// Every weekly reminder slot for the chosen days, Saturday first.
List<ReminderSlot> reminderSlots({required int interval, required int start, required int end, required Set<int> days}) {
  final times = reminderTimes(interval: interval, start: start, end: end);
  return [
    for (final d in days.toList()..sort())
      for (final m in times) ReminderSlot(weekdayForDayIndex(d), m),
  ];
}

/// The next [count] reminder times strictly after [now], in order.
List<DateTime> upcomingReminders(List<ReminderSlot> slots, DateTime now, int count) {
  final out = <DateTime>[];
  if (slots.isEmpty) return out;
  final byDay = <int, List<int>>{};
  for (final s in slots) {
    (byDay[s.weekday] ??= []).add(s.minutes);
  }
  for (final list in byDay.values) {
    list.sort();
  }
  // Eight days covers today's remaining slots plus one full week.
  for (var d = 0; d <= 7 && out.length < count; d++) {
    final day = DateTime(now.year, now.month, now.day + d);
    for (final m in byDay[day.weekday] ?? const <int>[]) {
      final at = DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
      if (!at.isAfter(now)) continue;
      out.add(at);
      if (out.length == count) break;
    }
  }
  return out;
}

/// Text shown in a reminder, already localised.
class ReminderCopy {
  const ReminderCopy({required this.title, required this.body, required this.channelName});
  final String title;
  final String body;
  final String channelName;
}

/// Schedules salawat reminders as local notifications, or on Android with
/// "display over other apps" granted, as the floating [SystemOverlay].
///
/// When the whole week fits under the platform's pending-notification cap,
/// each slot repeats weekly on its own and needs no app launches. Otherwise
/// only the next [cap] reminders are queued and the window is refilled every
/// time the app starts or comes back to the foreground. iOS keeps at most 64
/// pending notifications, so a dense schedule (say every 5 minutes all day)
/// keeps going for about a day after the app was last opened.
class ReminderScheduler {
  ReminderScheduler([FlutterLocalNotificationsPlugin? plugin, this.overlay = const SystemOverlay()])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final SystemOverlay overlay;

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;
  static int get cap => _isIOS ? 60 : 400;

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Unknown zone id: fall back to UTC rather than not scheduling at all.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        // Permission is asked from onboarding / the reminder toggle, not at launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      // Tapping a reminder only needs to bring the app forward, which the OS does.
      onDidReceiveNotificationResponse: (_) {},
    );
  }

  Future<bool> requestPermission() async {
    if (_isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(alert: true, sound: true, badge: false) ?? false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<bool> hasPermission() async {
    if (_isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      return (await ios?.checkPermissions())?.isEnabled ?? false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.areNotificationsEnabled() ?? false;
  }

  /// Replaces every pending reminder with the given schedule. [useOverlay]
  /// shows them as the floating overlay instead of notifications.
  Future<void> reschedule({
    required bool enabled,
    required bool useOverlay,
    required int interval,
    required int start,
    required int end,
    required Set<int> days,
    required bool sound,
    required bool vibration,
    required ReminderCopy copy,
  }) async {
    await _plugin.cancelAll();
    if (SystemOverlay.supported) await overlay.cancel();
    if (!enabled) return;
    final slots = reminderSlots(interval: interval, start: start, end: end, days: days);
    if (slots.isEmpty) return;

    // A channel's sound and vibration are fixed once created, so each
    // combination gets its own channel.
    final channelId = 'salawat_${sound ? 'sound' : 'silent'}_${vibration ? 'vibrate' : 'still'}';
    if (useOverlay && SystemOverlay.supported) {
      await overlay.schedule(slots: slots, copy: copy, channelId: channelId, sound: sound, vibration: vibration);
      return;
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        copy.channelName,
        importance: Importance.high,
        priority: Priority.high,
        playSound: sound,
        enableVibration: vibration,
        category: AndroidNotificationCategory.reminder,
        // Tints the white small icon; matches @color/notification_accent natively.
        color: const Color(0xFF0B5D56),
      ),
      iOS: DarwinNotificationDetails(presentSound: sound),
    );

    Future<void> schedule(int id, DateTime at, {DateTimeComponents? repeat}) => _plugin.zonedSchedule(
          id: id,
          title: copy.title,
          body: copy.body,
          scheduledDate: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour, at.minute),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: repeat,
        );

    final now = tz.TZDateTime.now(tz.local);
    final wallNow = DateTime(now.year, now.month, now.day, now.hour, now.minute, now.second);
    if (slots.length <= cap) {
      for (final slot in slots) {
        final first = upcomingReminders([slot], wallNow, 1).first;
        await schedule(slot.weekday * 10000 + slot.minutes, first, repeat: DateTimeComponents.dayOfWeekAndTime);
      }
    } else {
      final next = upcomingReminders(slots, wallNow, cap);
      for (var i = 0; i < next.length; i++) {
        await schedule(i, next[i]);
      }
    }
  }
}
