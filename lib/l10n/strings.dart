import 'package:flutter/widgets.dart';

import '../state/app_state.dart';

/// App copy in Arabic (default) and English. Arabic-Indic digits in Arabic,
/// Latin digits in English.
class S {
  const S(this.ar);

  final bool ar;

  static S of(BuildContext context) => S(AppScope.of(context).isArabic);

  String _t(String a, String e) => ar ? a : e;

  // ---- numbers, times, dates -------------------------------------------------

  static const _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  /// Localised digits for any string or number.
  String n(Object value) {
    final s = value.toString();
    if (!ar) return s;
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final d = int.tryParse(ch);
      b.write(d == null ? ch : _arDigits[d]);
    }
    return b.toString();
  }

  /// "١٠:٣٠ ص" / "10:30 AM". [minutes] counts from midnight.
  String time(int minutes, {bool withPeriod = true}) {
    final h24 = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    final hm = '$h12:${m.toString().padLeft(2, '0')}';
    if (!withPeriod) return n(hm);
    return '${n(hm)} ${period(h24)}';
  }

  String period(int h24) => h24 < 12 ? _t('ص', 'AM') : _t('م', 'PM');

  /// Short hour label for the 24 h activity scale.
  String hourShort(int h24) {
    if (!ar) return h24 == 0 || h24 == 24 ? '12 AM' : h24 == 12 ? '12 PM' : '${h24 % 12} ${h24 < 12 ? 'AM' : 'PM'}';
    if (h24 == 0) return '١٢ ص';
    if (h24 == 12) return '١٢ ظ';
    if (h24 == 24) return '١٢ ل';
    return '${n(h24 % 12)} ${h24 < 12 ? 'ص' : 'م'}';
  }

  static const _arWeekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _enWeekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _arMonths = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
  static const _enMonths = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  static const _arHijri = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];
  static const _enHijri = ['Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Shaban', 'Ramadan', 'Shawwal', 'Dhu al-Qadah', 'Dhu al-Hijjah'];

  String gregorian(DateTime d) => ar
      ? '${_arWeekdays[d.weekday - 1]} · ${n(d.day)} ${_arMonths[d.month - 1]} ${n(d.year)}'
      : '${_enWeekdays[d.weekday - 1]} · ${_enMonths[d.month - 1]} ${d.day}, ${d.year}';

  String hijri(DateTime d) {
    final h = HijriDate.fromGregorian(d);
    return ar ? '${n(h.day)} ${_arHijri[h.month - 1]} ${n(h.year)} هـ' : '${h.day} ${_enHijri[h.month - 1]} ${h.year} AH';
  }

  /// Day initials, Saturday first, as on the design.
  List<String> get dayInitials => ar ? const ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'] : const ['S', 'S', 'M', 'T', 'W', 'T', 'F'];
  List<String> get dayNames => ar
      ? const ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة']
      : const ['Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

  String minutesWord(int m) {
    if (!ar) return m == 1 ? 'minute' : 'minutes';
    if (m == 1) return 'دقيقة';
    if (m == 2) return 'دقيقتان';
    if (m >= 3 && m <= 10) return 'دقائق';
    return 'دقيقة';
  }

  String hoursWord(int h) {
    if (!ar) return h == 1 ? 'hour' : 'hours';
    if (h == 1) return 'ساعة';
    if (h == 2) return 'ساعتان';
    if (h >= 3 && h <= 10) return 'ساعات';
    return 'ساعة';
  }

  String interval(int minutes) {
    if (minutes % 60 == 0) {
      final h = minutes ~/ 60;
      if (ar) return h == 1 ? 'كل ساعة' : h == 2 ? 'كل ساعتين' : 'كل ${n(h)} ${hoursWord(h)}';
      return h == 1 ? 'Every hour' : 'Every $h hours';
    }
    return ar ? 'كل ${n(minutes)} ${minutesWord(minutes)}' : 'Every $minutes minutes';
  }

  String inDuration(int minutes) {
    if (minutes < 60) return ar ? 'بعد ${n(minutes)} ${minutesWord(minutes)}' : 'In $minutes min';
    final h = minutes ~/ 60, m = minutes % 60;
    if (ar) return m == 0 ? 'بعد ${n(h)} ${hoursWord(h)}' : 'بعد ${n(h)} ${hoursWord(h)} و${n(m)} ${minutesWord(m)}';
    return m == 0 ? 'In $h h' : 'In $h h $m min';
  }

  // ---- common -----------------------------------------------------------------

  String get appName => _t('سكينة', 'Sakina');
  String get back => _t('رجوع', 'Back');
  String get close => _t('إغلاق', 'Close');
  String get cancel => _t('إلغاء', 'Cancel');
  String get done => _t('تم', 'Done');
  String get start => _t('ابدأ', 'Start');
  String get notNow => _t('ليس الآن', 'Not now');
  String get on => _t('مفعّل', 'On');
  String get off => _t('غير مفعّل', 'Off');
  String get decrease => _t('أنقص', 'Decrease');
  String get increase => _t('زد', 'Increase');
  String get salawatTitle => _t('الصلاة على النبي ﷺ', 'Salawat on the Prophet ﷺ');
  String get salawatText => 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَىٰ نَبِيِّنَا مُحَمَّدٍ';
  String get prayOnProphet => _t('صلِّ على النبي ﷺ', 'Send salawat ﷺ');

  // ---- navigation ---------------------------------------------------------------

  String get navHome => _t('الرئيسية', 'Home');
  String get navAdhkar => _t('الأذكار', 'Adhkar');
  String get navTasbeeh => _t('السبحة', 'Tasbeeh');
  String get navSalawat => _t('الصلاة', 'Salawat');
  String get navSettings => _t('الإعدادات', 'Settings');

  // ---- onboarding ---------------------------------------------------------------

  String get welcomeTagline => 'ذِكْرٌ هادئٌ يُرافق يومك';
  String get welcomeTaglineEn => 'A calm remembrance for your day';
  String get otherLanguage => ar ? 'English' : 'العربية';
  String get permTitle => _t('ليصلك التذكير في وقته', 'So reminders arrive on time');
  String get permBodyTwo => _t('نحتاج إذنين فقط. يمكنك تغييرهما في أي وقت من الإعدادات.', 'Just two permissions. You can change them any time in Settings.');
  String get permBodyThree => _t('نحتاج ثلاثة أذونات فقط. يمكنك تغييرها في أي وقت من الإعدادات.', 'Just three permissions. You can change them any time in Settings.');
  String get location => _t('الموقع', 'Location');
  String get locationBody => _t('لحساب وقتَي الفجر والعصر في مدينتك، فتأتي أذكار الصباح والمساء في وقتها. يبقى الموقع على جهازك.', 'To work out Fajr and Asr where you are, so morning and evening adhkar arrive on time. Your location stays on your device.');
  String get allowLocation => _t('السماح بالموقع', 'Allow location');
  String get notifications => _t('الإشعارات', 'Notifications');
  String get notificationsBody => _t('تُذكّرك بالصلاة على النبي ﷺ وبأذكار الصباح والمساء، حتى والتطبيق مغلق.', 'Reminds you of salawat and the morning and evening adhkar, even when the app is closed.');
  String get allowNotifications => _t('السماح بالإشعارات', 'Allow notifications');
  String get displayOver => _t('الظهور فوق التطبيقات', 'Display over other apps');
  String get displayOverBody => _t('تظهر فقاعة صغيرة فوق أي تطبيق. تضغط عليها فتُصلّي وتُكمل ما كنت تفعله.', 'A small bubble appears over any app. Tap it, send salawat, and carry on.');
  String get displayOverHint => _t('سيفتح إعدادات النظام. فعّل «السماح بالظهور فوق التطبيقات الأخرى». ولا نقرأ ما يظهر على شاشتك.', 'This opens system settings. Turn on “Allow display over other apps”. We never read what is on your screen.');
  String get openSystemSettings => _t('فتح إعدادات النظام', 'Open system settings');
  String get almostReady => _t('جاهز تقريبًا', 'Almost ready');
  String get almostReadyBody => _t('يعمل التطبيق بالكامل حتى لو تركت أحد الإذنين.', 'The app works fully even if you skip a permission.');
  String get enabled => _t('تم التفعيل', 'Enabled');
  String get notYetEnabled => _t('لم يُفعَّل بعد', 'Not enabled yet');
  String get overlayFallback => _t('لا بأس. سنُرسل التذكير كإشعار يظهر في أعلى الشاشة وعلى شاشة القفل.', 'No problem. Reminders will come as a notification at the top of the screen and on the lock screen.');
  String get tryAgain => _t('جرّب مرة أخرى', 'Try again');
  String get enableLaterHint => _t('يمكنك تفعيله لاحقًا من الإعدادات › الصلاة على النبي.', 'You can turn it on later in Settings › Salawat.');

  // ---- home -----------------------------------------------------------------------

  String get goodMorning => _t('صباح الخير', 'Good morning');
  String get goodEvening => _t('مساء الخير', 'Good evening');
  String get nextReminder => _t('التذكير القادم · الصلاة على النبي ﷺ', 'Next reminder · Salawat ﷺ');
  String get activeHours => _t('ساعات النشاط', 'Active hours');
  String get todaysWird => _t('ورد اليوم', "Today's wird");
  String get morningAdhkar => _t('أذكار الصباح', 'Morning adhkar');
  String get eveningAdhkar => _t('أذكار المساء', 'Evening adhkar');
  String adhkarMeta(int count, int minutes) =>
      ar ? '${n(count)} أذكار · ${n(minutes)} دقائق' : '$count adhkar · $minutes min';
  String ofToday(int a, int b) => ar ? '${n(a)} من ${n(b)} اليوم' : '$a of $b today';
  String get completed => _t('اكتملت', 'Done');
  String get startNow => _t('ابدأ الآن', 'Start now');
  String get afterAsr => _t('بعد العصر', 'After Asr');
  String startsAt(int minutes) => ar ? 'يبدأ ${time(minutes)}' : 'Starts ${time(minutes)}';
  String get tasbeeh => _t('التسبيح', 'Tasbeeh');
  String tasbeehToday(int count, String dhikr) => ar ? '${n(count)} × $dhikr اليوم' : '$count × $dhikr today';
  String get notStarted => _t('لم تبدأ بعد', 'Not started yet');
  String get active => _t('مفعّلة', 'On');
  String get paused => _t('متوقفة', 'Paused');
  String get pausedTapToSet => _t('متوقفة · اضغط للضبط', 'Paused · tap to set up');
  String get noReminderTitle => _t('لم تضبط تذكير الصلاة على النبي ﷺ', "You haven't set a salawat reminder");
  String get noReminderBody => _t('اختر الفترة وساعات النشاط، وسنُذكّرك بلطف.', "Pick an interval and active hours, and we'll remind you gently.");
  String get setReminder => _t('ضبط التذكير', 'Set reminder');

  // ---- adhkar -----------------------------------------------------------------------

  String dhikrOf(int i, int total) => ar ? 'الذكر ${n(i)} من ${n(total)}' : 'Dhikr $i of $total';
  String repeatTimes(int r) {
    if (!ar) return r == 1 ? 'Once' : 'Repeat: $r times';
    if (r == 1) return 'مرة واحدة';
    if (r == 2) return 'التكرار: مرتان';
    if (r <= 10) return 'التكرار: ${n(r)} مرات';
    return 'التكرار: ${n(r)} مرة';
  }

  String get mashaAllah => _t('ما شاء الله', 'Masha Allah');
  String get textSize => _t('حجم الخط', 'Text size');
  String get translation => _t('الترجمة', 'Translation');
  String get tapToCount => _t('اضغط للعدّ', 'Tap to count');
  String get previous => _t('السابق', 'Previous');
  String get next => _t('التالي', 'Next');
  String get nextDhikr => _t('الذكر التالي', 'Next dhikr');
  String get finish => _t('إنهاء', 'Finish');
  String get readerHint => _t('اضغط على الدائرة للعدّ · اسحب للتالي', 'Tap the circle to count · swipe for next');
  String ofN(int total) => ar ? 'من ${n(total)}' : 'of $total';
  String get accepted => _t('تقبّل الله منك', 'May Allah accept it');
  String finishedAdhkar(bool morning) => ar
      ? 'أتممت ${morning ? 'أذكار الصباح' : 'أذكار المساء'}'
      : 'You finished the ${morning ? 'morning' : 'evening'} adhkar';
  String adhkarCountChip(int a, int b) => ar ? '${n(a)} من ${n(b)} أذكار' : '$a of $b adhkar';
  String get eveningAfterAsr => _t('أذكار المساء بعد العصر', 'Evening adhkar after Asr');
  String calmReminderAt(int minutes) => ar ? 'تذكير هادئ الساعة ${time(minutes)}' : 'A calm reminder at ${time(minutes)}';
  String get morningTomorrow => _t('أذكار الصباح بعد الفجر', 'Morning adhkar after Fajr');
  String get backHome => _t('العودة للرئيسية', 'Back to home');
  String get startTasbeeh => _t('ابدأ التسبيح', 'Start tasbeeh');
  String get eveningNotYet => _t('لم يحن وقت أذكار المساء', "It's not time for the evening adhkar yet");
  String eveningNotYetBody(int startMinutes, int remaining) => ar
      ? 'تبدأ بعد صلاة العصر، والموعد التقريبي الساعة ${time(startMinutes)}. بقي ${_remainingAr(remaining)}.'
      : 'They begin after Asr, around ${time(startMinutes)}. ${_remainingEn(remaining)} to go.';
  String _remainingAr(int m) {
    final h = m ~/ 60, mm = m % 60;
    if (h == 0) return '${n(mm)} ${minutesWord(mm)}';
    if (mm == 0) return '${n(h)} ${hoursWord(h)}';
    return '${n(h)} ${hoursWord(h)} و${n(mm)} ${minutesWord(mm)}';
  }

  String _remainingEn(int m) {
    final h = m ~/ 60, mm = m % 60;
    if (h == 0) return '$mm min';
    return mm == 0 ? '$h h' : '$h h $mm min';
  }

  String get remindAtAsr => _t('ذكّرني عند العصر', 'Remind me at Asr');
  String get quietNotification => _t('إشعار هادئ بلا صوت عالٍ', 'A quiet notification, no loud sound');
  String get readMorningAgain => _t('اقرأ أذكار الصباح مرة أخرى', 'Read the morning adhkar again');

  // ---- tasbeeh ------------------------------------------------------------------------

  String get softHaptic => _t('اهتزاز ناعم', 'Soft haptic');
  String get targetHaptic => _t('هدف!', 'Target!');
  String get history => _t('السجل', 'History');
  String get custom => _t('مخصص', 'Custom');
  String get tapToTasbeeh => _t('اضغط للتسبيح', 'Tap to count');
  String get targetReached => _t('تمّ الهدف · ما شاء الله', 'Target reached · Masha Allah');
  String todayTotal(int c) => ar ? 'إجمالي اليوم: ${n(c)} تسبيحة' : 'Today: $c in total';
  String get reset => _t('تصفير', 'Reset');
  String get undo => _t('تراجع', 'Undo');
  String get sound => _t('الصوت', 'Sound');
  String completedCount(int c) => ar ? 'أتممت ${n(c)} تسبيحة. تقبّل الله منك' : 'You completed $c. May Allah accept it';
  String get newRound => _t('جولة جديدة', 'New round');
  String continueTo(int t) => ar ? 'تابع إلى ${n(t)}' : 'Continue to $t';
  String get customTarget => _t('هدف مخصص', 'Custom target');
  String get customTargetBody => _t('اختر عدد التسبيحات لهذه الجلسة.', 'Choose a count for this session.');
  String get strongHapticAtTarget => _t('اهتزاز قوي عند بلوغ الهدف', 'Strong haptic at the target');
  String get saveTarget => _t('حفظ الهدف', 'Save target');
  String get thisWeek => _t('هذا الأسبوع', 'This week');
  String weekTotal(int c) => ar ? '${n(c)} تسبيحة' : '$c total';
  String get today => _t('اليوم', 'Today');
  String get yesterday => _t('أمس', 'Yesterday');
  String get incompleteSession => _t('جلسة غير مكتملة', 'Unfinished session');
  String get noHistory => _t('لا يوجد سجل بعد', 'No history yet');
  String get noHistoryBody => _t('ستظهر جلساتك هنا بعد أول تسبيحة. لا يوجد ضغط ولا أهداف إجبارية.', 'Your sessions appear here after your first count. No pressure, no forced goals.');
  String get more => _t('المزيد', 'More');
  String get clearHistory => _t('مسح السجل', 'Clear history');

  // ---- salawat settings -----------------------------------------------------------------

  String get salawatReminder => _t('تذكير الصلاة على النبي ﷺ', 'Salawat reminder ﷺ');
  String salawatOnNext(int minutes) => ar ? 'مفعّل · التالي ${time(minutes)}' : 'On · next ${time(minutes)}';
  String get stopped => _t('متوقف', 'Off');
  String get livePreview => _t('معاينة مباشرة', 'Live preview');
  String get livePreviewBody => _t('هكذا سيظهر التذكير فوق التطبيقات', 'How the reminder appears over other apps');
  String get tryNow => _t('جرّب الآن', 'Try now');
  String get frequency => _t('التكرار', 'Frequency');
  String get frequencyBody => _t('كم مرة يظهر التذكير', 'How often the reminder appears');
  String get minutes => _t('دقائق', 'Minutes');
  String get hours => _t('ساعات', 'Hours');
  String get every => _t('كل', 'Every');
  String get activeHoursBody => _t('لن يصلك تذكير خارج هذه الفترة', 'No reminders outside these hours');
  String get from => _t('من', 'From');
  String get to => _t('إلى', 'To');
  String activeSummary(int hours, int count) =>
      ar ? '${n(hours)} ساعة · حوالي ${n(count)} تذكيرًا في اليوم' : '$hours h · about $count reminders a day';
  String get days => _t('الأيام', 'Days');
  String daysSummary(int c) => ar
      ? '${n(c)} أيام مختارة. الجمعة يوم يُستحب فيه الإكثار من الصلاة على النبي ﷺ.'
      : '$c days selected. Friday is a day to send abundant salawat ﷺ.';
  String daysShort(int c) => ar ? (c == 7 ? 'كل يوم' : '${n(c)} أيام') : (c == 7 ? 'Every day' : '$c days');
  String get soundAndVibration => _t('الصوت والاهتزاز', 'Sound and vibration');
  String get reminderSound => _t('صوت التذكير', 'Reminder sound');
  String soundLevel(int pct) => ar ? 'نغمة هادئة · ${n(pct)}٪' : 'Calm tone · $pct%';
  String get tone => _t('النغمة', 'Tone');
  String get softBell => _t('جرس ناعم', 'Soft bell');
  String get vibration => _t('الاهتزاز', 'Vibration');
  String get vibrationTwice => _t('اهتزاز خفيف مرتين', 'Two light pulses');
  String get calmTone => _t('نغمة هادئة', 'Calm tone');
  String get appearance => _t('شكل الظهور', 'Appearance');
  String get appearanceBody => _t('اختر ما يناسبك فوق التطبيقات', 'Choose how it appears over other apps');
  String get styleBubble => _t('فقاعة', 'Bubble');
  String get styleBubbleSub => _t('تفتح كبطاقة', 'Opens a card');
  String get styleCard => _t('بطاقة', 'Card');
  String get styleCardSub => _t('من أسفل', 'From bottom');
  String get styleBanner => _t('شريط', 'Banner');
  String get styleBannerSub => _t('هادئ', 'Quiet');
  String get styleBubbleLong => _t('فقاعة متوهجة', 'Glowing bubble');
  String get overlayOnNote => _t('الظهور فوق التطبيقات مفعّل.', 'Display over other apps is on.');
  String get overlayOnNoteBody => _t(' إن أُلغي سنستخدم الإشعارات بدلًا منه.', " If it's revoked we'll use notifications instead.");
  String get overlayOffNote => _t('الظهور فوق التطبيقات غير مفعّل.', 'Display over other apps is off.');
  String get overlayOffNoteBody => _t(' سنستخدم الإشعارات بدلًا منه.', ' We use notifications instead.');
  String get manage => _t('إدارة', 'Manage');
  String get reminderStopped => _t('التذكير متوقف', 'Reminders are off');
  String get reminderStoppedBody => _t('فعّله لتصلك الصلاة على النبي ﷺ بلطف خلال يومك.', 'Turn it on for gentle salawat reminders through your day.');
  String get frequencyPickerBody => _t('اسحب لاختيار الفاصل بين التذكيرات.', 'Scroll to choose the gap between reminders.');
  String youWillBeReminded(int minutes) => ar ? 'سيصلك تذكير ${interval(minutes)}' : 'You will be reminded ${interval(minutes).toLowerCase()}';
  String minutesShort(int m) => ar ? '${n(m)} د' : '$m min';
  String get oneHour => _t('ساعة', '1 h');
  String get twoHours => _t('ساعتان', '2 h');
  String get minuteUnit => _t('دقيقة', 'minutes');
  String get hourUnit => _t('ساعة', 'hours');

  // ---- overlay ----------------------------------------------------------------------------

  String get snooze => _t('غفوة', 'Snooze');
  String snoozeMinutes(int m) => ar ? 'غفوة ${n(m)} د' : 'Snooze $m min';
  String get iSentSalawat => _t('صلّيت عليه ﷺ', 'Sent salawat ﷺ');
  String get dismissHere => _t('اسحب هنا للإخفاء', 'Drag here to dismiss');

  // ---- settings ------------------------------------------------------------------------------

  String get language => _t('اللغة', 'Language');
  String get languageBody => _t('تنعكس الواجهة تلقائيًا بين اليمين واليسار', 'The layout mirrors automatically between RTL and LTR');
  String get theme => _t('المظهر', 'Theme');
  String get themeLight => _t('فاتح · صباحي', 'Light · morning');
  String get themeDark => _t('داكن · ليلي', 'Dark · night');
  String get themeAuto => _t('تلقائي', 'Auto');
  String get themeAutoNote => _t('«تلقائي» يتبع وقت الأذكار: فاتح في الصباح وداكن في المساء.', '“Auto” follows adhkar time: light in the morning, dark in the evening.');
  String get reminderSounds => _t('أصوات التذكير', 'Reminder sounds');
  String get reminderSoundsBody => _t('تشغيل نغمة مع كل تذكير', 'Play a tone with each reminder');
  String get touchHaptics => _t('اهتزاز اللمس', 'Touch haptics');
  String get touchHapticsBody => _t('عند كل ضغطة في التسبيح', 'On every tasbeeh tap');
  String get adhkarTextSize => _t('حجم خط الأذكار', 'Adhkar text size');
  List<String> get sizeSteps => ar ? const ['صغير', 'متوسط', 'كبير', 'كبير جدًا'] : const ['Small', 'Medium', 'Large', 'Extra'];
  String get showTranslation => _t('إظهار الترجمة الإنجليزية', 'Show English translation');
  String get belowEachDhikr => _t('أسفل كل ذكر', 'Below each dhikr');
  String get prayerTimes => _t('مواقيت الصلاة', 'Prayer times');
  String fajrAndAsr(int fajr, int asr) => ar ? 'الفجر ${time(fajr)} · العصر ${time(asr)}' : 'Fajr ${time(fajr)} · Asr ${time(asr)}';
  String get approximateTimes => _t('أوقات تقريبية. اسمح بالموقع لحسابها في مدينتك.', 'Approximate times. Allow location to work them out for your city.');
  String get useMyLocation => _t('استخدم موقعي', 'Use my location');
  String get updateLocation => _t('تحديث', 'Update');
  String get about => _t('عن سكينة', 'About Sakina');
  String get version => _t('الإصدار ١.٠', 'Version 1.0');
}

/// Tabular (arithmetical) Hijri calendar. Can differ from the local moon
/// sighting by a day.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year, month, day;

  factory HijriDate.fromGregorian(DateTime date) {
    final jd = _julianDay(date.year, date.month, date.day);
    var l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
    final m = (24 * l) ~/ 709;
    final d = l - (709 * m) ~/ 24;
    final y = 30 * n + j - 30;
    return HijriDate(y, m, d);
  }

  static int _julianDay(int y, int m, int d) {
    final a = (14 - m) ~/ 12;
    final yy = y + 4800 - a;
    final mm = m + 12 * a - 3;
    return d + (153 * mm + 2) ~/ 5 + 365 * yy + yy ~/ 4 - yy ~/ 100 + yy ~/ 400 - 32045;
  }
}
