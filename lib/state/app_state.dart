import 'dart:async';

import 'package:flutter/widgets.dart';

import '../features/adhkar/adhkar_data.dart';
import '../l10n/strings.dart';
import '../services/reminder_scheduler.dart';
import '../services/system_overlay.dart';
import 'settings_store.dart';

enum ThemePref { light, dark, auto }

enum OverlayStyle { bubble, card, banner }

enum AdhkarSession { morning, evening }

class TasbeehDhikr {
  const TasbeehDhikr(this.text);
  final String text;
}

const tasbeehAdhkar = [
  TasbeehDhikr('سُبْحَانَ اللَّهِ'),
  TasbeehDhikr('الْحَمْدُ لِلَّهِ'),
  TasbeehDhikr('اللَّهُ أَكْبَرُ'),
  TasbeehDhikr('لَا إِلَٰهَ إِلَّا اللَّهُ'),
];

class TasbeehSession {
  TasbeehSession({required this.dhikr, required this.count, required this.target, required this.at});
  final String dhikr;
  final int count;
  final int target;
  final DateTime at;
  bool get complete => count >= target;
}

/// All app state. Settings are saved on the device through [store] and
/// salawat reminders are scheduled through [scheduler]; both are optional so
/// tests can run purely in memory.
class AppState extends ChangeNotifier {
  AppState({DateTime Function()? clock, this.store, this.scheduler}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  DateTime get now => _clock();

  final SettingsStore? store;
  final ReminderScheduler? scheduler;

  // Approximate prayer times (minutes from midnight). Sample data until a
  // prayer-time source is wired in.
  int asrMinutes = 16 * 60 + 15;
  int fajrMinutes = 5 * 60;

  void _set(VoidCallback f) {
    f();
    notifyListeners();
  }

  // ---- persistence -------------------------------------------------------------

  Timer? _flushTimer;
  bool _remindersDirty = false;
  Future<void> _syncing = Future.value();

  /// Like [_set], for values that are saved. [reminders] also reschedules the
  /// salawat notifications. Both are debounced so dragging a slider doesn't
  /// write or reschedule on every frame.
  void _setting(VoidCallback f, {bool reminders = false}) {
    _set(f);
    if (store == null && scheduler == null) return;
    _remindersDirty |= reminders;
    _flushTimer?.cancel();
    _flushTimer = Timer(const Duration(milliseconds: 400), flush);
  }

  /// Writes pending changes now (also called when the app goes to the background).
  Future<void> flush() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    await store?.write(_settings);
    if (_remindersDirty) {
      _remindersDirty = false;
      await syncReminders();
    }
  }

  Map<String, Object> get _settings => {
        'onboarded': onboarded,
        'languageCode': languageCode,
        'themePref': themePref.name,
        'notificationsGranted': notificationsGranted,
        'overlayGranted': overlayGranted,
        'overlayAsked': overlayAsked,
        'hapticsOn': hapticsOn,
        'reminderSoundsOn': reminderSoundsOn,
        'reminderVolume': reminderVolume,
        'textStep': textStep,
        'showTranslation': showTranslation,
        'salawatConfigured': salawatConfigured,
        'salawatEnabled': salawatEnabled,
        'intervalMinutes': intervalMinutes,
        'activeStart': activeStart,
        'activeEnd': activeEnd,
        'days': [for (final d in days) '$d'],
        'salawatSoundOn': salawatSoundOn,
        'salawatVibrationOn': salawatVibrationOn,
        'overlayStyle': overlayStyle.name,
        'remindAtAsr': remindAtAsr,
        'tasbeehTarget': tasbeehTarget,
        'customTarget': ?customTarget,
        'tasbeehSoundOn': tasbeehSoundOn,
        'strongHapticAtTarget': strongHapticAtTarget,
      };

  /// Applies saved settings over the defaults.
  void load() {
    final s = store;
    if (s == null) return;
    onboarded = s.getBool('onboarded') ?? onboarded;
    languageCode = s.getString('languageCode') ?? languageCode;
    themePref = ThemePref.values.asNameMap()[s.getString('themePref')] ?? themePref;
    notificationsGranted = s.getBool('notificationsGranted') ?? notificationsGranted;
    overlayGranted = s.getBool('overlayGranted') ?? overlayGranted;
    overlayAsked = s.getBool('overlayAsked') ?? overlayAsked;
    hapticsOn = s.getBool('hapticsOn') ?? hapticsOn;
    reminderSoundsOn = s.getBool('reminderSoundsOn') ?? reminderSoundsOn;
    reminderVolume = s.getDouble('reminderVolume') ?? reminderVolume;
    textStep = s.getInt('textStep') ?? textStep;
    showTranslation = s.getBool('showTranslation') ?? showTranslation;
    salawatConfigured = s.getBool('salawatConfigured') ?? salawatConfigured;
    salawatEnabled = s.getBool('salawatEnabled') ?? salawatEnabled;
    intervalMinutes = s.getInt('intervalMinutes') ?? intervalMinutes;
    activeStart = s.getInt('activeStart') ?? activeStart;
    activeEnd = s.getInt('activeEnd') ?? activeEnd;
    final savedDays = s.getStringList('days');
    if (savedDays != null) days = {for (final d in savedDays) ?int.tryParse(d)};
    salawatSoundOn = s.getBool('salawatSoundOn') ?? salawatSoundOn;
    salawatVibrationOn = s.getBool('salawatVibrationOn') ?? salawatVibrationOn;
    overlayStyle = OverlayStyle.values.asNameMap()[s.getString('overlayStyle')] ?? overlayStyle;
    remindAtAsr = s.getBool('remindAtAsr') ?? remindAtAsr;
    tasbeehTarget = s.getInt('tasbeehTarget') ?? tasbeehTarget;
    customTarget = s.getInt('customTarget');
    tasbeehSoundOn = s.getBool('tasbeehSoundOn') ?? tasbeehSoundOn;
    strongHapticAtTarget = s.getBool('strongHapticAtTarget') ?? strongHapticAtTarget;
    notifyListeners();
  }

  // ---- general -----------------------------------------------------------------

  String languageCode = 'ar';
  bool get isArabic => languageCode == 'ar';
  // Reminder text follows the app language.
  void setLanguage(String code) => _setting(() => languageCode = code, reminders: true);

  ThemePref themePref = ThemePref.auto;
  void setThemePref(ThemePref p) => _setting(() => themePref = p);

  int get minutesNow => now.hour * 60 + now.minute;
  bool get isEveningNow => minutesNow >= asrMinutes || minutesNow < fajrMinutes;
  bool get useDark => switch (themePref) {
        ThemePref.light => false,
        ThemePref.dark => true,
        ThemePref.auto => isEveningNow,
      };

  bool onboarded = false;
  void finishOnboarding() => _setting(() => onboarded = true);

  bool notificationsGranted = false;
  bool overlayGranted = false;
  bool overlayAsked = false;

  /// Shows the system notification prompt and reschedules with the answer.
  /// Without a scheduler (tests) permission is treated as granted.
  Future<bool> requestNotifications() async {
    final granted = await scheduler?.requestPermission() ?? true;
    _setting(() => notificationsGranted = granted, reminders: true);
    return granted;
  }

  /// "Display over other apps" exists on Android only; iOS reminders are
  /// always notifications.
  bool get overlaySupported => SystemOverlay.supported;

  /// Opens the Android settings page and reschedules with the answer once the
  /// user is back. Without a scheduler (tests) permission is treated as granted.
  Future<bool> requestOverlay() async {
    final granted = await scheduler?.overlay.requestPermission() ?? true;
    _setting(() {
      overlayAsked = true;
      overlayGranted = granted;
    }, reminders: true);
    return granted;
  }

  bool hapticsOn = true;
  void setHaptics(bool v) => _setting(() => hapticsOn = v);

  bool reminderSoundsOn = true;
  double reminderVolume = .6;
  void setReminderSounds(bool v) => _setting(() => reminderSoundsOn = v);
  void setReminderVolume(double v) => _setting(() => reminderVolume = v);

  int textStep = 2;
  void setTextStep(int v) => _setting(() => textStep = v);

  bool showTranslation = true;
  void setShowTranslation(bool v) => _setting(() => showTranslation = v);

  // ---- salawat reminders ------------------------------------------------------------

  bool salawatConfigured = false;
  bool salawatEnabled = false;
  int intervalMinutes = 30;
  int activeStart = 8 * 60;
  int activeEnd = 22 * 60;

  /// Index 0 is Saturday, 6 is Friday.
  Set<int> days = {1, 2, 3, 4, 5, 6};
  bool salawatSoundOn = true;
  bool salawatVibrationOn = true;
  OverlayStyle overlayStyle = OverlayStyle.bubble;
  int salawatToday = 0;

  /// Turning reminders on asks for notification permission first if needed,
  /// and turns them back off if it is refused and there is no overlay either.
  Future<void> setSalawatEnabled(bool v) async {
    _setting(() {
      salawatEnabled = v;
      salawatConfigured = true;
    }, reminders: true);
    if (v && !notificationsGranted && !await requestNotifications() && !overlayGranted) {
      _setting(() => salawatEnabled = false, reminders: true);
    }
  }

  void setInterval(int minutes) => _setting(() => intervalMinutes = minutes.clamp(5, 6 * 60), reminders: true);
  void setActiveHours(int start, int end) => _setting(() {
        activeStart = start;
        activeEnd = end;
      }, reminders: true);
  void toggleDay(int i) => _setting(() => days.contains(i) ? days.remove(i) : days.add(i), reminders: true);
  void setSalawatSound(bool v) => _setting(() => salawatSoundOn = v, reminders: true);
  void setSalawatVibration(bool v) => _setting(() => salawatVibrationOn = v, reminders: true);
  void setOverlayStyle(OverlayStyle s) => _setting(() => overlayStyle = s);
  void countSalawat() => _set(() => salawatToday++);

  int get remindersPerDay => reminderTimes(interval: intervalMinutes, start: activeStart, end: activeEnd).length;

  List<ReminderSlot> get _slots =>
      reminderSlots(interval: intervalMinutes, start: activeStart, end: activeEnd, days: days);

  /// When the next reminder fires, or null when off or no slot is selected.
  DateTime? get nextReminderAt {
    if (!salawatEnabled) return null;
    final next = upcomingReminders(_slots, now, 1);
    return next.isEmpty ? null : next.first;
  }

  /// Next reminder slot as minutes from midnight, or null when off.
  int? get nextReminder {
    final at = nextReminderAt;
    return at == null ? null : at.hour * 60 + at.minute;
  }

  /// Minutes until the next reminder, which may be days away.
  int? get minutesToNextReminder {
    final at = nextReminderAt;
    if (at == null) return null;
    final n = now;
    return at.difference(DateTime(n.year, n.month, n.day, n.hour, n.minute)).inMinutes;
  }

  int minutesUntil(int target) {
    final d = target - minutesNow;
    return d > 0 ? d : d + 24 * 60;
  }

  /// Re-reads the system permissions and replaces the scheduled reminders.
  /// Runs on launch and resume too, which refills the rolling window and
  /// notices permissions changed in system settings.
  Future<void> syncReminders() => _syncing = _syncing.then((_) async {
        final sch = scheduler;
        if (sch == null) return;
        final granted = await sch.hasPermission();
        if (granted != notificationsGranted) _setting(() => notificationsGranted = granted);
        if (overlaySupported) {
          final overlay = await sch.overlay.hasPermission();
          if (overlay != overlayGranted) _setting(() => overlayGranted = overlay);
        }
        final s = S(isArabic);
        await sch.reschedule(
          enabled: salawatEnabled && (granted || overlayGranted),
          useOverlay: overlayGranted,
          interval: intervalMinutes,
          start: activeStart,
          end: activeEnd,
          days: days,
          sound: salawatSoundOn,
          vibration: salawatVibrationOn,
          copy: ReminderCopy(title: s.prayOnProphet, body: s.salawatText, channelName: s.salawatReminder),
        );
      }).catchError((Object e) => debugPrint('Reminder sync failed: $e'));

  @override
  void dispose() {
    _flushTimer?.cancel();
    super.dispose();
  }

  // ---- adhkar ---------------------------------------------------------------------------

  final Map<AdhkarSession, List<int>> _adhkarCounts = {
    AdhkarSession.morning: List.filled(morningAdhkar.length, 0),
    AdhkarSession.evening: List.filled(eveningAdhkar.length, 0),
  };
  bool remindAtAsr = true;
  void setRemindAtAsr(bool v) => _setting(() => remindAtAsr = v);

  List<Dhikr> adhkarFor(AdhkarSession s) => s == AdhkarSession.morning ? morningAdhkar : eveningAdhkar;
  int adhkarCount(AdhkarSession s, int i) => _adhkarCounts[s]![i];
  void setAdhkarCount(AdhkarSession s, int i, int v) => _set(() => _adhkarCounts[s]![i] = v);
  int adhkarDone(AdhkarSession s) {
    final list = adhkarFor(s);
    var done = 0;
    for (var i = 0; i < list.length; i++) {
      if (_adhkarCounts[s]![i] >= list[i].repeat) done++;
    }
    return done;
  }

  void resetAdhkar(AdhkarSession s) => _set(() => _adhkarCounts[s]!.fillRange(0, _adhkarCounts[s]!.length, 0));

  /// First unfinished dhikr, so reopening resumes where you stopped.
  int resumeIndex(AdhkarSession s) {
    final list = adhkarFor(s);
    for (var i = 0; i < list.length; i++) {
      if (_adhkarCounts[s]![i] < list[i].repeat) return i;
    }
    return 0;
  }

  // ---- tasbeeh --------------------------------------------------------------------------

  int tasbeehDhikr = 0;
  int tasbeehTarget = 33;
  int? customTarget;
  int tasbeehCount = 0;
  int tasbeehTodayTotal = 0;
  bool tasbeehSoundOn = false;
  bool strongHapticAtTarget = true;
  final List<TasbeehSession> sessions = [];

  /// Counts per weekday for this week, Saturday first.
  final List<int> weekCounts = List.filled(7, 0);

  int get todayWeekIndex => (now.weekday + 1) % 7; // Mon=1 → 2, Sat=6 → 0

  void setTasbeehDhikr(int i) => _set(() {
        _closeSession();
        tasbeehDhikr = i;
        tasbeehCount = 0;
      });

  void setTasbeehTarget(int t, {bool custom = false}) => _setting(() {
        tasbeehTarget = t;
        if (custom) customTarget = t;
      });

  void tasbeehTap() => _set(() {
        tasbeehCount++;
        tasbeehTodayTotal++;
        weekCounts[todayWeekIndex]++;
      });

  void tasbeehUndo() => _set(() {
        if (tasbeehCount == 0) return;
        tasbeehCount--;
        tasbeehTodayTotal--;
        weekCounts[todayWeekIndex]--;
      });

  void tasbeehReset() => _set(() {
        _closeSession();
        tasbeehCount = 0;
      });

  void setTasbeehSound(bool v) => _setting(() => tasbeehSoundOn = v);
  void setStrongHaptic(bool v) => _setting(() => strongHapticAtTarget = v);
  void clearHistory() => _set(sessions.clear);

  void _closeSession() {
    if (tasbeehCount == 0) return;
    sessions.insert(
      0,
      TasbeehSession(dhikr: tasbeehAdhkar[tasbeehDhikr].text, count: tasbeehCount, target: tasbeehTarget, at: now),
    );
  }

  /// Starts a new round after reaching the target, logging the finished one.
  void tasbeehNewRound({int? continueTo}) => _set(() {
        _closeSession();
        if (continueTo != null) {
          tasbeehTarget = continueTo;
        } else {
          tasbeehCount = 0;
        }
      });

  int get dhikrTodayCount => tasbeehTodayTotal;
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Read without subscribing (for callbacks).
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
