import 'package:flutter/material.dart' show ThemeMode;
import 'package:rick_and_morty/data/services/local_storage.dart';
import 'package:rick_and_morty/domain/models/favorites_sort.dart';

/// Пользовательские настройки: тема и сортировка избранного.
class SettingsRepository {
  SettingsRepository({required this._storage});

  static const _themeModeKey = 'settings.themeMode';
  static const _favoritesSortKey = 'settings.favoritesSort';

  final LocalStorage _storage;

  ThemeMode get themeMode => ThemeMode.values.asNameMap()[_storage.getString(_themeModeKey)] ?? ThemeMode.system;

  Future<void> setThemeMode(ThemeMode mode) => _storage.setString(_themeModeKey, mode.name);

  FavoritesSort get favoritesSort =>
      FavoritesSort.values.asNameMap()[_storage.getString(_favoritesSortKey)] ?? FavoritesSort.newestFirst;

  Future<void> setFavoritesSort(FavoritesSort sort) => _storage.setString(_favoritesSortKey, sort.name);
}
