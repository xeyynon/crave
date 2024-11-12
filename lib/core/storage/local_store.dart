import 'package:shared_preferences/shared_preferences.dart';

/// Keys Crave saves under. Changing what's stored means a new version key,
/// so old saved data is simply ignored instead of misread.
abstract final class StoreKeys {
  static const order = 'crave.order.v1';
  static const profile = 'crave.profile.v1';
  static const all = {order, profile};
}

/// Small key-value storage the app talks to. In the browser it's local
/// storage (this browser only, nothing sent anywhere); tests use memory.
abstract interface class LocalStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Forgets everything when the app closes. Used by tests, and as the
/// fallback when browser storage can't be opened.
class MemoryStore implements LocalStore {
  MemoryStore([Map<String, String>? initial]) : _values = {...?initial};

  final Map<String, String> _values;

  /// Everything currently stored (tests read this).
  Map<String, String> get values => Map.unmodifiable(_values);

  @override
  String? read(String key) => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

/// The browser's local storage via shared_preferences. Loaded once at start,
/// so reads are instant.
class DeviceStore implements LocalStore {
  DeviceStore._(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<DeviceStore> open() async => DeviceStore._(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: StoreKeys.all,
      ),
    ),
  );

  @override
  String? read(String key) => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> delete(String key) => _prefs.remove(key);
}
