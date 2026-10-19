import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rick_and_morty/data/repositories/favorites_repository.dart';
import 'package:rick_and_morty/data/repositories/settings_repository.dart';
import 'package:rick_and_morty/domain/models/character.dart';
import 'package:rick_and_morty/domain/models/favorites_sort.dart';

/// Избранное: сортировка (запоминается между запусками) и удаление с отменой.
class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel({
    required this._favoritesRepository,
    required SettingsRepository settingsRepository,
  }) : _settingsRepository = settingsRepository,
       _sort = settingsRepository.favoritesSort {
    _characters = _sorted();
    _favoritesRepository.addListener(_onFavoritesChanged);
  }

  final FavoritesRepository _favoritesRepository;
  final SettingsRepository _settingsRepository;
  FavoritesSort _sort;
  List<Character> _characters = const [];

  FavoritesSort get sort => _sort;
  List<Character> get characters => _characters;
  int get count => _characters.length;

  Future<void> setSort(FavoritesSort sort) async {
    if (sort == _sort) return;
    _sort = sort;
    _characters = _sorted();
    notifyListeners();
    await _settingsRepository.setFavoritesSort(sort);
  }

  /// Удаляет персонажа и возвращает действие «Отменить», которое вернёт его на прежнее место.
  Future<VoidCallback?> remove(Character character) async {
    final index = await _favoritesRepository.remove(character.id);
    if (index == null) return null;
    return () => unawaited(_favoritesRepository.add(character, index: index));
  }

  void _onFavoritesChanged() {
    _characters = _sorted();
    notifyListeners();
  }

  List<Character> _sorted() {
    final favorites = _favoritesRepository.favorites;
    return switch (_sort) {
      FavoritesSort.newestFirst => favorites.reversed.toList(),
      FavoritesSort.byName => [...favorites]..sort(_compareByName),
      FavoritesSort.byStatus => [...favorites]..sort(_compareByStatus),
    };
  }

  static int _compareByName(Character a, Character b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    // У тёзок порядок фиксируем по id — сортировка в Dart не стабильная.
    return byName != 0 ? byName : a.id.compareTo(b.id);
  }

  static int _compareByStatus(Character a, Character b) {
    final byStatus = a.status.index.compareTo(b.status.index);
    return byStatus != 0 ? byStatus : _compareByName(a, b);
  }

  @override
  void dispose() {
    _favoritesRepository.removeListener(_onFavoritesChanged);
    super.dispose();
  }
}
