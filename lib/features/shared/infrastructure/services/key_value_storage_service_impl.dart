import 'package:shared_preferences/shared_preferences.dart';

import 'key_value_storage_service.dart';

class KeyValueStorageServiceImpl implements KeyValueStorageService {
  Future<SharedPreferences> getSharedPrefs() async {
    return await SharedPreferences.getInstance();
  }

  @override
  Future<void> setKeyValue<T>(String key, T value) async {
    final prefs = await getSharedPrefs();

    switch (value) {
      case String value:
        await prefs.setString(key, value);
        break;
      case int value:
        await prefs.setInt(key, value);
        break;
      case double value:
        await prefs.setDouble(key, value);
        break;
      case bool value:
        await prefs.setBool(key, value);
        break;
      case List<String> value:
        await prefs.setStringList(key, value);
        break;
      default:
        throw UnsupportedError('Tipo no soportado ${T.runtimeType}');
    }
  }

  @override
  Future<T?> getValue<T>(String key) async {
    final prefs = await getSharedPrefs();

    if (T == String) {
      return prefs.getString(key) as T?;
    } else if (T == int) {
      return prefs.getInt(key) as T?;
    } else if (T == double) {
      return prefs.getDouble(key) as T?;
    } else if (T == bool) {
      return prefs.getBool(key) as T?;
    } else if (T == List<String>) {
      return prefs.getStringList(key) as T?;
    }

    throw UnsupportedError('Tipo no soportado: ${T.runtimeType}');
  }

  @override
  Future<bool> removeKey(String key) async {
    final prefs = await getSharedPrefs();
    return await prefs.remove(key);
  }
}
