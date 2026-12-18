import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import 'salawat_overlay.dart';

/// Root of the Android "display over other apps" reminder window.
///
/// Runs in its own Flutter engine, started natively when a reminder fires
/// (`SalawatOverlayWindow.kt`), and hosts the same [SalawatOverlayView] as
/// the in-app preview. The window is fully transparent; it shrinks to the
/// region the view reports so touches elsewhere reach the app underneath.
class SystemOverlayApp extends StatelessWidget {
  const SystemOverlayApp({super.key, required this.state});

  final AppState state;

  static const _window = MethodChannel('sakina/overlay_window');

  static void _setRegion(Rect? r) {
    final dpr = PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1;
    _window.invokeMethod(
      'setRegion',
      r == null
          ? null
          : {
              'left': (r.left * dpr).floor(),
              'top': (r.top * dpr).floor(),
              'width': (r.width * dpr).ceil(),
              'height': (r.height * dpr).ceil(),
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        color: Colors.transparent,
        locale: Locale(state.languageCode),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildTheme(SakinaColors.light),
        darkTheme: buildTheme(SakinaColors.dark),
        themeMode: state.useDark ? ThemeMode.dark : ThemeMode.light,
        home: SalawatOverlayView(
          style: state.overlayStyle,
          onHitRegion: _setRegion,
          onDone: () => _window.invokeMethod('close'),
        ),
      ),
    );
  }
}
