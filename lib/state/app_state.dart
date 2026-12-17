import 'package:flutter/widgets.dart';

import '../features/adhkar/adhkar_data.dart';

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

/// All app state. In-memory for now; every field is a plain value so it can
/// be persisted later without touching the UI.
class AppState extends ChangeNotifier {
  AppState({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  DateTime get now => _clock();

  // Approximate prayer times (minutes from midnight). Sample data until a
  // prayer-time source is wired in.
  int asrMinutes = 16 * 60 + 15;
  int fajrMinutes = 5 * 60;

  void _set(VoidCallback f) {
    f();
    notifyListeners();
  }

  // ---- general -----------------------------------------------------------------

  String languageCode = 'ar';
  bool get isArabic => languageCode == 'ar';
  void setLanguage(String code) => _set(() => languageCode = code);

  ThemePref themePref = ThemePref.auto;
  void setThemePref(ThemePref p) => _set(() => themePref = p);

  int get minutesNow => now.hour * 60 + now.minute;
  bool get isEveningNow => minutesNow >= asrMinutes || minutesNow < fajrMinutes;
  bool get useDark => switch (themePref) {
        ThemePref.light => false,
        ThemePref.dark => true,
        ThemePref.auto => isEveningNow,
      };

  bool onboarded = false;
  void finishOnboarding() => _set(() => onboarded = true);

  bool notificationsGranted = false;
  bool overlayGranted = false;
  bool overlayAsked = false;
  void grantNotifications() => _set(() => notificationsGranted = true);

  /// Simulated system round trip. A real build opens the Android settings page
  /// and reads the result back.
  void requestOverlay({required bool granted}) => _set(() {
        overlayAsked = true;
        overlayGranted = granted;
      });

  bool hapticsOn = true;
  void setHaptics(bool v) => _set(() => hapticsOn = v);

  bool reminderSoundsOn = true;
  double reminderVolume = .6;
  void setReminderSounds(bool v) => _set(() => reminderSoundsOn = v);
  void setReminderVolume(double v) => _set(() => reminderVolume = v);

  int textStep = 2;
  void setTextStep(int v) => _set(() => textStep = v);

  bool showTranslation = true;
  void setShowTranslation(bool v) => _set(() => showTranslation = v);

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

  void setSalawatEnabled(bool v) => _set(() {
        salawatEnabled = v;
        salawatConfigured = true;
      });
  void setInterval(int minutes) => _set(() => intervalMinutes = minutes.clamp(5, 6 * 60));
  void setActiveHours(int start, int end) => _set(() {
        activeStart = start;
        activeEnd = end;
      });
  void toggleDay(int i) => _set(() => days.contains(i) ? days.remove(i) : days.add(i));
  void setSalawatSound(bool v) => _set(() => salawatSoundOn = v);
  void setSalawatVibration(bool v) => _set(() => salawatVibrationOn = v);
  void setOverlayStyle(OverlayStyle s) => _set(() => overlayStyle = s);
  void countSalawat() => _set(() => salawatToday++);

  int get remindersPerDay => ((activeEnd - activeStart) ~/ intervalMinutes).clamp(0, 999);

  /// Next reminder slot as minutes from midnight, or null when off.
  int? get nextReminder {
    if (!salawatEnabled || activeEnd <= activeStart) return null;
    final m = minutesNow;
    if (m < activeStart) return activeStart;
    final next = activeStart + ((m - activeStart) ~/ intervalMinutes + 1) * intervalMinutes;
    return next <= activeEnd ? next : activeStart; // tomorrow morning
  }

  int minutesUntil(int target) {
    final d = target - minutesNow;
    return d > 0 ? d : d + 24 * 60;
  }

  // ---- adhkar ---------------------------------------------------------------------------

  final Map<AdhkarSession, List<int>> _adhkarCounts = {
    AdhkarSession.morning: List.filled(morningAdhkar.length, 0),
    AdhkarSession.evening: List.filled(eveningAdhkar.length, 0),
  };
  bool remindAtAsr = true;
  void setRemindAtAsr(bool v) => _set(() => remindAtAsr = v);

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

  void setTasbeehTarget(int t, {bool custom = false}) => _set(() {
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

  void setTasbeehSound(bool v) => _set(() => tasbeehSoundOn = v);
  void setStrongHaptic(bool v) => _set(() => strongHapticAtTarget = v);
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
