import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:rick_and_morty/data/models/character_json.dart';
import 'package:rick_and_morty/data/services/local_storage.dart';
import 'package:rick_and_morty/domain/models/character.dart';

/// Избранное — единственный источник правды для всех экранов.
///
/// Персонажи сравниваются только по `id`: в API десятки тёзок
/// (например, четыре разных «Beth Smith»). Порядок списка — порядок добавления.
class FavoritesRepository extends ChangeNotifier {
  FavoritesRepository({required LocalStorage storage}) : this._(storage, _read(storage));

  FavoritesRepository._(this._storage, List<Character> favorites)
    : _favorites = favorites,
      _ids = {for (final character in favorites) character.id};

  static const _storageKey = 'favorites.v1';

  final LocalStorage _storage;
  List<Character> _favorites;
  Set<int> _ids;

  /// Избранные персонажи в порядке добавления: сначала самые давние.
  List<Character> get favorites => _favorites;

  int get count => _favorites.length;

  bool isFavorite(int id) => _ids.contains(id);

  Future<void> toggle(Character character) async {
    if (isFavorite(character.id)) {
      await remove(character.id);
    } else {
      await add(character);
    }
  }

  /// Добавляет персонажа. [index] — позиция в списке (нужна для отмены удаления), по умолчанию в конец.
  Future<void> add(Character character, {int? index}) async {
    if (isFavorite(character.id)) return;
    final position = (index ?? _favorites.length).clamp(0, _favorites.length);
    await _update([..._favorites]..insert(position, character));
  }

  /// Удаляет персонажа и возвращает его прежнюю позицию или `null`, если его не было в избранном.
  Future<int?> remove(int id) async {
    final index = _favorites.indexWhere((character) => character.id == id);
    if (index == -1) return null;
    await _update([..._favorites]..removeAt(index));
    return index;
  }

  Future<void> _update(List<Character> favorites) async {
    _favorites = List.unmodifiable(favorites);
    _ids = {for (final character in favorites) character.id};
    notifyListeners();
    try {
      await _storage.writeJson(_storageKey, [for (final character in favorites) characterToStorageJson(character)]);
    } on Exception catch (error) {
      log('Не удалось сохранить избранное: $error', name: 'FavoritesRepository');
    }
  }

  static List<Character> _read(LocalStorage storage) => switch (storage.readJson(_storageKey)) {
    // Повреждённые записи пропускаем, остальные сохраняем.
    final List<Object?> items => List.unmodifiable(items.map(characterFromStorageJson).nonNulls),
    _ => const [],
  };
}
