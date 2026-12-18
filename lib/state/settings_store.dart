import 'package:shared_preferences/shared_preferences.dart';

/// Saves user settings on the device. Counters and history are not stored.
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<SettingsStore> open() async =>
      SettingsStore(await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions()));

  bool? getBool(String key) => _prefs.getBool(key);
  int? getInt(String key) => _prefs.getInt(key);
  double? getDouble(String key) => _prefs.getDouble(key);
  String? getString(String key) => _prefs.getString(key);
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  Future<void> write(Map<String, Object> values) async {
    for (final MapEntry(:key, :value) in values.entries) {
      switch (value) {
        case bool v:
          await _prefs.setBool(key, v);
        case int v:
          await _prefs.setInt(key, v);
        case double v:
          await _prefs.setDouble(key, v);
        case String v:
          await _prefs.setString(key, v);
        case List<String> v:
          await _prefs.setStringList(key, v);
      }
    }
  }
}
