import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

/// Обёртка над [SharedPreferencesWithCache].
///
/// Все значения загружаются в память один раз до `runApp`, поэтому чтение синхронное
/// и репозиториям не нужна асинхронная инициализация. Повреждённый JSON не роняет приложение.
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<LocalStorage> create() async => LocalStorage(
    await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions()),
  );

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  /// Декодированный JSON или `null`, если значения нет или оно повреждено.
  Object? readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException catch (error) {
      log('Повреждённое значение по ключу "$key": $error', name: 'LocalStorage');
      return null;
    }
  }

  Future<void> writeJson(String key, Object? value) => _prefs.setString(key, jsonEncode(value));
}
