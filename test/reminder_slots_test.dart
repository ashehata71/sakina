import 'package:flutter_test/flutter_test.dart';

import 'package:sakina/services/reminder_scheduler.dart';
import 'package:sakina/state/app_state.dart';

void main() {
  test('day index maps Saturday first onto DateTime weekdays', () {
    expect(weekdayForDayIndex(0), DateTime.saturday);
    expect(weekdayForDayIndex(1), DateTime.sunday);
    expect(weekdayForDayIndex(2), DateTime.monday);
    expect(weekdayForDayIndex(6), DateTime.friday);
  });

  test('times run from start up to, not including, end', () {
    expect(reminderTimes(interval: 60, start: 8 * 60, end: 11 * 60), [480, 540, 600]);
    expect(reminderTimes(interval: 45, start: 0, end: 100), [0, 45, 90]);
    expect(reminderTimes(interval: 30, start: 600, end: 600), isEmpty);
  });

  test('slot count is reminders per day times selected days', () {
    final state = AppState();
    final slots = reminderSlots(
      interval: state.intervalMinutes,
      start: state.activeStart,
      end: state.activeEnd,
      days: state.days,
    );
    expect(state.remindersPerDay, 28);
    expect(slots.length, 28 * 6);
    expect(slots.map((s) => s.weekday).toSet(), isNot(contains(DateTime.saturday)));
  });

  test('upcoming reminders come in order and skip unselected days', () {
    // Friday 2026-12-18, 21:50. Only Friday (6) and Sunday (1) are selected.
    final slots = reminderSlots(interval: 60, start: 20 * 60, end: 23 * 60, days: {6, 1});
    final next = upcomingReminders(slots, DateTime(2026, 12, 18, 21, 50), 4);
    expect(next, [
      DateTime(2026, 12, 18, 22),
      DateTime(2026, 12, 20, 20),
      DateTime(2026, 12, 20, 21),
      DateTime(2026, 12, 20, 22),
    ]);
  });

  test('a slot exactly now is not upcoming', () {
    final slots = [const ReminderSlot(DateTime.friday, 10 * 60)];
    final next = upcomingReminders(slots, DateTime(2026, 12, 18, 10), 1);
    expect(next, [DateTime(2026, 12, 25, 10)]);
  });

  test('next reminder skips days that are off', () {
    // Friday evening after the active window; Saturday is off by default.
    final state = AppState(clock: () => DateTime(2026, 12, 18, 22, 30))..salawatEnabled = true;
    expect(state.nextReminderAt, DateTime(2026, 12, 20, 8));
    expect(state.nextReminder, 8 * 60);
    expect(state.minutesToNextReminder, (24 + 9) * 60 + 30);
  });

  test('no next reminder when disabled or no day is picked', () {
    final state = AppState(clock: () => DateTime(2026, 12, 18, 9));
    expect(state.nextReminder, isNull);
    state
      ..salawatEnabled = true
      ..days = {};
    expect(state.nextReminder, isNull);
  });
}
