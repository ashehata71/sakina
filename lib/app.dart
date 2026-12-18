import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/home/home_shell.dart';
import 'features/onboarding/onboarding_flow.dart';
import 'state/app_state.dart';
import 'theme/colors.dart';
import 'theme/theme.dart';

class SakinaApp extends StatefulWidget {
  const SakinaApp({super.key, required this.state});

  final AppState state;

  @override
  State<SakinaApp> createState() => _SakinaAppState();
}

class _SakinaAppState extends State<SakinaApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    switch (lifecycle) {
      // Picks up permission changes made in system settings, tops up the
      // reminder window, follows the user's location and starts a new day.
      case AppLifecycleState.resumed:
        widget.state
          ..checkNewDay()
          ..syncReminders()
          ..refreshLocation();
      case AppLifecycleState.paused:
        widget.state.flush();
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: Builder(builder: (context) {
        final s = AppScope.of(context);
        final dark = s.useDark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          ),
          child: MaterialApp(
            title: 'Sakina',
            debugShowCheckedModeBanner: false,
            locale: Locale(s.languageCode),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTheme(SakinaColors.light),
            darkTheme: buildTheme(SakinaColors.dark),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            themeAnimationDuration: const Duration(milliseconds: 300),
            home: s.onboarded ? const HomeShell() : const OnboardingFlow(),
          ),
        );
      }),
    );
  }
}
