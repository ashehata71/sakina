import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'reminder_scheduler.dart';

/// Android "display over other apps": the permission, and reminders that
/// show the floating salawat overlay instead of a notification.
///
/// The native side keeps the slots and arms one alarm at a time. When it
/// fires it shows the overlay, or posts a notification when the permission
/// was revoked or the screen is off or locked. Not available on iOS, where
/// reminders are always notifications.
class SystemOverlay {
  const SystemOverlay();

  static const _channel = MethodChannel('sakina/overlay');

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> hasPermission() async => supported && (await _channel.invokeMethod<bool>('canDraw') ?? false);

  /// Opens the system settings page and reports the answer once the user is back.
  Future<bool> requestPermission() async =>
      supported && (await _channel.invokeMethod<bool>('requestPermission') ?? false);

  Future<void> schedule({
    required List<ReminderSlot> slots,
    required ReminderCopy copy,
    required String channelId,
    required bool sound,
    required bool vibration,
  }) => _channel.invokeMethod('schedule', {
    'slots': [
      for (final s in slots) ...[s.weekday, s.minutes],
    ],
    'title': copy.title,
    'body': copy.body,
    'channelId': channelId,
    'channelName': copy.channelName,
    'sound': sound,
    'vibration': vibration,
  });

  Future<void> cancel() => _channel.invokeMethod('cancel');
}
