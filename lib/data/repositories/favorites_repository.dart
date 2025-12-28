import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:rickandmorty_test/data/network/models/characters_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesRepository {
  final _favoritesListenable = ValueNotifier<List<Character>>([]);
  ValueListenable<List<Character>> get favoritesListenable => _favoritesListenable;

  late final SharedPreferences _prefs;
  static const String _favoritesKey = 'favorite_characters';

  FavoritesRepository() {
    _loadFavorites();
  }

  void _loadFavorites() async {
    _prefs = await SharedPreferences.getInstance();
    final jsonString = _prefs.getString(_favoritesKey);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        final favorites = jsonList.map((json) => Character.fromJson(json as Map<String, dynamic>)).toList();
        _favoritesListenable.value = favorites;
      } catch (e) {
        log('Error loading favorites: $e');
        _favoritesListenable.value = [];
      }
    }
  }

  void toggleFavorite(Character character) {
    final favorites = _favoritesListenable.value;
    final index = favorites.indexWhere((element) => element.name == character.name);

    if (index == -1) {
      _favoritesListenable.value = [...favorites, character];
    } else {
      _favoritesListenable.value = [...favorites]..removeAt(index);
    }
    _saveFavorites(_favoritesListenable.value);
  }

  void removeFavorite(Character character) {
    final favorites = _favoritesListenable.value;
    final newFavorites = favorites.where((element) => element.name != character.name).toList();
    _favoritesListenable.value = newFavorites;
    _saveFavorites(newFavorites);
  }

  bool isFavorite(Character character) {
    final favorites = _favoritesListenable.value;
    return favorites.any((element) => element.name == character.name);
  }

  Future<void> _saveFavorites(List<Character> favorites) async {
    try {
      final jsonList = favorites.map((character) => character.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await _prefs.setString(_favoritesKey, jsonString);
    } catch (e) {
      log('Error saving favorites: $e');
    }
  }

  void dispose() {
    _favoritesListenable.dispose();
  }
}
