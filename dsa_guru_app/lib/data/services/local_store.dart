import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper over SharedPreferences for storing JSON strings. All app state
/// (progress, reviews) lives on-device — there is no auth or remote sync.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> create() async {
    return LocalStore(await SharedPreferences.getInstance());
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<void> remove(String key) => _prefs.remove(key);
}
