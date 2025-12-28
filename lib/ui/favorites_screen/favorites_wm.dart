import 'package:flutter/foundation.dart';
import 'package:rickandmorty_test/data/network/models/characters_response.dart';
import 'package:rickandmorty_test/data/repositories/favorites_repository.dart';

enum SortMode { none, byName, byStatus }

class FavoritesWm {
  final FavoritesRepository _favoritesRepository;

  FavoritesWm(this._favoritesRepository) {
    _favoritesRepository.favoritesListenable.addListener(_updateFavoriteCharacters);
  }

  ValueListenable<List<Character>> get favCharacters => _sorted;

  SortMode _sortMode = SortMode.none;

  final ValueNotifier<List<Character>> _sorted = ValueNotifier<List<Character>>([]);

  void changeSortMode(SortMode newMode) {
    if (newMode != _sortMode) {
      _sortMode = newMode;
      _updateFavoriteCharacters();
    }
  }

  void onLikePressed(Character character) {
    _favoritesRepository.toggleFavorite(character);
  }

  void _updateFavoriteCharacters() {
    var favList = _favoritesRepository.favoritesListenable.value;

    if (_sortMode != SortMode.none) {
      if (_sortMode == SortMode.byName) {
        final sortedList = List<Character>.from(favList)..sort((a, b) => a.name.compareTo(b.name));
        _sorted.value = sortedList;
      } else {
        final sortedList = List<Character>.from(favList)..sort((a, b) => a.status.compareTo(b.status));
        _sorted.value = sortedList;
      }
    } else {
      _sorted.value = favList;
    }
  }

  bool isFavorite(Character character) {
    return _favoritesRepository.isFavorite(character);
  }
}
