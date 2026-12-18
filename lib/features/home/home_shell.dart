import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../widgets/layout.dart';
import '../../widgets/sakina_icon.dart';
import '../navigation.dart';
import '../settings/settings_screen.dart';
import 'home_screen.dart';

/// Home and Settings live in the shell. Adhkar, Tasbeeh and Salawat are
/// full-screen flows with their own back button, as designed.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Keep clocks, countdowns and the auto theme fresh, and start a new
    // day's counters at midnight / Fajr.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      AppScope.read(context).checkNewDay();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _onNav(int i) {
    final app = AppScope.read(context);
    switch (i) {
      case 0 || 4:
        setState(() => _tab = i);
      case 1:
        openAdhkar(context, app.isEveningNow ? AdhkarSession.evening : AdhkarSession.morning);
      case 2:
        openTasbeeh(context);
      case 3:
        openSalawat(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _tab == 4 ? 1 : 0,
        children: const [HomeScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: SakinaNavBar(
        index: _tab,
        onTap: _onNav,
        items: [
          NavItem(SIcon.home, s.navHome),
          NavItem(SIcon.book, s.navAdhkar),
          NavItem(SIcon.beads, s.navTasbeeh),
          NavItem(SIcon.star, s.navSalawat),
          NavItem(SIcon.sliders, s.navSettings),
        ],
      ),
    );
  }
}
