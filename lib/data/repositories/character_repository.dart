import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:rickandmorty_test/data/network/http_cient.dart';
import 'package:rickandmorty_test/data/network/models/characters_response.dart';
import 'package:rickandmorty_test/data/network/models/starred_character_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StarredCharactersRepository {
  final _starred = ValueNotifier<List<StarredCharacterEntity>>([]);
  late final SharedPreferences _prefs;
  final CharacterHttpClient _client = CharacterHttpClient();

  static const String _starredKey = 'starred_characters_list';
  static const String _currentPageKey = 'current_page';

  ValueListenable<List<StarredCharacterEntity>> get starredListanable => _starred;

  int _page = 1;
  int get currentPage => _page;

  Future<void> loadCharacters() async {
    var storedCharacters = await _loadStoredData();

    if (storedCharacters.isNotEmpty) {
      _starred.value = storedCharacters;
    } else {
      try {
        final response = await _client.getCharacters(_page);
        _starred.value = _convertToStarred(response.characters);
        saveStateToLocalStore();
      } catch (e) {
        rethrow;
      }
    }
  }

  Future<void> loadNextPage() async {
    _page++;
    try {
      final response = await _client.getCharacters(_page);
      _starred.value = _convertToStarred(response.characters);
      saveStateToLocalStore();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<StarredCharacterEntity>> _loadStoredData() async {
    _prefs = await SharedPreferences.getInstance();
    _page = _prefs.getInt(_currentPageKey) ?? 1;

    final jsonString = _prefs.getString(_starredKey);

    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        final starred = jsonList.map((json) => StarredCharacterEntity.fromJson(json as Map<String, dynamic>)).toList();
        return starred;
      } catch (e) {
        log('Error loading starred characters: $e');
        return [];
      }
    } else {
      return [];
    }
  }

  List<StarredCharacterEntity> _convertToStarred(List<Character> characters) {
    final combined = characters.map((element) => StarredCharacterEntity(character: element));
    var updated = List.of(_starred.value);
    updated.addAll(combined);
    return updated;
  }

  // Обновляем главный список при изменении избранных
  void updateCompinedCharacters(List<StarredCharacterEntity> updated) {
    _starred.value = updated;
    saveStateToLocalStore();
  }

  Future<void> saveStarredCharacters() async {
    try {
      final jsonList = _starred.value.map((entity) => entity.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await _prefs.setString(_starredKey, jsonString);
    } catch (e) {
      log('Error saving starred characters: $e');
    }
  }

  Future<void> saveStateToLocalStore() async {
    await _prefs.setInt(_currentPageKey, _page);
    await saveStarredCharacters();
  }

  void clearAll() {
    _starred.value = [];
    _prefs.remove(_starredKey);
    _prefs.remove(_currentPageKey);
  }
}
