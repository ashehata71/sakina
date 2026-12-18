import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:sakina/services/prayer_times.dart';
import 'package:sakina/state/app_state.dart';
import 'package:sakina/state/settings_store.dart';

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  var clock = DateTime(2026, 12, 18, 10);
  Future<AppState> open() async => AppState(clock: () => clock, store: await SettingsStore.open())..load();

  test('adhkar and tasbeeh progress survive a restart', () async {
    clock = DateTime(2026, 12, 18, 10);
    final first = await open();
    first
      ..setAdhkarCount(AdhkarSession.morning, 0, 1)
      ..setAdhkarCount(AdhkarSession.morning, 1, 3)
      ..setTasbeehDhikr(2);
    for (var i = 0; i < 5; i++) {
      first.tasbeehTap();
    }
    first.tasbeehNewRound();
    first.tasbeehTap();
    await first.flush();

    final second = await open();
    expect(second.adhkarCount(AdhkarSession.morning, 0), 1);
    expect(second.adhkarCount(AdhkarSession.morning, 1), 3);
    expect(second.tasbeehDhikr, 2);
    expect(second.tasbeehCount, 1);
    expect(second.tasbeehTodayTotal, 6);
    expect(second.weekCounts[second.todayWeekIndex], 6);
    expect(second.sessions.single.count, 5);
    expect(second.sessions.single.dhikr, tasbeehAdhkar[2].text);
  });

  test('daily counters start over, history and the week stay', () async {
    clock = DateTime(2026, 12, 18, 10); // Friday
    final first = await open();
    first
      ..setAdhkarCount(AdhkarSession.morning, 0, 1)
      ..tasbeehTap()
      ..tasbeehReset();
    await first.flush();

    clock = DateTime(2026, 12, 19, 10); // Saturday, a new week
    final second = await open();
    expect(second.adhkarCount(AdhkarSession.morning, 0), 0);
    expect(second.tasbeehTodayTotal, 0);
    expect(second.weekCounts, everyElement(0));
    expect(second.sessions, hasLength(1));

    second.tasbeehTap();
    clock = DateTime(2026, 12, 20, 10); // Sunday, same week
    second.checkNewDay();
    expect(second.tasbeehTodayTotal, 0);
    expect(second.weekCounts[0], 1);
  });

  test('evening adhkar read after midnight belong to that evening', () async {
    clock = DateTime(2026, 12, 18, 21);
    final first = await open();
    first.setAdhkarCount(AdhkarSession.evening, 0, 1);
    await first.flush();

    clock = DateTime(2026, 12, 19, 1);
    final second = await open();
    expect(second.adhkarCount(AdhkarSession.evening, 0), 1);

    clock = DateTime(2026, 12, 19, 7);
    second.checkNewDay();
    expect(second.adhkarCount(AdhkarSession.evening, 0), 0);
  });

  test('prayer times follow the saved location', () async {
    clock = DateTime(2026, 12, 18, 10);
    final first = await open();
    expect((first.fajrMinutes, first.asrMinutes), (5 * 60, 16 * 60 + 15));

    first
      ..latitude = 30.0444
      ..longitude = 31.2357; // Cairo
    await first.flush();
    final second = await open();
    final cairo = prayerMinutes(30.0444, 31.2357, clock);
    expect((second.fajrMinutes, second.asrMinutes), (cairo.fajr, cairo.asr));
    // In December Asr comes about nine and a half hours after Fajr in Cairo,
    // whatever the test machine's time zone.
    final gap = (cairo.asr - cairo.fajr) % (24 * 60);
    expect(gap, inInclusiveRange(9 * 60, 10 * 60));
  });
}
