import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Fajr and Asr on [day] at the given place, as minutes from local midnight.
/// Muslim World League angles with the standard (Shafi'i) Asr shadow.
({int fajr, int asr}) prayerMinutes(double latitude, double longitude, DateTime day) {
  final params = CalculationMethod.muslim_world_league.getParameters();
  final times = PrayerTimes(Coordinates(latitude, longitude), DateComponents.from(day), params);
  int minutes(DateTime t) {
    final l = t.toLocal();
    return l.hour * 60 + l.minute;
  }

  return (fajr: minutes(times.fajr), asr: minutes(times.asr));
}

/// Finds where the user is, for prayer times. A city-level fix is enough, so
/// only coarse location is asked for and the last known position is accepted.
class LocationService {
  const LocationService();

  Future<bool> hasPermission() async => _granted(await Geolocator.checkPermission());

  /// Shows the system prompt, or opens the app's settings page once the
  /// prompt can no longer be shown.
  Future<bool> requestPermission() async {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.deniedForever) await Geolocator.openAppSettings();
    return _granted(p);
  }

  /// (latitude, longitude), or null when no position is available, e.g.
  /// location services are off and nothing is cached.
  Future<(double, double)?> current() async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)),
      );
      return (p.latitude, p.longitude);
    } catch (e) {
      debugPrint('Location unavailable: $e');
    }
    try {
      final p = await Geolocator.getLastKnownPosition();
      return p == null ? null : (p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }

  static bool _granted(LocationPermission p) =>
      p == LocationPermission.whileInUse || p == LocationPermission.always;
}
